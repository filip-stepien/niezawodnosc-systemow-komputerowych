import { useState } from 'react'
import {
    exampleValues,
    withExample,
    withNewRow,
    withoutRow,
    withRowFailures,
    withRowRemoving,
    type FailureTableValues,
} from '@/lib/form-values'
import { parseFailureTable } from '@/lib/parsing'
import { computeIndicators, type Indicators } from '@/lib/reliability'

type Outcome = { kind: 'pending' } | { kind: 'results'; rows: Indicators[] } | { kind: 'error'; error: unknown }

const pending: Outcome = { kind: 'pending' }

function computeOutcome(values: FailureTableValues): Outcome {
    try {
        return { kind: 'results', rows: computeIndicators(parseFailureTable(values)) }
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
    }
}

export { useFailureTable }
