import json
import sqlite3
from datetime import datetime, timezone

import pandas as pd

from .config import settings
from .schemas import NotebookInput


def connect() -> sqlite3.Connection:
    connection = sqlite3.connect(settings.db_path, timeout=30)
    connection.row_factory = sqlite3.Row
    connection.execute("PRAGMA journal_mode=WAL")
    connection.execute("PRAGMA foreign_keys=ON")
    return connection


def initialize_database() -> None:
    with connect() as connection:
        connection.executescript(
            """
            CREATE TABLE IF NOT EXISTS notebooks (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                symbols TEXT NOT NULL,
                mode TEXT NOT NULL,
                settings TEXT NOT NULL,
                created_at TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS cache_ranges (
                cache_key TEXT PRIMARY KEY,
                min_covered TEXT NOT NULL,
                max_covered TEXT NOT NULL,
                refreshed_at TEXT NOT NULL,
                row_count INTEGER NOT NULL DEFAULT 0
            );

            CREATE TABLE IF NOT EXISTS frame_cache (
                cache_key TEXT NOT NULL,
                date TEXT NOT NULL,
                payload TEXT NOT NULL,
                PRIMARY KEY(cache_key, date)
            );
            CREATE INDEX IF NOT EXISTS idx_frame_cache_lookup
                ON frame_cache(cache_key, date);

            CREATE TABLE IF NOT EXISTS api_call_log (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                endpoint TEXT NOT NULL,
                parameters TEXT NOT NULL,
                duration_ms INTEGER NOT NULL,
                row_count INTEGER NOT NULL DEFAULT 0,
                error TEXT,
                created_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS instruments (
                ts_code TEXT PRIMARY KEY,
                name TEXT NOT NULL,
                asset_type TEXT NOT NULL,
                market TEXT,
                list_date TEXT,
                updated_at TEXT NOT NULL
            );

            CREATE TABLE IF NOT EXISTS app_metadata (
                key TEXT PRIMARY KEY,
                value TEXT NOT NULL,
                updated_at TEXT NOT NULL
            );
            CREATE INDEX IF NOT EXISTS idx_instruments_name ON instruments(name);
            """
        )
        columns = {row["name"] for row in connection.execute("PRAGMA table_info(notebooks)")}
        if "updated_at" not in columns:
            connection.execute("ALTER TABLE notebooks ADD COLUMN updated_at TEXT")
            connection.execute("UPDATE notebooks SET updated_at = created_at WHERE updated_at IS NULL")


def log_api_call(
    endpoint: str, parameters: dict, duration_ms: int, row_count: int, error: str | None
) -> None:
    now = datetime.now(timezone.utc).isoformat()
    safe_parameters = {key: value for key, value in parameters.items() if "token" not in key.lower()}
    with connect() as connection:
        connection.execute(
            "INSERT INTO api_call_log(endpoint, parameters, duration_ms, row_count, error, created_at) VALUES (?, ?, ?, ?, ?, ?)",
            (endpoint, json.dumps(safe_parameters, ensure_ascii=False), duration_ms, row_count, error, now),
        )


def list_api_calls(limit: int = 100) -> list[dict]:
    with connect() as connection:
        rows = connection.execute(
            "SELECT * FROM api_call_log ORDER BY id DESC LIMIT ?", (limit,)
        ).fetchall()
    return [dict(row) for row in rows]


def upsert_instruments(items: list[dict]) -> None:
    if not items:
        return
    now = datetime.now(timezone.utc).isoformat()
    with connect() as connection:
        connection.executemany(
            """
            INSERT INTO instruments(ts_code, name, asset_type, market, list_date, updated_at)
            VALUES (?, ?, ?, ?, ?, ?)
            ON CONFLICT(ts_code) DO UPDATE SET
                name=excluded.name, asset_type=excluded.asset_type,
                market=excluded.market, list_date=excluded.list_date, updated_at=excluded.updated_at
            """,
            [(item["ts_code"], item["name"], item["asset_type"], item.get("market"), item.get("list_date"), now) for item in items],
        )


def search_instruments(query: str, asset_type: str | None, limit: int = 50) -> list[dict]:
    pattern = f"%{query.strip()}%"
    sql = "SELECT ts_code, name, asset_type, market, list_date FROM instruments WHERE (ts_code LIKE ? OR name LIKE ?)"
    params: list = [pattern, pattern]
    if asset_type:
        sql += " AND asset_type = ?"
        params.append(asset_type)
    sql += " ORDER BY CASE WHEN ts_code = ? OR name = ? THEN 0 ELSE 1 END, ts_code LIMIT ?"
    params.extend([query.strip().upper(), query.strip(), limit])
    with connect() as connection:
        return [dict(row) for row in connection.execute(sql, params).fetchall()]


def instrument_count() -> int:
    with connect() as connection:
        return int(connection.execute("SELECT COUNT(*) FROM instruments").fetchone()[0])


def metadata_value(key: str) -> str | None:
    with connect() as connection:
        row = connection.execute("SELECT value FROM app_metadata WHERE key = ?", (key,)).fetchone()
    return str(row["value"]) if row else None


def set_metadata(key: str, value: str) -> None:
    now = datetime.now(timezone.utc).isoformat()
    with connect() as connection:
        connection.execute(
            "INSERT INTO app_metadata(key, value, updated_at) VALUES (?, ?, ?) ON CONFLICT(key) DO UPDATE SET value=excluded.value, updated_at=excluded.updated_at",
            (key, value, now),
        )


def list_notebooks() -> list[dict]:
    with connect() as connection:
        rows = connection.execute("SELECT * FROM notebooks ORDER BY updated_at DESC, id DESC").fetchall()
    return [_decode_notebook(row) for row in rows]


def create_notebook(payload: NotebookInput) -> dict:
    now = datetime.now(timezone.utc).isoformat()
    with connect() as connection:
        cursor = connection.execute(
            "INSERT INTO notebooks(name, symbols, mode, settings, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)",
            (payload.name, json.dumps(payload.symbols), payload.mode, json.dumps(payload.settings), now, now),
        )
        row = connection.execute("SELECT * FROM notebooks WHERE id = ?", (cursor.lastrowid,)).fetchone()
    return _decode_notebook(row)


def update_notebook(notebook_id: int, payload: NotebookInput) -> dict | None:
    now = datetime.now(timezone.utc).isoformat()
    with connect() as connection:
        cursor = connection.execute(
            "UPDATE notebooks SET name = ?, symbols = ?, mode = ?, settings = ?, updated_at = ? WHERE id = ?",
            (payload.name, json.dumps(payload.symbols), payload.mode, json.dumps(payload.settings), now, notebook_id),
        )
        if cursor.rowcount == 0:
            return None
        row = connection.execute("SELECT * FROM notebooks WHERE id = ?", (notebook_id,)).fetchone()
    return _decode_notebook(row)


def delete_notebook(notebook_id: int) -> bool:
    with connect() as connection:
        cursor = connection.execute("DELETE FROM notebooks WHERE id = ?", (notebook_id,))
    return cursor.rowcount > 0


def _decode_notebook(row: sqlite3.Row) -> dict:
    result = dict(row)
    result["symbols"] = json.loads(result["symbols"])
    result["settings"] = json.loads(result["settings"])
    return result


def read_frame(cache_key: str) -> pd.DataFrame:
    with connect() as connection:
        rows = connection.execute(
            "SELECT payload FROM frame_cache WHERE cache_key = ? ORDER BY date", (cache_key,)
        ).fetchall()
    return pd.DataFrame([json.loads(row["payload"]) for row in rows])


def merge_frame(cache_key: str, incoming: pd.DataFrame, unique_columns: list[str]) -> pd.DataFrame:
    if incoming.empty:
        return read_frame(cache_key)
    if "date" not in incoming.columns:
        raise ValueError("缓存数据必须包含 date 字段")
    records = json.loads(incoming.to_json(orient="records", date_format="iso"))
    with connect() as connection:
        connection.executemany(
            """
            INSERT INTO frame_cache(cache_key, date, payload) VALUES (?, ?, ?)
            ON CONFLICT(cache_key, date) DO UPDATE SET payload = excluded.payload
            """,
            [(cache_key, str(record["date"])[:10], json.dumps(record, ensure_ascii=False)) for record in records],
        )
    return read_frame(cache_key).drop_duplicates(subset=unique_columns, keep="last").sort_values(unique_columns)


def get_cache_range(cache_key: str) -> dict | None:
    with connect() as connection:
        row = connection.execute("SELECT * FROM cache_ranges WHERE cache_key = ?", (cache_key,)).fetchone()
    return dict(row) if row else None


def has_tushare_market_cache() -> bool:
    with connect() as connection:
        row = connection.execute(
            "SELECT 1 FROM cache_ranges WHERE cache_key LIKE 'tushare:daily:%' AND row_count > 0 LIMIT 1"
        ).fetchone()
    return row is not None


def extend_cache_range(cache_key: str, start: str, end: str, row_count: int) -> None:
    now = datetime.now(timezone.utc).isoformat()
    with connect() as connection:
        connection.execute(
            """
            INSERT INTO cache_ranges(cache_key, min_covered, max_covered, refreshed_at, row_count)
            VALUES (?, ?, ?, ?, ?)
            ON CONFLICT(cache_key) DO UPDATE SET
                min_covered = MIN(cache_ranges.min_covered, excluded.min_covered),
                max_covered = MAX(cache_ranges.max_covered, excluded.max_covered),
                refreshed_at = excluded.refreshed_at,
                row_count = excluded.row_count
            """,
            (cache_key, start, end, now, row_count),
        )
