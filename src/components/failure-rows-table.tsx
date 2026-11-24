import { XIcon } from 'lucide-react'
import { useEffect, useRef, useState, type ReactNode } from 'react'
import { ScrollableTable } from '@/components/scrollable-table'
import { Tex } from '@/components/tex'
import { Button } from '@/components/ui/button'
import { Input } from '@/components/ui/input'
import { TableBody, TableCell, TableHead, TableHeader, TableRow } from '@/components/ui/table'
import { useScrollToEndOnAdd } from '@/hooks/use-scroll-to-end-on-add'
import { formatTime } from '@/lib/format'
import type { RowValues } from '@/lib/form-values'
import { rowTime } from '@/lib/row-time'
import { cn } from '@/lib/utils'

type FailureRowProps = {
    row: RowValues
    number: number
    time?: number
    invalid: boolean
    animateEnter: boolean
    onChange: (id: number, failures: string) => void
    onRemove: (id: number) => void
    onRemoved: (id: number) => void
}

type FailureRowsTableProps = {
    rows: RowValues[]
    timeStep?: number
    errorRow?: number
    onChange: (id: number, failures: string) => void
    onRemove: (id: number) => void
    onRemoved: (id: number) => void
}

function CellContent({ children }: { children: ReactNode }) {
    return <div className="row-cell">{children}</div>
}

function FailureRow({ row, number, time, invalid, animateEnter, onChange, onRemove, onRemoved }: FailureRowProps) {
    const [entering, setEntering] = useState(animateEnter)
    return (
        <TableRow
            className={cn(
                entering && !row.removing && 'row-entering',
                row.removing && 'row-removing pointer-events-none animate-row-remove',
            )}
            onAnimationEnd={(event) => {
                if (event.target !== event.currentTarget) {
                    return
                }
                if (row.removing) {
                    onRemoved(row.id)
                } else {
                    setEntering(false)
                }
            }}
        >
            <TableCell className="text-muted-foreground tabular-nums">
                <CellContent>{number}</CellContent>
            </TableCell>
            <TableCell>
                <CellContent>
                    <Input
                        className="text-right tabular-nums"
                        disabled
                        value={time === undefined ? '' : formatTime(time)}
                    />
                </CellContent>
            </TableCell>
            <TableCell>
                <CellContent>
                    <Input
                        className={cn('text-right tabular-nums', invalid && 'border-destructive')}
                        inputMode="numeric"
                        value={row.failures}
                        onChange={(event) => onChange(row.id, event.target.value)}
                    />
                </CellContent>
            </TableCell>
            <TableCell className="text-right">
                <CellContent>
                    <Button
                        variant="ghost"
                        size="icon-sm"
                        aria-label={`Usuń wiersz ${number}`}
                        onClick={() => onRemove(row.id)}
                    >
                        <XIcon />
                    </Button>
                </CellContent>
            </TableCell>
        </TableRow>
    )
}

/** Rows present on the first render appear instantly; rows added later slide in. */
function useMounted() {
    const mounted = useRef(false)
    useEffect(() => {
        mounted.current = true
    }, [])
    return mounted
}

function FailureRowsTable({ rows, timeStep, errorRow, onChange, onRemove, onRemoved }: FailureRowsTableProps) {
    const tableRef = useScrollToEndOnAdd(rows.length)
    const mounted = useMounted()
    let active = 0
    return (
        <ScrollableTable ref={tableRef}>
            <TableHeader>
                <TableRow>
                    <TableHead className="w-10">Lp.</TableHead>
                    <TableHead>
                        Czas <Tex>t</Tex>
                    </TableHead>
                    <TableHead>
                        Uszkodzenia <Tex>m(t)</Tex>
                    </TableHead>
                    <TableHead className="w-10" />
                </TableRow>
            </TableHeader>
            <TableBody>
                {rows.map((row) => {
                    const index = row.removing ? active : active++
                    return (
                        <FailureRow
                            key={row.id}
                            row={row}
                            number={index + 1}
                            time={timeStep === undefined ? undefined : rowTime(timeStep, index)}
                            invalid={!row.removing && index === errorRow}
                            animateEnter={mounted.current}
                            onChange={onChange}
                            onRemove={onRemove}
                            onRemoved={onRemoved}
                        />
                    )
                })}
            </TableBody>
        </ScrollableTable>
    )
}

export { FailureRowsTable }
