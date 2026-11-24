import { validateFailureTable } from './validation'

type FailureTable = {
    initialCount: number
    times: number[]
    failures: number[]
}

type Indicators = {
    time: number
    unreliability: number
    reliability: number
    density: number
    hazardRate: number
}

type Interval = {
    time: number
    length: number
    failures: number
    survivorsBefore: number
}

function toIntervals(table: FailureTable): Interval[] {
    const intervals: Interval[] = []
    let survivorsBefore = table.initialCount
    let previousTime = 0
    table.times.forEach((time, row) => {
        const failures = table.failures[row]
        intervals.push({ time, length: time - previousTime, failures, survivorsBefore })
        survivorsBefore -= failures
        previousTime = time
    })
    return intervals
}

function hazardRate(interval: Interval): number {
    if (interval.survivorsBefore === 0) {
        return Number.NaN
    }
    return interval.failures / (interval.survivorsBefore * interval.length)
}

function indicatorsFor(initialCount: number, interval: Interval): Indicators {
    const survivorsAfter = interval.survivorsBefore - interval.failures
    return {
        time: interval.time,
        unreliability: (initialCount - survivorsAfter) / initialCount,
        reliability: survivorsAfter / initialCount,
        density: interval.failures / (initialCount * interval.length),
        hazardRate: hazardRate(interval),
    }
}

type MeanTime = {
    value: number
    /**
     * False when some elements were still working at the last measurement: their time to
     * failure is unknown, so `value` underestimates E*T.
     */
    complete: boolean
}

type Results = {
    rows: Indicators[]
    meanTime: MeanTime
}

/** E*T with every failure placed in the middle of its interval. */
function meanTime(table: FailureTable, intervals: Interval[]): MeanTime {
    let total = 0
    let failed = 0
    for (const interval of intervals) {
        total += (interval.time - interval.length / 2) * interval.failures
        failed += interval.failures
    }
    return { value: total / table.initialCount, complete: failed === table.initialCount }
}

function computeResults(table: FailureTable): Results {
    validateFailureTable(table)
    const intervals = toIntervals(table)
    return {
        rows: intervals.map((interval) => indicatorsFor(table.initialCount, interval)),
        meanTime: meanTime(table, intervals),
    }
}

export { computeResults }
export type { FailureTable, Indicators, MeanTime, Results }
