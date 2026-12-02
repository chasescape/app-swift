from contextlib import asynccontextmanager

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from .formula import evaluate_formula
from .market import MarketService
from .schemas import AssetType, FormulaRequest, FormulaResponse, NotebookInput
from .storage import (
    create_notebook,
    delete_notebook,
    initialize_database,
    has_tushare_market_cache,
    list_api_calls,
    list_notebooks,
    instrument_count,
    metadata_value,
    search_instruments,
    set_metadata,
    upsert_instruments,
    update_notebook,
)
from .tushare_client import TushareError, client, infer_asset_type


@asynccontextmanager
async def lifespan(_: FastAPI):
    initialize_database()
    upsert_instruments([
        {"ts_code": "000300.SH", "name": "沪深300", "asset_type": "index"},
        {"ts_code": "399006.SZ", "name": "创业板指", "asset_type": "index"},
        {"ts_code": "510300.SH", "name": "沪深300ETF", "asset_type": "etf"},
        {"ts_code": "600519.SH", "name": "贵州茅台", "asset_type": "stock"},
    ])
    yield


app = FastAPI(title="Tushare Workbench BFF", version="0.2.0", lifespan=lifespan)
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://127.0.0.1:5173", "http://localhost:5173"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
market = MarketService(client)


@app.exception_handler(TushareError)
async def handle_tushare_error(_, error: TushareError):
    return JSONResponse(content={"detail": str(error)}, status_code=502)


@app.get("/api/health")
def health():
    data_mode = "tushare" if client.configured else "cache" if has_tushare_market_cache() else "mock"
    return {
        "status": "ok",
        "tushareConfigured": client.configured,
        "dataMode": data_mode,
        "version": app.version,
    }


@app.get("/api/market/kline")
def kline(
    symbol: str = Query(min_length=6, max_length=20),
    period: str = Query(default="daily", pattern="^(daily|weekly|monthly)$"),
    adjust: str = Query(default="qfq", pattern="^(|none|qfq|hfq)$"),
    before: str | None = None,
    limit: int = Query(260, ge=30, le=2000),
    asset_type: AssetType | None = None,
):
    normalized_adjust = "none" if adjust in {"", "none"} else adjust
    return market.get_kline(symbol, period, normalized_adjust, before, limit, asset_type)


@app.get("/api/market/series")
def series(
    symbols: str,
    limit: int = Query(260, ge=30, le=5000),
    adjust: str = Query(default="qfq", pattern="^(none|qfq|hfq)$"),
    period: str = Query(default="daily", pattern="^(daily|weekly|monthly)$"),
    start: str | None = None,
    end: str | None = None,
):
    requested = [symbol.strip().upper() for symbol in symbols.split(",") if symbol.strip()]
    if not requested or len(requested) > 12:
        raise HTTPException(status_code=422, detail="请提供 1 到 12 个标的")
    return {
        symbol: market.get_kline_result(
            symbol, period, adjust, None, limit, infer_asset_type(symbol), start, end
        )
        for symbol in requested
    }


@app.get("/api/cache")
def cache_status():
    return market.cache_info()


@app.get("/api/instruments")
def instruments(
    q: str = Query(default="", max_length=50),
    asset_type: AssetType | None = Query(default=None, alias="type"),
    limit: int = Query(default=50, ge=1, le=100),
):
    if client.configured and metadata_value("instruments_synced") != "1":
        items = client.fetch_instruments()
        upsert_instruments(items)
        set_metadata("instruments_synced", "1")
    return {
        "items": search_instruments(q, asset_type, limit),
        "totalCached": instrument_count(),
        "synced": metadata_value("instruments_synced") == "1",
    }


@app.get("/api/debug/api-calls")
def api_calls(limit: int = Query(100, ge=1, le=500)):
    return list_api_calls(limit)


@app.post("/api/analysis/evaluate", response_model=FormulaResponse)
def formula(payload: FormulaRequest):
    return evaluate_formula(payload)


@app.get("/api/notebooks")
def notebooks():
    return list_notebooks()


@app.post("/api/notebooks", status_code=201)
def add_notebook(payload: NotebookInput):
    return create_notebook(payload)


@app.put("/api/notebooks/{notebook_id}")
def edit_notebook(notebook_id: int, payload: NotebookInput):
    notebook = update_notebook(notebook_id, payload)
    if notebook is None:
        raise HTTPException(status_code=404, detail="Notebook 不存在")
    return notebook


@app.delete("/api/notebooks/{notebook_id}", status_code=204)
def remove_notebook(notebook_id: int):
    if not delete_notebook(notebook_id):
        raise HTTPException(status_code=404, detail="Notebook 不存在")
