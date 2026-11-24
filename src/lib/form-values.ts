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

/** Data read from outside the form (the example or a file), before rows get their ids. */
type LoadedValues = {
    initialCount: string
    timeStep: string
    failures: string[]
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

/** Loads new data while keeping existing rows in place, so the table animates instead of being rebuilt. */
function withLoaded(values: FailureTableValues, loaded: LoadedValues): FailureTableValues {
    let next = 0
    const rows = values.rows.map((row) => {
        if (row.removing) {
            return row
        }
        const failures = loaded.failures[next++]
        return failures === undefined ? { ...row, removing: true } : { ...row, failures }
    })
    const addedRows = loaded.failures.slice(next).map((failures) => createRow(failures))
    return { initialCount: loaded.initialCount, timeStep: loaded.timeStep, rows: [...rows, ...addedRows] }
}

function withExample(values: FailureTableValues): FailureTableValues {
    return withLoaded(values, {
        initialCount: String(bookExample.initialCount),
        timeStep: String(bookExample.timeStep),
        failures: bookExample.failures.map(String),
    })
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

export { activeRows, exampleValues, withExample, withLoaded, withNewRow, withoutRow, withRowFailures, withRowRemoving }
export type { FailureTableValues, LoadedValues, RowValues }
