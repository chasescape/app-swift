export type SeriesUnit = 'price' | 'percent' | 'volume' | 'amount' | 'ratio' | 'unknown';

export type SeriesSourceNode = {
  id: string;
  kind: 'source';
  symbol: string;
  field: string;
};

export type SeriesTransformNode = {
  id: string;
  kind: 'transform';
  input: string;
  operation: 'yoy' | 'mom' | 'difference' | 'lag' | 'rolling' | 'normalize';
  parameters?: Record<string, number | string | boolean>;
};

export type SeriesFormulaNode = {
  id: string;
  kind: 'formula';
  expression: string;
  inputs: string[];
  alignment: {
    join: 'inner' | 'outer' | 'left';
    fill: 'none' | 'forward';
  };
};

export type AnalysisNode = SeriesSourceNode | SeriesTransformNode | SeriesFormulaNode;

export type AnalysisPipeline = {
  schemaVersion: 1;
  nodes: AnalysisNode[];
};

export type DerivedPoint = {
  date: string;
  value: number;
};

export type DerivedSeries = {
  id: string;
  name: string;
  expression: string;
  inputSymbols: string[];
  alignment: 'inner' | 'left';
  unit: SeriesUnit;
  points: DerivedPoint[];
};

export const EMPTY_ANALYSIS_PIPELINE: AnalysisPipeline = {
  schemaVersion: 1,
  nodes: [],
};
