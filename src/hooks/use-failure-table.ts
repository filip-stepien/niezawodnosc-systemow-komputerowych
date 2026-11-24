import { useState } from 'react'
import { parseDataFile, serializeDataFile } from '@/lib/data-file'
import {
    exampleValues,
    withExample,
    withLoaded,
    withNewRow,
    withoutRow,
    withRowFailures,
    withRowRemoving,
    type FailureTableValues,
} from '@/lib/form-values'
import { parseFailureTable } from '@/lib/parsing'
import { computeResults, type Results } from '@/lib/reliability'

type Outcome = { kind: 'pending' } | { kind: 'results'; results: Results } | { kind: 'error'; error: unknown }

const pending: Outcome = { kind: 'pending' }

function computeOutcome(values: FailureTableValues): Outcome {
    try {
        return { kind: 'results', results: computeResults(parseFailureTable(values)) }
    } catch (error) {
        return { kind: 'error', error }
    }
}

function useFailureTable() {
    const [values, setValues] = useState(exampleValues)
    const [outcome, setOutcome] = useState(pending)

    const edit = (update: (values: FailureTableValues) => FailureTableValues) => {
        setValues(update)
        setOutcome(pending)
    }

    return {
        values,
        outcome,
        setInitialCount: (value: string) => edit((current) => ({ ...current, initialCount: value })),
        setTimeStep: (value: string) => edit((current) => ({ ...current, timeStep: value })),
        updateRow: (id: number, failures: string) => edit((current) => withRowFailures(current, id, failures)),
        addRow: () => edit(withNewRow),
        removeRow: (id: number) => edit((current) => withRowRemoving(current, id)),
        finishRowRemoval: (id: number) => setValues((current) => withoutRow(current, id)),
        loadExample: () => edit(withExample),
        compute: () => setOutcome(computeOutcome(values)),
        /** Replaces the data with a saved file and shows its results right away. */
        loadFile: (text: string) => {
            try {
                const next = withLoaded(values, parseDataFile(text))
                setValues(next)
                setOutcome(computeOutcome(next))
            } catch (error) {
                setOutcome({ kind: 'error', error })
            }
        },
        /** The file contents to save, available once the current data has results. */
        savedFile: () => (outcome.kind === 'results' ? serializeDataFile(values, outcome.results) : undefined),
    }
}

export { useFailureTable }
