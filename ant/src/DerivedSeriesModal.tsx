import { useEffect, useMemo, useState } from 'react';
import { DeleteOutlined, FunctionOutlined, PlusOutlined } from '@ant-design/icons';
import { Alert, Button, Input, Modal, Select, Tag } from 'antd';
import ReactECharts from 'echarts-for-react';
import { calculateFormula } from './analysisPipeline';
import { evaluateFormula } from './api';
import type { DerivedSeries, SeriesUnit } from './analysisTypes';
import { instruments, type KlinePoint } from './mockData';

type Props = {
  open: boolean;
  symbols: string[];
  seriesData: Record<string, KlinePoint[]>;
  derivedSeries: DerivedSeries[];
  onClose: () => void;
  onAdd: (series: DerivedSeries) => void;
  onDelete: (id: string) => void;
};

function getName(symbol: string) {
  return instruments.find((item) => item.value === symbol)?.label ?? symbol;
}

export function DerivedSeriesModal({ open, symbols, seriesData, derivedSeries, onClose, onAdd, onDelete }: Props) {
  const [name, setName] = useState('自定义组合');
  const [expression, setExpression] = useState('A * 2 + B');
  const [alignment, setAlignment] = useState<'inner' | 'left'>('inner');
  const [unit, setUnit] = useState<SeriesUnit>('unknown');
  const [backendPreview, setBackendPreview] = useState<ReturnType<typeof calculateFormula> | null>(null);

  const inputs = useMemo(() => symbols.map((symbol, index) => ({
    alias: String.fromCharCode(65 + index),
    symbol,
    points: seriesData[symbol] ?? [],
  })), [seriesData, symbols]);

  const localPreview = useMemo(() => {
    try {
      return { result: calculateFormula(expression, inputs, alignment), error: '' };
    } catch (error) {
      return { result: null, error: error instanceof Error ? error.message : '公式无法计算' };
    }
  }, [alignment, expression, inputs]);

  useEffect(() => {
    if (!localPreview.result) {
      setBackendPreview(null);
      return;
    }
    const controller = new AbortController();
    const timer = window.setTimeout(() => {
      evaluateFormula(
        expression,
        inputs.map((input) => ({
          alias: input.alias,
          points: input.points.map((point) => ({ date: point.date, value: point.close })),
        })),
        alignment,
        controller.signal,
      )
        .then((result) => setBackendPreview({ points: result.points, variables: result.variables }))
        .catch(() => setBackendPreview(null));
    }, 250);
    return () => {
      window.clearTimeout(timer);
      controller.abort();
    };
  }, [alignment, expression, inputs, localPreview.result]);

  const preview = backendPreview
    ? { result: backendPreview, error: '' }
    : localPreview;

  const chartOption = useMemo(() => ({
    animation: false,
    grid: { left: 48, right: 18, top: 18, bottom: 32 },
    tooltip: { trigger: 'axis' },
    xAxis: {
      type: 'category',
      data: preview.result?.points.map((point) => point.date) ?? [],
      axisLabel: { hideOverlap: true, color: '#7b8792' },
    },
    yAxis: { type: 'value', scale: true, splitLine: { lineStyle: { color: '#edf0f3' } } },
    series: [{
      name: name || '派生序列',
      type: 'line',
      showSymbol: false,
      lineStyle: { width: 2, color: '#7c3aed' },
      data: preview.result?.points.map((point) => point.value) ?? [],
    }],
  }), [name, preview.result]);

  const addSeries = () => {
    if (!preview.result || !name.trim()) return;
    onAdd({
      id: crypto.randomUUID(),
      name: name.trim(),
      expression,
      inputSymbols: symbols,
      alignment,
      unit,
      points: preview.result.points,
    });
  };

  return (
    <Modal
      title="派生序列"
      open={open}
      onCancel={onClose}
      width={720}
      footer={[
        <Button key="close" onClick={onClose}>关闭</Button>,
        <Button key="add" type="primary" icon={<PlusOutlined />} disabled={!preview.result || !name.trim()} onClick={addSeries}>加入图表</Button>,
      ]}
    >
      <p className="pipeline-summary">用当前图表中的序列创建计算结果。输入引用固定为 A、B、C，保存 Notebook 后仍可复现。</p>

      <div className="source-list">
        {inputs.map((input) => (
          <div key={input.alias}>
            <strong>{input.alias}</strong>
            <span>{getName(input.symbol)}</span>
            <small>{input.symbol} · 收盘价</small>
          </div>
        ))}
      </div>

      <div className="formula-grid">
        <label>
          <span>结果名称</span>
          <Input value={name} onChange={(event) => setName(event.target.value)} placeholder="例如：宽基组合" />
        </label>
        <label>
          <span>日期对齐</span>
          <Select
            value={alignment}
            onChange={setAlignment}
            options={[
              { value: 'inner', label: '共同交易日' },
              { value: 'left', label: '以 A 为主' },
            ]}
          />
        </label>
        <label>
          <span>结果单位</span>
          <Select
            value={unit}
            onChange={setUnit}
            options={[
              { value: 'unknown', label: '自动判断' },
              { value: 'price', label: '价格/指数点' },
              { value: 'ratio', label: '比率' },
              { value: 'percent', label: '百分比' },
            ]}
          />
        </label>
      </div>

      <label className="formula-editor" htmlFor="formula-expression">
        <span>公式</span>
        <Input
          id="formula-expression"
          value={expression}
          onChange={(event) => setExpression(event.target.value.toUpperCase())}
          prefix={<FunctionOutlined />}
          status={preview.error ? 'error' : undefined}
        />
      </label>
      <div className="formula-presets">
        <span>快捷公式</span>
        {['A / B', 'A - B', 'A * 2 + B'].map((formula) => (
          <Button key={formula} size="small" onClick={() => setExpression(formula)}>{formula}</Button>
        ))}
        <TooltipTag label="同比、环比" />
      </div>

      {preview.error ? (
        <Alert type="error" showIcon message={preview.error} />
      ) : (
        <Alert type="success" showIcon message={`公式有效 · ${preview.result?.points.length ?? 0} 个数据点`} />
      )}

      <div className="formula-preview">
        <div className="preview-heading">
          <span>结果预览</span>
          <small>仅预览最近 260 个交易日</small>
        </div>
        <ReactECharts option={chartOption} style={{ height: 190 }} notMerge />
      </div>

      {derivedSeries.length > 0 && (
        <div className="derived-list">
          <span>已加入图表</span>
          {derivedSeries.map((series) => (
            <div key={series.id}>
              <span><b>{series.name}</b><small>{series.expression}</small></span>
              <Button type="text" danger icon={<DeleteOutlined />} aria-label={`删除 ${series.name}`} onClick={() => onDelete(series.id)} />
            </div>
          ))}
        </div>
      )}
    </Modal>
  );
}

function TooltipTag({ label }: { label: string }) {
  return <Tag className="planned-tag">{label} · 下一步</Tag>;
}
