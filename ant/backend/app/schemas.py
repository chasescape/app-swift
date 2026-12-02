from typing import Literal

from pydantic import BaseModel, Field, field_validator


AssetType = Literal["stock", "etf", "index"]


class NotebookInput(BaseModel):
    name: str = Field(min_length=1, max_length=100)
    symbols: list[str] = Field(min_length=1, max_length=30)
    mode: Literal["detail", "compare"]
    settings: dict = Field(default_factory=dict)

    @field_validator("name")
    @classmethod
    def clean_name(cls, value: str) -> str:
        return value.strip()


class SeriesPoint(BaseModel):
    date: str
    value: float


class FormulaSeries(BaseModel):
    alias: str = Field(pattern=r"^[A-Z][A-Z0-9_]{0,31}$")
    points: list[SeriesPoint] = Field(max_length=5000)


class FormulaRequest(BaseModel):
    expression: str = Field(min_length=1, max_length=500)
    inputs: list[FormulaSeries] = Field(min_length=1, max_length=12)
    alignment: Literal["inner", "left"] = "inner"


class FormulaResponse(BaseModel):
    points: list[SeriesPoint]
    variables: list[str]
    warnings: list[str] = Field(default_factory=list)


class MarketSeriesMeta(BaseModel):
    unit: Literal["price", "point"]
    frequency: Literal["daily", "weekly", "monthly"]
    source: Literal["tushare", "mock"]
    asOf: str | None = None
    fromCache: bool
    warnings: list[str] = Field(default_factory=list)


class MarketSeriesResult(BaseModel):
    points: list[dict]
    meta: MarketSeriesMeta
