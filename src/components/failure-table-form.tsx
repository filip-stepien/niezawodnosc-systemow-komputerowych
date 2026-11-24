import { CircleAlertIcon, PlusIcon } from 'lucide-react'
import { ErrorDescription } from '@/components/error-description'
import { FailureRowsTable } from '@/components/failure-rows-table'
import { OpenFileButton } from '@/components/open-file-button'
import { Tex } from '@/components/tex'
import { Alert, AlertDescription } from '@/components/ui/alert'
import { Button } from '@/components/ui/button'
import { Field, FieldDescription, FieldGroup, FieldLabel, FieldTitle } from '@/components/ui/field'
import { Input } from '@/components/ui/input'
import type { FailureTableValues } from '@/lib/form-values'
import { parsePositiveDecimal } from '@/lib/parsing'

type FailureTableFormProps = {
    values: FailureTableValues
    error?: unknown
    errorRow?: number
    onInitialCountChange: (value: string) => void
    onTimeStepChange: (value: string) => void
    onRowChange: (id: number, failures: string) => void
    onRowAdd: () => void
    onRowRemove: (id: number) => void
    onRowRemoved: (id: number) => void
    onLoadExample: () => void
    onOpenFile: (text: string) => void
    onCompute: () => void
}

function FailureTableForm(props: FailureTableFormProps) {
    return (
        <form
            noValidate
            className="flex flex-col gap-6"
            onSubmit={(event) => {
                event.preventDefault()
                props.onCompute()
            }}
        >
            <FieldGroup>
                <Field orientation="horizontal">
                    <FieldLabel htmlFor="initial-count">
                        <span>
                            Liczność próby <Tex>n(0)</Tex>
                        </span>
                    </FieldLabel>
                    <Input
                        id="initial-count"
                        className="w-32 text-right tabular-nums"
                        inputMode="numeric"
                        value={props.values.initialCount}
                        onChange={(event) => props.onInitialCountChange(event.target.value)}
                    />
                </Field>
                <Field orientation="horizontal">
                    <FieldLabel htmlFor="time-step">
                        <span>
                            Krok czasu <Tex>T</Tex>
                        </span>
                    </FieldLabel>
                    <Input
                        id="time-step"
                        className="w-32 text-right tabular-nums"
                        inputMode="decimal"
                        value={props.values.timeStep}
                        onChange={(event) => props.onTimeStepChange(event.target.value)}
                    />
                </Field>
                <Field>
                    <FieldTitle>Tabela uszkodzeń</FieldTitle>
                    <FieldDescription>
                        <Tex>m(t)</Tex> to liczba elementów, które uszkodziły się od poprzedniej chwili do chwili <Tex>t</Tex>.
                    </FieldDescription>
                    <FieldDescription>
                        Chwile pomiarów wynikają z kroku: <Tex>{'t_i = i \\cdot T'}</Tex>.
                    </FieldDescription>
                    <FailureRowsTable
                        rows={props.values.rows}
                        timeStep={parsePositiveDecimal(props.values.timeStep)}
                        errorRow={props.errorRow}
                        onChange={props.onRowChange}
                        onRemove={props.onRowRemove}
                        onRemoved={props.onRowRemoved}
                    />
                    <Button variant="outline" onClick={props.onRowAdd}>
                        <PlusIcon data-icon="inline-start" />
                        Dodaj wiersz
                    </Button>
                </Field>
            </FieldGroup>
            {props.error !== undefined && (
                <Alert variant="destructive">
                    <CircleAlertIcon />
                    <AlertDescription>
                        <ErrorDescription error={props.error} />
                    </AlertDescription>
                </Alert>
            )}
            <div className="flex flex-col gap-2">
                <div className="grid grid-cols-2 gap-2">
                    <Button variant="outline" onClick={props.onLoadExample}>
                        Wczytaj przykład
                    </Button>
                    <OpenFileButton onOpen={props.onOpenFile} />
                </div>
                <Button type="submit">Oblicz</Button>
            </div>
        </form>
    )
}

export { FailureTableForm }
