import threading
import time
from datetime import date

import pandas as pd

from .config import settings
from .schemas import AssetType
from .storage import log_api_call


class TushareError(RuntimeError):
    pass


class TushareClient:
    def __init__(self) -> None:
        self._lock = threading.Lock()
        self._last_call = 0.0
        self._pro = None
        self._consecutive_failures = 0
        self._circuit_open_until = 0.0

    @property
    def configured(self) -> bool:
        return bool(settings.token)

    def fetch_daily(self, symbol: str, asset_type: AssetType, start: str, end: str) -> pd.DataFrame:
        if not self.configured:
            if settings.allow_mock_data:
                return _mock_frame(symbol, start, end)
            raise TushareError("尚未配置 TUSHARE_TOKEN")

        endpoint = {"stock": "daily", "etf": "fund_daily", "index": "index_daily"}[asset_type]
        frame = self._call(endpoint, ts_code=symbol, start_date=start, end_date=end)
        return _normalize_daily(frame, symbol)

    def fetch_adjust_factors(self, symbol: str, asset_type: AssetType, start: str, end: str) -> pd.DataFrame:
        if asset_type == "index":
            return pd.DataFrame(columns=["date", "factor"])
        if not self.configured:
            frame = _mock_frame(symbol, start, end)
            return pd.DataFrame({"date": frame["date"], "factor": 1.0})

        endpoint = "adj_factor" if asset_type == "stock" else "fund_adj"
        try:
            frame = self._call(endpoint, ts_code=symbol, start_date=start, end_date=end)
        except TushareError:
            if asset_type == "etf":
                return pd.DataFrame(columns=["date", "factor"])
            raise
        if frame.empty:
            return pd.DataFrame(columns=["date", "factor"])
        factor_column = "adj_factor"
        if factor_column not in frame.columns:
            return pd.DataFrame(columns=["date", "factor"])
        result = frame.rename(columns={"trade_date": "date", factor_column: "factor"})[["date", "factor"]]
        result["date"] = pd.to_datetime(result["date"]).dt.strftime("%Y-%m-%d")
        return result.sort_values("date")

    def fetch_instruments(self) -> list[dict]:
        if not self.configured:
            return []
        items: dict[str, dict] = {}
        requests = [
            ("stock_basic", "stock", {"exchange": "", "list_status": "L", "fields": "ts_code,name,market,list_date"}),
            ("fund_basic", "etf", {"market": "E", "status": "L", "fields": "ts_code,name,market,list_date"}),
        ]
        for market in ("SSE", "SZSE", "CSI"):
            requests.append(("index_basic", "index", {"market": market, "fields": "ts_code,name,market,list_date"}))
        for endpoint, asset_type, params in requests:
            try:
                frame = self._call(endpoint, **params)
            except TushareError:
                continue
            for record in frame.to_dict("records"):
                code = str(record.get("ts_code") or "").strip().upper()
                name = str(record.get("name") or "").strip()
                if code and name:
                    items[code] = {
                        "ts_code": code, "name": name, "asset_type": asset_type,
                        "market": record.get("market"), "list_date": record.get("list_date"),
                    }
        return list(items.values())

    def _call(self, endpoint: str, **kwargs) -> pd.DataFrame:
        if time.monotonic() < self._circuit_open_until:
            raise TushareError("Tushare 连续请求失败，服务已暂停 60 秒后再试")
        if self._pro is None:
            import tushare as ts

            self._pro = ts.pro_api(settings.token)

        interval = 60.0 / max(settings.max_calls_per_minute, 1)
        last_error: Exception | None = None
        for attempt in range(3):
            with self._lock:
                delay = interval - (time.monotonic() - self._last_call)
                if delay > 0:
                    time.sleep(delay)
                try:
                    started = time.monotonic()
                    frame = getattr(self._pro, endpoint)(**kwargs)
                    self._last_call = time.monotonic()
                    self._consecutive_failures = 0
                    log_api_call(
                        endpoint, kwargs, int((time.monotonic() - started) * 1000),
                        len(frame) if frame is not None else 0, None,
                    )
                    return frame if frame is not None else pd.DataFrame()
                except Exception as error:  # Tushare SDK exposes multiple exception types.
                    self._last_call = time.monotonic()
                    last_error = error
                    self._consecutive_failures += 1
                    log_api_call(
                        endpoint, kwargs, int((time.monotonic() - started) * 1000), 0, str(error)[:500]
                    )
                    if self._consecutive_failures >= 5:
                        self._circuit_open_until = time.monotonic() + 60
            message = str(last_error)
            if any(word in message for word in ("权限", "积分", "token", "TOKEN")):
                break
            if attempt < 2:
                time.sleep(0.5 * (2**attempt))
        raise TushareError(f"Tushare {endpoint} 请求失败：{last_error}") from last_error


def infer_asset_type(symbol: str) -> AssetType:
    code, _, exchange = symbol.upper().partition(".")
    if exchange == "SZ" and code.startswith(("399", "980")):
        return "index"
    if exchange == "SH" and code.startswith(("000", "880")):
        return "index"
    if exchange == "CSI":
        return "index"
    if (exchange == "SH" and code.startswith(("5", "588"))) or (
        exchange == "SZ" and code.startswith(("15", "16"))
    ):
        return "etf"
    return "stock"


def _normalize_daily(frame: pd.DataFrame, symbol: str) -> pd.DataFrame:
    columns = ["date", "open", "close", "high", "low", "volume", "amount", "changePercent"]
    if frame.empty:
        return pd.DataFrame(columns=columns)
    result = frame.rename(
        columns={"trade_date": "date", "vol": "volume", "pct_chg": "changePercent"}
    ).copy()
    result["date"] = pd.to_datetime(result["date"]).dt.strftime("%Y-%m-%d")
    result["symbol"] = symbol
    for column in columns[1:]:
        if column not in result.columns:
            result[column] = None
        result[column] = pd.to_numeric(result[column], errors="coerce")
    return result[["symbol", *columns]].sort_values("date")


def _mock_frame(symbol: str, start: str, end: str) -> pd.DataFrame:
    dates = pd.bdate_range(start=pd.to_datetime(start), end=pd.to_datetime(end))
    seed = sum(ord(char) for char in symbol)
    base = 100 + seed % 3000
    previous = float(base)
    rows = []
    for index, current in enumerate(dates):
        wave = ((index % 17) - 8) * base * 0.00035
        close = max(previous + wave + base * 0.0002, base * 0.5)
        open_price = previous
        volume = 80_000_000 + (index % 11) * 6_000_000
        rows.append(
            {
                "symbol": symbol,
                "date": current.strftime("%Y-%m-%d"),
                "open": open_price,
                "close": close,
                "high": max(open_price, close) * 1.006,
                "low": min(open_price, close) * 0.994,
                "volume": volume,
                "amount": volume * close,
                "changePercent": (close / previous - 1) * 100,
            }
        )
        previous = close
    return pd.DataFrame(rows)


client = TushareClient()
