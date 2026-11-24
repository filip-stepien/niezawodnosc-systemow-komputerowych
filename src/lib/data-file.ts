import { DataError } from './errors'
import type { FailureTableValues, LoadedValues } from './form-values'
import { parseFailureTable, parsePositiveDecimal } from './parsing'
import type { Indicators, Results } from './reliability'

const indentation = 2

const fileExtension = '.json'
const fileType = 'application/json'
const defaultFileName = `wskazniki-niezawodnosci${fileExtension}`

type ResultRecord = {
    t: number
    F: number
    R: number
    f: number
    /** `null` where λ*(t) is undefined because no element survived to the interval. */
    lambda: number | null
}

type DataFile = {
    data: {
        n0: number
        T: number
        m: number[]
    }
    results: ResultRecord[]
    /** E*T, with failures placed in the middle of their intervals. */
    ET: number
    /** False when some elements outlived the last measurement, so `ET` is too low. */
    ETcomplete: boolean
}

function toResultRecord(row: Indicators): ResultRecord {
    return {
        t: row.time,
        F: row.unreliability,
        R: row.reliability,
        f: row.density,
        lambda: Number.isNaN(row.hazardRate) ? null : row.hazardRate,
    }
}

function serializeDataFile(values: FailureTableValues, results: Results): string {
    const table = parseFailureTable(values)
    const file: DataFile = {
        data: {
            n0: table.initialCount,
            T: parsePositiveDecimal(values.timeStep) ?? Number.NaN,
            m: table.failures,
        },
        results: results.rows.map(toResultRecord),
        ET: results.meanTime.value,
        ETcomplete: results.meanTime.complete,
    }
    return `${compactRows(JSON.stringify(file, null, indentation))}\n`
}

/** Puts each number array and each result record on its own line, so the file reads like a table. */
function compactRows(json: string): string {
    return json
        .replace(/\[\s*([-\d.,\s]+?)\s*\]/g, (_, items: string) => `[${items.split(/,\s*/).join(', ')}]`)
        .replace(/\{\s*("t":[^{}]*?)\s*\}/g, (_, fields: string) => `{ ${fields.replace(/\s*\n\s*/g, ' ')} }`)
}

function isRecord(value: unknown): value is Record<string, unknown> {
    return typeof value === 'object' && value !== null && !Array.isArray(value)
}

function isNumber(value: unknown): value is number {
    return typeof value === 'number' && Number.isFinite(value)
}

/**
 * Reads only the input data: results are always recomputed, so a hand-edited file
 * cannot show indicators that do not match its data. A file is recognised by its
 * structure: `data` must hold the numbers `n0` and `T` and the number array `m`.
 */
function parseDataFile(text: string): LoadedValues {
    let file: unknown
    try {
        file = JSON.parse(text)
    } catch {
        throw new DataError('invalidFile')
    }
    if (!isRecord(file) || !isRecord(file.data)) {
        throw new DataError('invalidFile')
    }
    const { n0, T, m } = file.data
    if (!isNumber(n0) || !isNumber(T) || !Array.isArray(m) || !m.every(isNumber)) {
        throw new DataError('invalidFile')
    }
    return { initialCount: String(n0), timeStep: String(T), failures: m.map(String) }
}

export { defaultFileName, fileExtension, fileType, parseDataFile, serializeDataFile }
export type { DataFile }
