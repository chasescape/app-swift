# Tushare 研究台 Demo

面向单用户的本地市场数据可视化工作台。第一版覆盖股票、ETF 和指数的历史 K 线、多标的对比，以及可保存和恢复的 Notebook 研究组合。

## 技术栈

- 前端：React、Vite、TypeScript、Ant Design、TanStack Query
- 图表：`kline-charts-react`（单标的 K 线）与 Apache ECharts（多标的对比）
- BFF：FastAPI
- 数据：Tushare Python SDK
- 缓存：SQLite（行情、复权因子、同步状态与 Notebook 配置）

## 当前 Demo

- 行情详情：周期切换、复权、缩放、十字光标、MA/MACD/成交量指标
- 多标的对比：标的增删、原始值与起点归一化切换、时间缩放
- 派生序列：A/B/C 输入引用、四则公式、日期对齐、实时预览和加入主图
- Notebook：当前视图保存、恢复和删除
- 无 Token 时使用内置仿真数据，便于直接预览
- 配置 Token 后，BFF 优先读取本地 SQLite 缓存，只向 Tushare 补拉缺失日期

## 启动前端

```bash
npm install
npm run dev
```

访问 `http://127.0.0.1:5173`。前端在 BFF 未启动时会自动使用演示行情。

## 启动 BFF

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
cp .env.example .env
# 在 .env 中填写 TUSHARE_TOKEN
uvicorn backend.app.main:app --reload --host 127.0.0.1 --port 8000
```

也可以在项目根目录运行：

```bash
npm run backend
```

Token 只允许保存在本地 `.env` 中，不要写入前端代码或提交到 Git。接口文档位于 `http://127.0.0.1:8000/docs`。

## 使用 Docker

安装并打开 Docker Desktop 后，在项目目录运行：

```bash
docker compose up --build
```

然后访问 `http://127.0.0.1:5173`。详细步骤见 [Docker 启动说明](docs/docker-start.md)。

## 数据流

```text
React UI -> FastAPI BFF -> SQLite 缓存 -> Tushare API
                    \-> SQLite Notebook
```

BFF 是专门服务当前前端的轻量后端，负责隐藏 Token、统一股票/ETF/指数字段、限制请求频率、管理缓存以及保存 Notebook。

## 后端接口

- `GET /api/health`：检查 Token 是否配置以及当前是真实数据还是演示数据。
- `GET /api/market/kline`：读取单标的日/周/月 K 线，支持前复权、后复权和历史分页。
- `GET /api/market/series`：批量读取多标的对比数据。
- `POST /api/analysis/evaluate`：安全执行 A/B/C 四则公式，不使用 `eval`。
- `GET/POST/PUT/DELETE /api/notebooks`：保存和管理 Notebook。
- `GET /api/cache`：查看每个标的已经缓存的日期范围。

行情、复权因子、缓存覆盖区间和 Notebook 都保存在本地 SQLite 文件。请求命中已缓存区间时不会访问 Tushare；查看更早历史时只补拉缺失日期，最新行情只按配置的时间间隔检查最近几天。

详细文档：

- [项目需求与一周范围](docs/requirements.md)
- [竞品对比与技术选择说明](docs/product-comparison-and-tech-choice.md)
- [派生序列与数据处理层设计](docs/derived-series-design.md)
- [分析 Pipeline 技术说明](docs/analysis-pipeline.md)
