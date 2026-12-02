# 分析处理层设计占位

分析处理层位于行情缓存与可视化之间。它接收带日期索引和单位元数据的原始序列，输出一条或多条可绘制序列。

## 处理顺序

1. `source`：引用股票、ETF、指数或未来的数据表字段。
2. `align`：按日期对齐多个序列，并声明 `inner`、`outer` 或主序列日历。
3. `transform`：执行同比、环比、滞后、差分、滚动统计等单序列转换。
4. `formula`：执行跨序列加减乘除等组合计算。
5. `display`：执行归一化、单位缩放、精度和轴分组等展示转换。

处理顺序是 Notebook 配置的一部分。原始数据缓存不保存计算结果；后续如需结果缓存，应以数据版本、处理链哈希和查询区间共同生成 cache key。

## 配置示例

```json
{
  "schemaVersion": 1,
  "pipeline": [
    {
      "id": "hs300_close",
      "kind": "source",
      "symbol": "000300.SH",
      "field": "close"
    },
    {
      "id": "gem_close",
      "kind": "source",
      "symbol": "399006.SZ",
      "field": "close"
    },
    {
      "id": "combined",
      "kind": "formula",
      "expression": "hs300_close * 2 + gem_close",
      "inputs": ["hs300_close", "gem_close"],
      "alignment": { "join": "inner", "fill": "none" }
    }
  ]
}
```

同比和环比不应只表达为固定行数的 `shift`。日频行情可以使用交易日偏移；月度或宏观数据则需要按自然周期匹配，并明确是同比增长率、同比差值还是年化结果。

## 表达式边界

- 首期只允许数字、括号、序列 ID、`+ - * /` 和少量白名单函数。
- 禁止属性访问、文件/网络访问、任意函数调用、赋值和循环。
- 除零、无穷值、空值传播、单位不兼容必须返回结构化诊断。
- 每个结果携带 `unit`、`frequency`、`calendar`、`lineage` 和 `warnings`，供自动轴分配和 tooltip 使用。
- 服务端解析表达式为 AST，再做类型/单位检查和向量化计算；前端不得用 `eval`。

## 产品参考与取舍

- [Grafana Expressions](https://grafana.com/docs/grafana/latest/visualizations/panels-visualizations/query-transform-data/expression-queries/) 使用稳定的 RefID 引用查询，并把 Math、Reduce、Resample 分成不同步骤。本项目采用 A/B/C 输入引用和显式日期对齐。
- [Grafana Transformations](https://grafana.com/docs/grafana/latest/visualizations/panels-visualizations/query-transform-data/transform-data/) 按顺序执行转换，并允许后一步消费前一步结果。本项目的 `pipeline.nodes` 同样是有序结构。
- [Metabase Custom Expressions](https://www.metabase.com/docs/latest/questions/query-builder/expressions) 强调命名计算字段、函数提示、公式校验和预览。本项目首版提供名称、公式状态和折线预览。
- [Superset Semantic Layer](https://superset.apache.org/docs/creating-charts-dashboards/exploring-data/) 区分行级计算列与聚合指标。本项目也应保持“时点序列转换”和“区间聚合指标”是两类节点。

## 当前 MVP

- 多标的对比页提供“派生序列”构建器。
- 当前图表输入按 A/B/C 引用，支持数字、括号和 `+ - * /`。
- 支持共同交易日或以 A 为主的日期对齐；无对应值时不计算，不做隐式填充。
- 保存前实时验证并预览最近 260 个交易日，结果可以加入图表和随 Notebook 保存。
- 表达式由受限解析器执行，不调用 JavaScript `eval`。

## 下一阶段

- 增加同比、环比、差分、滞后、移动平均和累计收益节点，并区分交易日周期与自然周期。
- 把计算从浏览器迁移到 BFF，返回单位、频率、数据血缘和结构化告警。
- 结果缓存使用原始数据版本、处理链哈希和查询区间共同生成 cache key。
- 未知或未启用节点返回 `UNSUPPORTED_PIPELINE_NODE`，不能静默忽略。
