import ast
import math
import operator

from fastapi import HTTPException

from .schemas import FormulaRequest, FormulaResponse, SeriesPoint


_BINARY_OPERATORS = {
    ast.Add: operator.add,
    ast.Sub: operator.sub,
    ast.Mult: operator.mul,
    ast.Div: operator.truediv,
}
_UNARY_OPERATORS = {ast.UAdd: operator.pos, ast.USub: operator.neg}


def evaluate_formula(payload: FormulaRequest) -> FormulaResponse:
    try:
        tree = ast.parse(payload.expression, mode="eval")
    except SyntaxError as error:
        raise HTTPException(status_code=422, detail="公式格式不正确") from error

    nodes = list(ast.walk(tree))
    if len(nodes) > 100:
        raise HTTPException(status_code=422, detail="公式过于复杂，最多允许 100 个语法节点")
    if sum(len(item.points) for item in payload.inputs) > 30_000:
        raise HTTPException(status_code=422, detail="输入数据量过大，最多允许 30000 个数据点")

    variables = sorted({node.id for node in ast.walk(tree) if isinstance(node, ast.Name)})
    inputs = {item.alias: item for item in payload.inputs}
    unknown = [name for name in variables if name not in inputs]
    if unknown:
        raise HTTPException(status_code=422, detail=f"未知变量：{'、'.join(unknown)}")
    if not variables:
        raise HTTPException(status_code=422, detail="公式至少需要引用一个输入序列")

    maps = {alias: {point.date: point.value for point in item.points} for alias, item in inputs.items()}
    primary_dates = [point.date for point in payload.inputs[0].points]
    dates = primary_dates
    if payload.alignment == "inner":
        dates = [date for date in primary_dates if all(date in maps[name] for name in variables)]

    points: list[SeriesPoint] = []
    warnings: list[str] = []
    for date in dates:
        if any(date not in maps[name] for name in variables):
            continue
        values = {name: maps[name][date] for name in variables}
        try:
            value = float(_evaluate_node(tree.body, values))
        except ZeroDivisionError:
            warnings.append(f"{date} 除数为零，已跳过")
            continue
        if math.isfinite(value):
            points.append(SeriesPoint(date=date, value=value))

    if not points:
        raise HTTPException(status_code=422, detail="当前日期范围没有可计算的数据")
    return FormulaResponse(points=points, variables=variables, warnings=warnings[:20])


def _evaluate_node(node: ast.AST, values: dict[str, float]) -> float:
    if isinstance(node, ast.Constant) and isinstance(node.value, (int, float)):
        return float(node.value)
    if isinstance(node, ast.Name):
        return float(values[node.id])
    if isinstance(node, ast.BinOp) and type(node.op) in _BINARY_OPERATORS:
        return _BINARY_OPERATORS[type(node.op)](
            _evaluate_node(node.left, values), _evaluate_node(node.right, values)
        )
    if isinstance(node, ast.UnaryOp) and type(node.op) in _UNARY_OPERATORS:
        return _UNARY_OPERATORS[type(node.op)](_evaluate_node(node.operand, values))
    raise HTTPException(status_code=422, detail="公式只支持数字、变量、括号和 + - * /")
