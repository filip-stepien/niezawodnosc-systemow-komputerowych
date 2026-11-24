import { FolderOpenIcon } from 'lucide-react'
import { useRef } from 'react'
import { Button } from '@/components/ui/button'
import { fileExtension, fileType } from '@/lib/data-file'

type OpenFileButtonProps = {
    onOpen: (text: string) => void
}

function OpenFileButton({ onOpen }: OpenFileButtonProps) {
    const input = useRef<HTMLInputElement>(null)

    return (
        <>
            <Button variant="outline" onClick={() => input.current?.click()}>
                <FolderOpenIcon data-icon="inline-start" />
                Wczytaj z pliku
            </Button>
            <input
                ref={input}
                type="file"
                accept={`${fileExtension},${fileType}`}
                className="hidden"
                aria-label="Plik z danymi"
                onChange={async (event) => {
                    const file = event.target.files?.[0]
                    // Clearing the input lets the same file be opened again after editing it.
                    event.target.value = ''
                    if (file !== undefined) {
                        onOpen(await file.text())
                    }
                }}
            />
        </>
    )
}

export { OpenFileButton }
