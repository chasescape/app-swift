import os
from dataclasses import dataclass
from pathlib import Path

from dotenv import load_dotenv


ROOT_DIR = Path(__file__).resolve().parents[2]
load_dotenv(ROOT_DIR / ".env")


@dataclass(frozen=True)
class Settings:
    data_dir: Path = Path(os.getenv("TUSHARE_DATA_DIR", ROOT_DIR / "backend" / "data"))
    token: str = os.getenv("TUSHARE_TOKEN", "").strip()
    allow_mock_data: bool = os.getenv("ALLOW_MOCK_DATA", "true").lower() in {"1", "true", "yes"}
    max_calls_per_minute: int = int(os.getenv("TUSHARE_MAX_CALLS_PER_MINUTE", "400"))
    latest_cache_ttl_minutes: int = int(os.getenv("TUSHARE_CACHE_TTL_MINUTES", "1440"))

    @property
    def cache_dir(self) -> Path:
        return self.data_dir / "cache"

    @property
    def db_path(self) -> Path:
        return self.data_dir / "app.db"


settings = Settings()
settings.data_dir.mkdir(parents=True, exist_ok=True)
settings.cache_dir.mkdir(parents=True, exist_ok=True)
