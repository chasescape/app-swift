import unittest
from unittest.mock import Mock, patch

import pandas as pd

from backend.app.formula import evaluate_formula
from backend.app.market import MarketService, _resample
from backend.app.schemas import FormulaRequest
from backend.app.tushare_client import infer_asset_type


class FormulaTests(unittest.TestCase):
    def test_combines_aligned_series(self):
        result = evaluate_formula(
            FormulaRequest.model_validate(
                {
                    "expression": "A * 2 + B",
                    "alignment": "inner",
                    "inputs": [
                        {"alias": "A", "points": [{"date": "2026-01-01", "value": 10}]},
                        {"alias": "B", "points": [{"date": "2026-01-01", "value": 3}]},
                    ],
                }
            )
        )
        self.assertEqual(result.points[0].value, 23)

    def test_skips_divide_by_zero(self):
        payload = FormulaRequest.model_validate(
            {
                "expression": "A / B",
                "inputs": [
                    {"alias": "A", "points": [
                        {"date": "2026-01-01", "value": 10},
                        {"date": "2026-01-02", "value": 12},
                    ]},
                    {"alias": "B", "points": [
                        {"date": "2026-01-01", "value": 0},
                        {"date": "2026-01-02", "value": 3},
                    ]},
                ],
            }
        )
        result = evaluate_formula(payload)
        self.assertEqual(len(result.points), 1)
        self.assertEqual(result.points[0].value, 4)
        self.assertTrue(result.warnings)


class MarketTests(unittest.TestCase):
    def test_asset_type_inference(self):
        self.assertEqual(infer_asset_type("600519.SH"), "stock")
        self.assertEqual(infer_asset_type("510300.SH"), "etf")
        self.assertEqual(infer_asset_type("000300.SH"), "index")
        self.assertEqual(infer_asset_type("399006.SZ"), "index")

    def test_weekly_resample(self):
        frame = pd.DataFrame(
            [
                {"symbol": "000300.SH", "date": "2026-01-05", "open": 10, "close": 11, "high": 12, "low": 9, "volume": 2, "amount": 20},
                {"symbol": "000300.SH", "date": "2026-01-06", "open": 11, "close": 13, "high": 14, "low": 10, "volume": 3, "amount": 30},
            ]
        )
        result = _resample(frame, "weekly")
        self.assertEqual(result.iloc[0]["open"], 10)
        self.assertEqual(result.iloc[0]["close"], 13)
        self.assertEqual(result.iloc[0]["volume"], 5)

    @patch("backend.app.market.read_frame")
    def test_uses_tushare_cache_without_token(self, read_frame):
        cached = pd.DataFrame(
            [{"symbol": "000300.SH", "date": "2026-01-05", "close": 10}]
        )
        read_frame.return_value = cached
        client = Mock(configured=False)

        frame, source, from_cache = MarketService(client)._ensure_daily(
            "000300.SH",
            "index",
            pd.Timestamp("2026-01-01").date(),
            pd.Timestamp("2026-01-10").date(),
        )

        self.assertEqual(source, "tushare")
        self.assertTrue(from_cache)
        self.assertEqual(frame.iloc[0]["close"], 10)
        client.fetch_daily.assert_not_called()


if __name__ == "__main__":
    unittest.main()
