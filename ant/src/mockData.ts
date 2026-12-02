export type KlinePoint = {
  date: string;
  open: number;
  close: number;
  high: number;
  low: number;
  volume: number;
  amount: number;
  changePercent: number;
};

const profiles: Record<string, { base: number; drift: number; phase: number }> = {
  '000300.SH': { base: 3528, drift: 0.42, phase: 0 },
  '399006.SZ': { base: 2186, drift: 0.58, phase: 1.7 },
  '510300.SH': { base: 3.68, drift: 0.0005, phase: 0.6 },
  '600519.SH': { base: 1482, drift: 0.16, phase: 2.4 },
};

export function makeKline(symbol: string, count = 260): KlinePoint[] {
  const p = profiles[symbol] ?? profiles['000300.SH'];
  const result: KlinePoint[] = [];
  let previous = p.base;
  const cursor = new Date('2025-09-18T00:00:00');
  cursor.setDate(cursor.getDate() - count * 1.45);

  while (result.length < count) {
    cursor.setDate(cursor.getDate() + 1);
    if (cursor.getDay() === 0 || cursor.getDay() === 6) continue;
    const i = result.length;
    const wave = Math.sin(i / 11 + p.phase) * p.base * 0.003;
    const shock = Math.sin(i * 1.83 + p.phase) * p.base * 0.0022;
    const close = Math.max(previous + p.drift + wave + shock, p.base * 0.45);
    const open = previous + Math.sin(i * 0.91) * p.base * 0.0015;
    const high = Math.max(open, close) * (1 + 0.003 + Math.abs(Math.sin(i)) * 0.004);
    const low = Math.min(open, close) * (1 - 0.003 - Math.abs(Math.cos(i)) * 0.003);
    const volume = Math.round(8.2e7 + Math.abs(Math.sin(i / 4)) * 7.5e7);
    result.push({
      date: cursor.toISOString().slice(0, 10),
      open: +open.toFixed(3),
      close: +close.toFixed(3),
      high: +high.toFixed(3),
      low: +low.toFixed(3),
      volume,
      amount: +(volume * close).toFixed(2),
      changePercent: +(((close - previous) / previous) * 100).toFixed(2),
    });
    previous = close;
  }
  return result;
}

export const instruments = [
  { label: '沪深300', value: '000300.SH', type: '指数' },
  { label: '创业板指', value: '399006.SZ', type: '指数' },
  { label: '沪深300ETF', value: '510300.SH', type: 'ETF' },
  { label: '贵州茅台', value: '600519.SH', type: '股票' },
];
