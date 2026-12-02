import type { KLineDataProvider } from 'kline-charts-react';
import type { KlinePoint } from './mockData';

export type BackendHealth = {
  status: string;
  tushareConfigured: boolean;
  dataMode: 'tushare' | 'cache' | 'mock';
  version: string;
};

export type MarketSeriesMeta = {
  unit: 'price' | 'point';
  frequency: 'daily' | 'weekly' | 'monthly';
  source: 'tushare' | 'mock';
  asOf: string | null;
  fromCache: boolean;
  warnings: string[];
};

export type MarketSeriesResult = { points: KlinePoint[]; meta: MarketSeriesMeta };

export type InstrumentResult = {
  ts_code: string;
  name: string;
  asset_type: 'stock' | 'etf' | 'index';
  market?: string | null;
  list_date?: string | null;
};

export type NotebookPayload = {
  name: string;
  symbols: string[];
  mode: 'detail' | 'compare';
  settings: Record<string, unknown>;
};

export type BackendNotebook = NotebookPayload & {
  id: number;
  created_at: string;
  updated_at: string;
};

export const tushareProvider: KLineDataProvider = {
  getKline: async ({ symbol, period, adjust, cursor, limit }, signal) => {
    const query = new URLSearchParams({
      symbol,
      period,
      adjust: String(adjust),
      limit: String(limit ?? 260),
    });
    if (cursor) query.set('before', String(cursor));

    try {
      const response = await fetch(`/api/market/kline?${query}`, { signal });
      if (!response.ok) throw new Error('BFF unavailable');
      return await response.json();
    } catch (error) {
      if (signal?.aborted) throw error;
      return [];
    }
  },
};

export async function fetchHealth(signal?: AbortSignal): Promise<BackendHealth> {
  const response = await fetch('/api/health', { signal });
  if (!response.ok) throw new Error('后端不可用');
  return response.json();
}

export async function fetchInstruments(query: string, signal?: AbortSignal): Promise<InstrumentResult[]> {
  const params = new URLSearchParams({ q: query, limit: '50' });
  const response = await fetch(`/api/instruments?${params}`, { signal });
  if (!response.ok) throw new Error('证券搜索服务不可用');
  const payload = await response.json();
  return payload.items;
}

export type MarketQuery = {
  limit: number;
  period: 'daily' | 'weekly' | 'monthly';
  adjust: 'none' | 'qfq' | 'hfq';
  start?: string;
  end?: string;
};

export async function fetchMarketSeries(symbols: string[], options: MarketQuery, signal?: AbortSignal): Promise<Record<string, MarketSeriesResult>> {
  const query = new URLSearchParams({ symbols: symbols.join(','), limit: String(options.limit), adjust: options.adjust, period: options.period });
  if (options.start) query.set('start', options.start);
  if (options.end) query.set('end', options.end);
  const response = await fetch(`/api/market/series?${query}`, { signal });
  if (!response.ok) throw new Error('行情服务不可用');
  return response.json();
}

export async function fetchNotebooks(signal?: AbortSignal): Promise<BackendNotebook[]> {
  const response = await fetch('/api/notebooks', { signal });
  if (!response.ok) throw new Error('Notebook 服务不可用');
  return response.json();
}

export async function createNotebook(payload: NotebookPayload): Promise<BackendNotebook> {
  const response = await fetch('/api/notebooks', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
  if (!response.ok) throw new Error('Notebook 保存失败');
  return response.json();
}

export async function removeNotebook(id: number): Promise<void> {
  const response = await fetch(`/api/notebooks/${id}`, { method: 'DELETE' });
  if (!response.ok && response.status !== 404) throw new Error('Notebook 删除失败');
}

export async function evaluateFormula(
  expression: string,
  inputs: Array<{ alias: string; points: Array<{ date: string; value: number }> }>,
  alignment: 'inner' | 'left',
  signal?: AbortSignal,
): Promise<{ points: Array<{ date: string; value: number }>; variables: string[]; warnings: string[] }> {
  const response = await fetch('/api/analysis/evaluate', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ expression, inputs, alignment }),
    signal,
  });
  if (!response.ok) {
    const error = await response.json().catch(() => ({ detail: '公式无法计算' }));
    throw new Error(error.detail ?? '公式无法计算');
  }
  return response.json();
}
