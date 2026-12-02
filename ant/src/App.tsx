import { useEffect, useMemo, useState } from 'react';
import {
  AreaChartOutlined,
  BarChartOutlined,
  BookOutlined,
  DatabaseOutlined,
  DeleteOutlined,
  PlusOutlined,
  SaveOutlined,
  SearchOutlined,
} from '@ant-design/icons';
import { Button, Input, Modal, Segmented, Select, Space, Tag, Tooltip, message } from 'antd';
import ReactECharts from 'echarts-for-react';
import { KLineChart } from 'kline-charts-react';
import {
  createNotebook,
  fetchHealth,
  fetchInstruments,
  fetchMarketSeries,
  fetchNotebooks,
  removeNotebook,
  tushareProvider,
} from './api';
import type { MarketSeriesMeta } from './api';
import type { DerivedSeries } from './analysisTypes';
import { calculateFormula } from './analysisPipeline';
import { DerivedSeriesModal } from './DerivedSeriesModal';
import { instruments, makeKline, type KlinePoint } from './mockData';

type View = 'detail' | 'compare';
type Period = 'daily' | 'weekly' | 'monthly';
type Adjust = 'none' | 'qfq' | 'hfq';
type Field = 'close' | 'changePercent' | 'volume' | 'amount';
type AxisChoice = 'auto' | 'left' | 'right';
type Notebook = { id: string | number; name: string; symbols: string[]; mode: View; derivedSeries?: DerivedSeries[]; normalization?: string; rangeLimit?: number; period?: Period; adjust?: Adjust; field?: Field; dateRange?: [string, string] | null; axisOverrides?: Record<string, AxisChoice> };

const seedNotebooks: Notebook[] = [
  { id: 'market-core', name: '核心宽基对比', symbols: ['000300.SH', '399006.SZ'], mode: 'compare' },
  { id: 'hs300-track', name: '沪深300跟踪', symbols: ['000300.SH', '510300.SH'], mode: 'compare' },
];

function getName(code: string, options = instruments) {
  return options.find((item) => item.value === code)?.label ?? code;
}

function App() {
  const [view, setView] = useState<View>('detail');
  const [symbol, setSymbol] = useState('000300.SH');
  const [compareSymbols, setCompareSymbols] = useState(['000300.SH', '399006.SZ']);
  const [normalization, setNormalization] = useState('normalized');
  const [rangeLimit, setRangeLimit] = useState(260);
  const [period, setPeriod] = useState<Period>('daily');
  const [adjust, setAdjust] = useState<Adjust>('qfq');
  const [field, setField] = useState<Field>('close');
  const [dateRange, setDateRange] = useState<[string, string] | null>(null);
  const [axisOverrides, setAxisOverrides] = useState<Record<string, AxisChoice>>({});
  const [derivedSeries, setDerivedSeries] = useState<DerivedSeries[]>([]);
  const [compareData, setCompareData] = useState<Record<string, KlinePoint[]>>(() => Object.fromEntries(
    compareSymbols.map((code) => [code, makeKline(code, 260)]),
  ));
  const [compareMeta, setCompareMeta] = useState<Record<string, MarketSeriesMeta>>({});
  const [dataMode, setDataMode] = useState<'tushare' | 'cache' | 'mock' | 'offline'>('offline');
  const [notebooks, setNotebooks] = useState<Notebook[]>(() => {
    const saved = localStorage.getItem('tushare-notebooks');
    return saved ? JSON.parse(saved) : seedNotebooks;
  });
  const [saveOpen, setSaveOpen] = useState(false);
  const [processingOpen, setProcessingOpen] = useState(false);
  const [notebookName, setNotebookName] = useState('');
  const [search, setSearch] = useState('');
  const [instrumentOptions, setInstrumentOptions] = useState(instruments);

  useEffect(() => {
    const controller = new AbortController();
    fetchHealth(controller.signal)
      .then((health) => setDataMode(health.dataMode))
      .catch(() => setDataMode('offline'));
    fetchNotebooks(controller.signal)
      .then((items) => {
        if (!items.length) return;
        setNotebooks(items.map((item) => ({
          id: item.id,
          name: item.name,
          symbols: item.symbols,
          mode: item.mode,
          derivedSeries: (item.settings.derivedSeries as DerivedSeries[] | undefined) ?? [],
          normalization: String(item.settings.normalization ?? 'normalized'),
          rangeLimit: Number(item.settings.rangeLimit ?? 260),
          period: (item.settings.frequency as Period | undefined) ?? 'daily',
          adjust: (item.settings.adjustment as Adjust | undefined) ?? 'qfq',
          field: (item.settings.field as Field | undefined) ?? 'close',
          dateRange: (item.settings.dateRange as [string, string] | null | undefined) ?? null,
          axisOverrides: (item.settings.axisOverrides as Record<string, AxisChoice> | undefined) ?? {},
        })));
      })
      .catch(() => undefined);
    return () => controller.abort();
  }, []);

  useEffect(() => {
    const query = search.trim();
    if (!query) {
      setInstrumentOptions(instruments);
      return;
    }
    const controller = new AbortController();
    const timer = window.setTimeout(() => {
      fetchInstruments(query, controller.signal)
        .then((items) => setInstrumentOptions(items.map((item) => ({
          label: item.name,
          value: item.ts_code,
          type: item.asset_type === 'stock' ? '股票' : item.asset_type === 'etf' ? 'ETF' : '指数',
        }))))
        .catch(() => undefined);
    }, 250);
    return () => {
      window.clearTimeout(timer);
      controller.abort();
    };
  }, [search]);

  useEffect(() => {
    if (!derivedSeries.some((item) => !item.points?.length)) return;
    setDerivedSeries((current) => current.map((series) => {
      if (series.points?.length) return series;
      try {
        const inputs = series.inputSymbols.map((inputSymbol, index) => ({
          alias: String.fromCharCode(65 + index),
          symbol: inputSymbol,
          points: compareData[inputSymbol] ?? [],
        }));
        return { ...series, points: calculateFormula(series.expression, inputs, series.alignment).points };
      } catch {
        return series;
      }
    }));
  }, [compareData]);

  useEffect(() => {
    const controller = new AbortController();
    fetchMarketSeries(compareSymbols, {
      limit: dateRange ? 5000 : rangeLimit,
      period,
      adjust,
      start: dateRange?.[0],
      end: dateRange?.[1],
    }, controller.signal)
      .then((result) => {
        setCompareData(Object.fromEntries(Object.entries(result).map(([code, item]) => [code, item.points])));
        setCompareMeta(Object.fromEntries(Object.entries(result).map(([code, item]) => [code, item.meta])));
      })
      .catch(() => {
        setDataMode('offline');
        setCompareData(Object.fromEntries(
          compareSymbols.map((code) => [code, makeKline(code, 260)]),
        ));
      });
    return () => controller.abort();
  }, [adjust, compareSymbols, dateRange, period, rangeLimit]);

  const filtered = instrumentOptions.filter((item) =>
    `${item.label}${item.value}`.toLowerCase().includes(search.toLowerCase()),
  );

  const compareOption = useMemo(() => {
    const sets = compareSymbols.map((code) => ({ code, data: compareData[code] ?? [] }));
    const dateSets = sets.map(({ data }) => new Set(data.map((point) => point.date)));
    const dates = (sets[0]?.data.map((point) => point.date) ?? [])
      .filter((date) => dateSets.every((set) => set.has(date)));
    const pointMaps = new Map(sets.map(({ code, data }) => [code, new Map(data.map((point) => [point.date, point]))]));
    const maxima = Object.fromEntries(sets.map(({ code }) => [code, Math.max(...dates.map((date) => Math.abs(Number(pointMaps.get(code)?.get(date)?.[field] ?? 0))), 0)]));
    const nonZeroMaxima = Object.values(maxima).filter((value) => value > 0);
    const largest = Math.max(...nonZeroMaxima, 0);
    const autoRight = new Set(normalization === 'raw' && nonZeroMaxima.length > 1
      ? Object.entries(maxima).filter(([, value]) => value > 0 && largest / value >= 10).map(([code]) => code)
      : []);
    const usesRightAxis = (code: string) => axisOverrides[code] === 'right' || (axisOverrides[code] !== 'left' && autoRight.has(code));
    const hasSecondaryAxis = normalization === 'raw' && (sets.some(({ code }) => usesRightAxis(code)) || derivedSeries.some((item) => item.unit === 'ratio' || item.unit === 'percent'));
    const fieldLabels: Record<Field, string> = { close: '收盘价', changePercent: '涨跌幅 %', volume: '成交量', amount: '成交额' };
    return {
      animation: false,
      color: ['#1677ff', '#e8590c', '#16a085', '#8e44ad'],
      tooltip: { trigger: 'axis', valueFormatter: (value: number) => value.toFixed(2) },
      legend: {
        top: 14,
        left: 18,
        right: 18,
        itemGap: 18,
        textStyle: { color: '#5a6573' },
      },
      grid: { left: 62, right: 46, top: 92, bottom: 64 },
      xAxis: {
        type: 'category',
        data: dates,
        boundaryGap: false,
        axisLine: { lineStyle: { color: '#cbd3dc' } },
        axisLabel: { color: '#6b7683' },
      },
      yAxis: [{
        type: 'value',
        scale: true,
        name: normalization === 'normalized' ? '基准 = 100' : fieldLabels[field],
        nameGap: 16,
        splitLine: { lineStyle: { color: '#edf0f3' } },
        axisLabel: { color: '#6b7683' },
      }, ...(hasSecondaryAxis ? [{ type: 'value', scale: true, name: '比率 / 百分比', splitLine: { show: false } }] : [])],
      dataZoom: [
        { type: 'inside', start: 35, end: 100 },
        { type: 'slider', start: 35, end: 100, height: 20, bottom: 18 },
      ],
      series: [
        ...sets.map(({ code, data }) => {
        const values = pointMaps.get(code);
        const start = values?.get(dates[0])?.close || 1;
        return {
          name: getName(code, instrumentOptions),
          type: 'line',
          showSymbol: false,
          lineStyle: { width: 2 },
          emphasis: { focus: 'series' },
          yAxisIndex: hasSecondaryAxis && usesRightAxis(code) ? 1 : 0,
          data: dates.map((date) => {
            const value = values?.get(date)?.[field];
            if (value === undefined) return null;
            return normalization === 'normalized' ? +((value / start) * 100).toFixed(2) : value;
          }),
        };
        }),
        ...derivedSeries.map((series) => {
          const values = new Map(series.points.map((point) => [point.date, point.value]));
          const start = series.points[0]?.value || 1;
          return {
            name: series.name,
            type: 'line',
            showSymbol: false,
            connectNulls: false,
            lineStyle: { width: 2, type: 'dashed' },
            emphasis: { focus: 'series' },
            yAxisIndex: hasSecondaryAxis && (series.unit === 'ratio' || series.unit === 'percent') ? 1 : 0,
            data: dates.map((date) => {
              const value = values.get(date);
              if (value === undefined) return null;
              return normalization === 'normalized' ? +((value / start) * 100).toFixed(2) : +value.toFixed(4);
            }),
          };
        }),
      ],
    };
  }, [axisOverrides, compareData, compareSymbols, derivedSeries, field, normalization]);

  const comparisonAsOf = useMemo(() => {
    const dates = compareSymbols.map((code) => compareMeta[code]?.asOf).filter(Boolean) as string[];
    return dates.length ? dates.sort()[0] : null;
  }, [compareMeta, compareSymbols]);

  const persist = (next: Notebook[]) => {
    setNotebooks(next);
    localStorage.setItem('tushare-notebooks', JSON.stringify(next));
  };

  const saveNotebook = async () => {
    if (!notebookName.trim()) return;
    const draft = {
      id: crypto.randomUUID(),
      name: notebookName.trim(),
      symbols: view === 'detail' ? [symbol] : compareSymbols,
      mode: view,
      derivedSeries: view === 'compare' ? derivedSeries : [],
      normalization,
      rangeLimit,
      period,
      adjust,
      field,
      dateRange,
      axisOverrides,
    };
    let saved: Notebook = draft;
    try {
      const derivedDefinitions = draft.derivedSeries.map(({ points: _points, ...definition }) => definition);
      const response = await createNotebook({
        name: draft.name,
        symbols: draft.symbols,
        mode: draft.mode,
        settings: {
          schemaVersion: 1,
          derivedSeries: derivedDefinitions,
          normalization,
          frequency: period,
          adjustment: adjust,
          rangeLimit,
          field,
          dateRange,
          axisOverrides,
        },
      });
      saved = { ...draft, id: response.id };
    } catch {
      message.warning('后端不可用，已保存在当前浏览器');
    }
    const next = [...notebooks, saved];
    persist(next);
    setNotebookName('');
    setSaveOpen(false);
    message.success('研究组合已保存');
  };

  const openNotebook = (book: Notebook) => {
    setView(book.mode);
    if (book.mode === 'detail') setSymbol(book.symbols[0]);
    else {
      setCompareSymbols(book.symbols);
      setDerivedSeries(book.derivedSeries ?? []);
      setNormalization(book.normalization ?? 'normalized');
      setRangeLimit(book.rangeLimit ?? 260);
      setPeriod(book.period ?? 'daily');
      setAdjust(book.adjust ?? 'qfq');
      setField(book.field ?? 'close');
      setDateRange(book.dateRange ?? null);
      setAxisOverrides(book.axisOverrides ?? {});
    }
  };

  return (
    <div className="app-shell">
      <header className="topbar">
        <div className="brand">
          <div className="brand-mark"><AreaChartOutlined /></div>
          <div><strong>Tushare 研究台</strong><span>本地市场数据工作台</span></div>
        </div>
        <div className="top-actions">
          <Tag color={dataMode === 'tushare' ? 'green' : dataMode === 'cache' ? 'blue' : dataMode === 'mock' ? 'gold' : 'default'}>
            <span className="status-dot" />{dataMode === 'tushare' ? 'Tushare 数据' : dataMode === 'cache' ? '真实缓存数据' : dataMode === 'mock' ? '演示数据' : '离线模式'}
          </Tag>
        </div>
      </header>

      <aside className="sidebar">
        <div className="search-wrap">
          <Input
            value={search}
            onChange={(event) => setSearch(event.target.value)}
            prefix={<SearchOutlined />}
            placeholder="搜索代码或名称"
            allowClear
          />
        </div>
        <nav className="nav-section">
          <div className="section-label">市场</div>
          <button className={view === 'detail' ? 'nav-item active' : 'nav-item'} onClick={() => setView('detail')}>
            <BarChartOutlined /> 行情详情
          </button>
          <button className={view === 'compare' ? 'nav-item active' : 'nav-item'} onClick={() => setView('compare')}>
            <AreaChartOutlined /> 多标的对比
          </button>
        </nav>

        <div className="instrument-list">
          <div className="section-label">常用标的</div>
          {filtered.map((item) => (
            <button
              key={item.value}
              className={`instrument ${symbol === item.value && view === 'detail' ? 'selected' : ''}`}
              onClick={() => { setSymbol(item.value); setView('detail'); }}
            >
              <span><strong>{item.label}</strong><small>{item.value}</small></span>
              <em>{item.type}</em>
            </button>
          ))}
        </div>

        <div className="notebooks">
          <div className="section-heading"><span>Notebook</span><Tooltip title="保存当前视图"><Button type="text" size="small" icon={<PlusOutlined />} onClick={() => setSaveOpen(true)} /></Tooltip></div>
          {notebooks.map((book) => (
            <div className="notebook-row" key={book.id}>
              <button onClick={() => openNotebook(book)}><BookOutlined /><span>{book.name}<small>{book.symbols.length} 个标的</small></span></button>
              <Tooltip title="删除"><Button type="text" size="small" icon={<DeleteOutlined />} onClick={async () => {
                if (typeof book.id === 'number') await removeNotebook(book.id).catch(() => undefined);
                persist(notebooks.filter((item) => item.id !== book.id));
              }} /></Tooltip>
            </div>
          ))}
        </div>
      </aside>

      <main className="workspace">
        <div className="workspace-head">
          <div className="workspace-title">
            <div className="eyebrow">{view === 'detail' ? '行情详情' : '比较研究'}</div>
            <h1>{view === 'detail' ? getName(symbol, instrumentOptions) : '市场基准对比'}</h1>
            <div className="symbol-line">{view === 'detail' ? symbol : `${compareSymbols.length} 个标的 · 日线`}</div>
          </div>
          <div className="workspace-controls">
            <div className="filter-row">
            {view === 'compare' && (
              <Select
                value={rangeLimit}
                onChange={setRangeLimit}
                options={[
                  { label: '近 1 年', value: 260 },
                  { label: '近 3 年', value: 750 },
                  { label: '近 5 年', value: 1250 },
                ]}
                style={{ width: 110 }}
              />
            )}
            {view === 'compare' && (
              <Space.Compact className="date-range-control">
                <Input type="date" value={dateRange?.[0] ?? ''} aria-label="开始日期" onChange={(event) => {
                  const start = event.target.value;
                  setDateRange(start ? [start, dateRange?.[1] ?? new Date().toISOString().slice(0, 10)] : null);
                }} />
                <Input type="date" value={dateRange?.[1] ?? ''} aria-label="结束日期" onChange={(event) => {
                  const end = event.target.value;
                  setDateRange(end ? [dateRange?.[0] ?? end, end] : null);
                }} />
              </Space.Compact>
            )}
            {(
              <Select value={period} onChange={setPeriod} options={[
                { label: '日线', value: 'daily' }, { label: '周线', value: 'weekly' }, { label: '月线', value: 'monthly' },
              ]} style={{ width: 90 }} />
            )}
            {(
              <Select value={adjust} onChange={setAdjust} options={[
                { label: '前复权', value: 'qfq' }, { label: '后复权', value: 'hfq' }, { label: '不复权', value: 'none' },
              ]} style={{ width: 100 }} />
            )}
            </div>
            <div className="action-row">
            {view === 'compare' && (
              <Select value={field} onChange={setField} options={[
                { label: '收盘价', value: 'close' }, { label: '涨跌幅', value: 'changePercent' },
                { label: '成交量', value: 'volume' }, { label: '成交额', value: 'amount' },
              ]} style={{ width: 100 }} />
            )}
            {view === 'compare' && (
              <Segmented
                value={normalization}
                onChange={(value) => setNormalization(String(value))}
                options={[{ label: '归一化', value: 'normalized' }, { label: '原始值', value: 'raw' }]}
              />
            )}
            <Button icon={<SaveOutlined />} onClick={() => setSaveOpen(true)}>保存视图</Button>
            </div>
          </div>
        </div>

        {view === 'detail' ? (
          <section className="chart-surface">
            <KLineChart
              key={symbol}
              symbol={symbol}
              dataProvider={tushareProvider}
              height="100%"
              period={period}
              adjust={adjust === 'none' ? '' : adjust}
              showPeriodSelector={false}
              defaultIndicators={['ma', 'volume', 'macd']}
              visibleCount={100}
            />
          </section>
        ) : (
          <section className="chart-surface compare-surface">
            <div className="compare-toolbar">
              <Select
                className="instrument-picker"
                mode="multiple"
                value={compareSymbols}
                onChange={(value) => {
                  if (!value.length) return;
                  setCompareSymbols(value);
                  setDerivedSeries([]);
                }}
                options={instrumentOptions.map((item) => ({ label: `${item.label} · ${item.value}`, value: item.value }))}
                maxTagCount="responsive"
                style={{ minWidth: 360 }}
              />
              <Space className="axis-controls" size={6} wrap>
                {compareSymbols.map((code) => (
                  <Select
                    key={code}
                    size="small"
                    value={axisOverrides[code] ?? 'auto'}
                    onChange={(value) => setAxisOverrides((current) => ({ ...current, [code]: value }))}
                    options={[
                      { label: `${getName(code, instrumentOptions)} · 自动轴`, value: 'auto' },
                      { label: `${getName(code, instrumentOptions)} · 左轴`, value: 'left' },
                      { label: `${getName(code, instrumentOptions)} · 右轴`, value: 'right' },
                    ]}
                    style={{ minWidth: 150 }}
                  />
                ))}
              </Space>
              <div className="compare-actions">
                <Button onClick={() => setProcessingOpen(true)}>ƒx&nbsp; 派生序列{derivedSeries.length ? ` (${derivedSeries.length})` : ''}</Button>
                <span className="hint"><DatabaseOutlined /> 缓存优先 · 日频收盘价{comparisonAsOf ? ` · 截止 ${comparisonAsOf}` : ''}</span>
              </div>
            </div>
            <ReactECharts option={compareOption} style={{ flex: 1, minHeight: 480 }} notMerge />
          </section>
        )}
      </main>

      <Modal title="保存为 Notebook" open={saveOpen} onCancel={() => setSaveOpen(false)} onOk={saveNotebook} okText="保存" cancelText="取消">
        <p className="modal-copy">保存当前标的、视图类型和对比设置，之后可以从左侧快速恢复。</p>
        <Input autoFocus value={notebookName} onChange={(event) => setNotebookName(event.target.value)} placeholder="例如：核心指数观察" onPressEnter={saveNotebook} />
      </Modal>

      <DerivedSeriesModal
        open={processingOpen}
        symbols={compareSymbols}
        seriesData={compareData}
        derivedSeries={derivedSeries}
        onClose={() => setProcessingOpen(false)}
        onAdd={(series) => setDerivedSeries((current) => [...current, series])}
        onDelete={(id) => setDerivedSeries((current) => current.filter((series) => series.id !== id))}
      />
    </div>
  );
}

export default App;
