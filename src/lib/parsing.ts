import { DataError } from './errors'
import { activeRows, type FailureTableValues } from './form-values'
import type { FailureTable } from './reliability'
import { rowTime } from './row-time'

const integerPattern = /^\d+$/
const decimalPattern = /^\d+([.,]\d+)?$/
const decimalComma = ','
const decimalPoint = '.'

function parseInteger(text: string): number | undefined {
    const trimmed = text.trim()
    return integerPattern.test(trimmed) ? Number(trimmed) : undefined
}

function parseDecimal(text: string): number | undefined {
    const trimmed = text.trim()
    return decimalPattern.test(trimmed) ? Number(trimmed.replace(decimalComma, decimalPoint)) : undefined
}

function parsePositiveDecimal(text: string): number | undefined {
    const value = parseDecimal(text)
    return value !== undefined && value > 0 ? value : undefined
}

function parseFailureTable(values: FailureTableValues): FailureTable {
    const initialCount = parseInteger(values.initialCount)
    if (initialCount === undefined) {
        throw new DataError('invalidCount')
    }
    const timeStep = parsePositiveDecimal(values.timeStep)
    if (timeStep === undefined) {
        throw new DataError('invalidStep')
    }
    const rows = activeRows(values)
    return {
        initialCount,
        times: rows.map((_, index) => rowTime(timeStep, index)),
        failures: rows.map((row, index) => {
            // An empty field means no failures were observed in the interval.
            const failures = row.failures.trim() === '' ? 0 : parseInteger(row.failures)
            if (failures === undefined) {
                throw new DataError('invalidFailures', index)
            }
            return failures
        }),
    }
}

export { parseFailureTable, parsePositiveDecimal }
