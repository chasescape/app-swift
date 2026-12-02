import threading
from datetime import datetime, timedelta, timezone

import pandas as pd

from .config import settings
from .schemas import AssetType
from .storage import extend_cache_range, get_cache_range, has_tushare_market_cache, merge_frame, read_frame
from .tushare_client import TushareClient, infer_asset_type


class MarketService:
    def __init__(self, client: TushareClient) -> None:
        self.client = client
        self._lock = threading.RLock()

    def get_kline(
        self,
        symbol: str,
        period: str,
        adjust: str,
        before: str | None,
        limit: int,
        asset_type: AssetType | None = None,
    ) -> list[dict]:
        return self.get_kline_result(
            symbol, period, adjust, before, limit, asset_type
        )["points"]

    def get_kline_result(
        self,
        symbol: str,
        period: str,
        adjust: str,
        before: str | None,
        limit: int,
        asset_type: AssetType | None = None,
        start: str | None = None,
        end: str | None = None,
    ) -> dict:
        symbol = symbol.strip().upper()
        kind = asset_type or infer_asset_type(symbol)
        end_date = _parse_date(end) if end else (_parse_date(before) - timedelta(days=1) if before else datetime.now().date())
        days_needed = max(limit * 3, 370)
        start_date = _parse_date(start) if start else end_date - timedelta(days=days_needed)

        with self._lock:
            daily, source, from_cache = self._ensure_daily(symbol, kind, start_date, end_date)
            if daily.empty:
                warning = "该标的没有本地真实缓存；配置 Token 后可获取数据" if source == "tushare" and not self.client.configured else "没有可用行情数据"
                return {"points": [], "meta": self._meta(kind, period, source, True, None, [warning])}
            if adjust in {"qfq", "hfq"} and kind != "index":
                daily = self._apply_adjustment(
                    daily, symbol, kind, start_date, end_date, adjust, source
                )

        daily = daily[daily["date"] <= end_date.isoformat()].copy()
        daily = daily[daily["date"] >= start_date.isoformat()]
        if before:
            daily = daily[daily["date"] < _parse_date(before).isoformat()]
        result = _resample(daily, period).tail(limit)
        points = _records(result)
        warnings = []
        if source == "tushare" and not self.client.configured:
            warnings.append("未配置 Token，当前显示本地真实缓存，可能不是最新数据")
        return {
            "points": points,
            "meta": self._meta(
                kind, period, source, from_cache, points[-1]["date"] if points else None, warnings
            ),
        }

    @staticmethod
    def _meta(kind, period, source, from_cache, as_of, warnings):
        return {
            "unit": "point" if kind == "index" else "price",
            "frequency": period,
            "source": source,
            "asOf": as_of,
            "fromCache": from_cache,
            "warnings": warnings,
        }

    def cache_info(self) -> list[dict]:
        from .storage import connect

        with connect() as connection:
            rows = connection.execute("SELECT * FROM cache_ranges ORDER BY refreshed_at DESC").fetchall()
        return [dict(row) for row in rows]

    def _ensure_daily(
        self, symbol: str, kind: AssetType, start_date, end_date
    ) -> tuple[pd.DataFrame, str, bool]:
        if not self.client.configured:
            cached = read_frame(f"tushare:daily:{kind}:{symbol}")
            if not cached.empty:
                return cached, "tushare", True
            if has_tushare_market_cache():
                return pd.DataFrame(), "tushare", True

        source = "tushare" if self.client.configured else "mock"
        cache_key = f"{source}:daily:{kind}:{symbol}"
        state = get_cache_range(cache_key)
        ranges: list[tuple] = []
        if state is None:
            ranges.append((start_date, end_date))
        else:
            covered_start = _parse_date(state["min_covered"])
            covered_end = _parse_date(state["max_covered"])
            refreshed = datetime.fromisoformat(state["refreshed_at"])
            is_latest_request = end_date >= datetime.now().date() - timedelta(days=3)
            is_stale = datetime.now(timezone.utc) - refreshed > timedelta(
                minutes=settings.latest_cache_ttl_minutes
            )
            if start_date < covered_start:
                ranges.append((start_date, covered_start - timedelta(days=1)))
            if end_date > covered_end:
                ranges.append((covered_end + timedelta(days=1), end_date))
            elif is_latest_request and is_stale:
                ranges.append((max(start_date, covered_end - timedelta(days=7)), end_date))

        frame = read_frame(cache_key)
        for missing_start, missing_end in ranges:
            if missing_start > missing_end:
                continue
            incoming = self.client.fetch_daily(
                symbol, kind, missing_start.strftime("%Y%m%d"), missing_end.strftime("%Y%m%d")
            )
            frame = merge_frame(cache_key, incoming, ["symbol", "date"])
            extend_cache_range(
                cache_key,
                missing_start.isoformat(),
                missing_end.isoformat(),
                len(frame),
            )
        return frame, source, not ranges

    def _apply_adjustment(
        self,
        frame: pd.DataFrame,
        symbol: str,
        kind: AssetType,
        start_date,
        end_date,
        adjust: str,
        source: str,
    ) -> pd.DataFrame:
        factor_key = f"{source}:factor:{kind}:{symbol}"
        state = get_cache_range(factor_key)
        if source == "tushare" and not self.client.configured:
            cached = read_frame(factor_key)
            if cached.empty:
                return frame
            return _adjust_frame(frame, cached, adjust)

        if state is None or start_date < _parse_date(state["min_covered"]) or end_date > _parse_date(state["max_covered"]):
            factors = self.client.fetch_adjust_factors(
                symbol, kind, start_date.strftime("%Y%m%d"), end_date.strftime("%Y%m%d")
            )
            cached = merge_frame(factor_key, factors, ["date"])
            extend_cache_range(factor_key, start_date.isoformat(), end_date.isoformat(), len(cached))
        else:
            cached = read_frame(factor_key)
        return _adjust_frame(frame, cached, adjust)


def _adjust_frame(frame: pd.DataFrame, factors: pd.DataFrame, adjust: str) -> pd.DataFrame:
    if factors.empty:
        return frame

    result = frame.merge(factors[["date", "factor"]], on="date", how="left")
    result["factor"] = result["factor"].ffill().bfill()
    if result["factor"].isna().all():
        return frame
    multiplier = result["factor"]
    if adjust == "qfq":
        multiplier = multiplier / float(result["factor"].dropna().iloc[-1])
    for column in ("open", "close", "high", "low"):
        result[column] = result[column] * multiplier
    if "changePercent" in result.columns:
        result["changePercent"] = result["close"].pct_change() * 100
    return result.drop(columns=["factor"])


def _resample(frame: pd.DataFrame, period: str) -> pd.DataFrame:
    if frame.empty or period == "daily":
        return frame
    rule = {"weekly": "W-FRI", "monthly": "ME"}[period]
    work = frame.copy()
    work["timestamp"] = pd.to_datetime(work["date"])
    groups = work.set_index("timestamp").resample(rule)
    result = groups.agg(
        symbol=("symbol", "last"),
        date=("date", "max"),
        open=("open", "first"),
        close=("close", "last"),
        high=("high", "max"),
        low=("low", "min"),
        volume=("volume", "sum"),
        amount=("amount", "sum"),
    ).dropna(subset=["date", "close"])
    result["changePercent"] = result["close"].pct_change() * 100
    return result.reset_index(drop=True)


def _records(frame: pd.DataFrame) -> list[dict]:
    columns = ["date", "open", "close", "high", "low", "volume", "amount", "changePercent"]
    available = [column for column in columns if column in frame.columns]
    cleaned = frame[available].replace([float("inf"), float("-inf")], pd.NA)
    return cleaned.astype(object).where(pd.notnull(cleaned), None).to_dict("records")


def _parse_date(value: str):
    return pd.to_datetime(value).date()
