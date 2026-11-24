import { bookExample } from '@/constants/example'

type RowValues = {
    id: number
    failures: string
    /** Still shown while its removal animation plays, but no longer part of the data. */
    removing?: boolean
}

type FailureTableValues = {
    initialCount: string
    timeStep: string
    rows: RowValues[]
}

const defaultFailures = '0'

let nextRowId = 0

function createRow(failures = defaultFailures): RowValues {
    return { id: nextRowId++, failures }
}

function activeRows(values: FailureTableValues): RowValues[] {
    return values.rows.filter((row) => !row.removing)
}

function exampleValues(): FailureTableValues {
    return {
        initialCount: String(bookExample.initialCount),
        timeStep: String(bookExample.timeStep),
        rows: bookExample.failures.map((failures) => createRow(String(failures))),
    }
}

function withRowFailures(values: FailureTableValues, id: number, failures: string): FailureTableValues {
    return { ...values, rows: values.rows.map((row) => (row.id === id ? { ...row, failures } : row)) }
}

/** Loads the example while keeping existing rows in place, so the table animates instead of being rebuilt. */
function withExample(values: FailureTableValues): FailureTableValues {
    const example = exampleValues()
    let next = 0
    const rows = values.rows.map((row) => {
        if (row.removing) {
            return row
        }
        const replacement = example.rows[next++]
        return replacement === undefined ? { ...row, removing: true } : { ...row, failures: replacement.failures }
    })
    return { ...example, rows: [...rows, ...example.rows.slice(next)] }
}

function withRowRemoving(values: FailureTableValues, id: number): FailureTableValues {
    return { ...values, rows: values.rows.map((row) => (row.id === id ? { ...row, removing: true } : row)) }
}

function withoutRow(values: FailureTableValues, id: number): FailureTableValues {
    return { ...values, rows: values.rows.filter((row) => row.id !== id) }
}

function withNewRow(values: FailureTableValues): FailureTableValues {
    return { ...values, rows: [...values.rows, createRow()] }
}

export { activeRows, exampleValues, withExample, withNewRow, withoutRow, withRowFailures, withRowRemoving }
export type { FailureTableValues, RowValues }
