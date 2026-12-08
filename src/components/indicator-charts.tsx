import { useState } from 'react'
import { Tex } from '@/components/tex'
import { useElementWidth } from '@/hooks/use-element-width'
import { formatIndicator, formatTime } from '@/lib/format'
import type { Indicators } from '@/lib/reliability'

type IndicatorKey = 'unreliability' | 'reliability' | 'density' | 'hazardRate'

type ChartSpec = {
    key: IndicatorKey
    symbol: string
    name: string
    description: string
}

const charts: ChartSpec[] = [
    {
        key: 'unreliability',
        symbol: 'F^*(t)',
        name: 'zawodność',
        description: 'Jaka część wszystkich sztuk jest już zepsuta.',
    },
    {
        key: 'reliability',
        symbol: 'R^*(t)',
        name: 'niezawodność',
        description: 'Jaka część wszystkich sztuk jeszcze działa.',
    },
    {
        key: 'density',
        symbol: 'f^*(t)',
        name: 'gęstość uszkodzeń',
        description: 'Jaka część wszystkich sztuk zepsuła się w danym przedziale czasu.',
    },
    {
        key: 'hazardRate',
        symbol: '\\lambda^*(t)',
        name: 'intensywność uszkodzeń',
        description: 'Jaka część sztuk, które jeszcze działały, zepsuła się w danym przedziale czasu.',
    },
]

const height = 180
const margin = { top: 8, right: 8, bottom: 24, left: 44 }
const tickCount = 4
const barFill = 0.7
const barRadius = 4
const minLabelSpacing = 32

function niceMax(value: number): number {
    if (!(value > 0)) {
        return 1
    }
    const magnitude = 10 ** Math.floor(Math.log10(value / tickCount))
    const step = [1, 2, 2.5, 5, 10].map((factor) => factor * magnitude).find((s) => s * tickCount >= value)
    return (step ?? 10 * magnitude) * tickCount
}

function barPath(x: number, y: number, width: number, barHeight: number): string {
    const r = Math.min(barRadius, width / 2, barHeight)
    const bottom = y + barHeight
    return [
        `M${x},${bottom}`,
        `V${y + r}`,
        `Q${x},${y} ${x + r},${y}`,
        `H${x + width - r}`,
        `Q${x + width},${y} ${x + width},${y + r}`,
        `V${bottom}`,
        'Z',
    ].join(' ')
}

function BarChart({ rows, spec }: { rows: Indicators[]; spec: ChartSpec }) {
    const [ref, width] = useElementWidth<HTMLDivElement>()
    const [hovered, setHovered] = useState<number>()

    const values = rows.map((row) => row[spec.key])
    const max = niceMax(Math.max(0, ...values.filter((value) => Number.isFinite(value))))
    const plotWidth = Math.max(0, width - margin.left - margin.right)
    const plotHeight = height - margin.top - margin.bottom
    const band = rows.length === 0 ? 0 : plotWidth / rows.length
    const barWidth = Math.max(1, band * barFill)
    const labelEvery = Math.max(1, Math.ceil(minLabelSpacing / Math.max(band, 1)))
    const y = (value: number) => margin.top + plotHeight * (1 - value / max)
    const ticks = Array.from({ length: tickCount + 1 }, (_, index) => (max * index) / tickCount)
    const hoveredRow = hovered === undefined ? undefined : rows[hovered]

    return (
        <figure className="flex flex-col gap-2">
            <figcaption className="flex flex-col gap-1 text-sm">
                <span>
                    <Tex>{spec.symbol}</Tex> <span className="text-muted-foreground">- {spec.name}</span>
                </span>
                <span className="text-muted-foreground">{spec.description}</span>
            </figcaption>
            <div ref={ref} className="relative" onMouseLeave={() => setHovered(undefined)}>
                {width > 0 && (
                    <svg width={width} height={height} role="img" aria-label={`Wykres słupkowy: ${spec.name}`}>
                        {ticks.map((tick) => (
                            <g key={tick}>
                                <line
                                    x1={margin.left}
                                    x2={width - margin.right}
                                    y1={y(tick)}
                                    y2={y(tick)}
                                    className="stroke-border"
                                />
                                <text
                                    x={margin.left - 6}
                                    y={y(tick)}
                                    textAnchor="end"
                                    dominantBaseline="middle"
                                    className="fill-muted-foreground text-[10px] tabular-nums"
                                >
                                    {formatIndicator(tick)}
                                </text>
                            </g>
                        ))}
                        {rows.map((row, index) => {
                            const value = values[index]
                            const x = margin.left + index * band
                            const top = Number.isFinite(value) ? y(value) : y(0)
                            return (
                                <g key={row.time}>
                                    {top < y(0) && (
                                        <path
                                            d={barPath(x + (band - barWidth) / 2, top, barWidth, y(0) - top)}
                                            className="fill-(--chart-bar)"
                                            opacity={hovered === undefined || hovered === index ? 1 : 0.5}
                                        />
                                    )}
                                    {index % labelEvery === 0 && (
                                        <text
                                            x={x + band / 2}
                                            y={height - 8}
                                            textAnchor="middle"
                                            className="fill-muted-foreground text-[10px] tabular-nums"
                                        >
                                            {formatTime(row.time)}
                                        </text>
                                    )}
                                    <rect
                                        x={x}
                                        y={margin.top}
                                        width={band}
                                        height={plotHeight}
                                        fill="transparent"
                                        onMouseEnter={() => setHovered(index)}
                                    />
                                </g>
                            )
                        })}
                        <line
                            x1={margin.left}
                            x2={width - margin.right}
                            y1={y(0)}
                            y2={y(0)}
                            className="stroke-muted-foreground"
                        />
                    </svg>
                )}
                {hoveredRow !== undefined && hovered !== undefined && (
                    <div
                        className="pointer-events-none absolute z-10 -translate-x-1/2 -translate-y-full rounded-md border bg-popover px-2 py-1 text-xs whitespace-nowrap text-popover-foreground shadow-md"
                        style={{
                            left: margin.left + (hovered + 0.5) * band,
                            top: Math.min(y(Number.isFinite(values[hovered]) ? values[hovered] : 0), y(0)) - 4,
                        }}
                    >
                        <div className="text-muted-foreground">
                            t = {formatTime(hoveredRow.time)}
                        </div>
                        <div className="font-medium tabular-nums">{formatIndicator(values[hovered])}</div>
                    </div>
                )}
            </div>
        </figure>
    )
}

function IndicatorCharts({ rows }: { rows: Indicators[] }) {
    return (
        <div className="grid gap-6 sm:grid-cols-2">
            {charts.map((spec) => (
                <BarChart key={spec.key} rows={rows} spec={spec} />
            ))}
        </div>
    )
}

export { IndicatorCharts }
