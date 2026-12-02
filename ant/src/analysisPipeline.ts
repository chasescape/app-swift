import { Parser } from 'expr-eval';
import type { DerivedPoint } from './analysisTypes';
import type { KlinePoint } from './mockData';

const parser = new Parser({
  operators: {
    add: true,
    concatenate: false,
    conditional: false,
    divide: true,
    factorial: false,
    logical: false,
    multiply: true,
    power: false,
    remainder: false,
    subtract: true,
    comparison: false,
    in: false,
    assignment: false,
  },
});

export type FormulaInput = {
  alias: string;
  symbol: string;
  points: KlinePoint[];
};

export type FormulaResult = {
  points: DerivedPoint[];
  variables: string[];
};

export function calculateFormula(
  expression: string,
  inputs: FormulaInput[],
  alignment: 'inner' | 'left',
): FormulaResult {
  const parsed = parser.parse(expression);
  const variables = parsed.variables();
  const allowed = new Set(inputs.map((input) => input.alias));
  const unknown = variables.filter((variable) => !allowed.has(variable));

  if (unknown.length) {
    throw new Error(`未知变量：${unknown.join('、')}`);
  }
  if (!variables.length) {
    throw new Error('公式至少需要引用一个输入序列');
  }

  const maps = new Map(inputs.map((input) => [
    input.alias,
    new Map(input.points.map((point) => [point.date, point.close])),
  ]));
  const primaryDates = inputs[0]?.points.map((point) => point.date) ?? [];
  const dates = alignment === 'left'
    ? primaryDates
    : primaryDates.filter((date) => variables.every((variable) => maps.get(variable)?.has(date)));

  const points = dates.flatMap((date) => {
    const values: Record<string, number> = {};
    for (const variable of variables) {
      const value = maps.get(variable)?.get(date);
      if (value === undefined) return [];
      values[variable] = value;
    }

    const value = Number(parsed.evaluate(values));
    return Number.isFinite(value) ? [{ date, value }] : [];
  });

  if (!points.length) {
    throw new Error('当前日期范围内没有可计算的数据点');
  }

  return { points, variables };
}
