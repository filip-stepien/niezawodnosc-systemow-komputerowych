import { Tex } from '@/components/tex'
import { formatIndicator } from '@/lib/format'
import type { MeanTime as MeanTimeValue } from '@/lib/reliability'

function MeanTime({ meanTime }: { meanTime: MeanTimeValue }) {
    return (
        <div className="flex flex-col gap-1 px-2">
            <div className="flex items-baseline justify-between gap-4">
                <span>
                    Średni czas poprawnej pracy <Tex>{'E^*T'}</Tex>
                </span>
                <span className="font-medium tabular-nums">{formatIndicator(meanTime.value)}</span>
            </div>
            {!meanTime.complete && (
                <p className="text-sm text-muted-foreground">
                    Nie wszystkie elementy uległy uszkodzeniu, więc wartość jest zaniżona.
                </p>
            )}
        </div>
    )
}

export { MeanTime }
