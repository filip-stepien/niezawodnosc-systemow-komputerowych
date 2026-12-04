/**
 * Takes the report's screenshots and saves the example export file, by driving the built
 * page (dist/index.html) in Chromium. Run with `npm run screenshots`.
 */
import { mkdir, readFile } from 'node:fs/promises'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { chromium, type Locator, type Page } from 'playwright'

const root = new URL('../', import.meta.url)
const page = pathToFileURL(fileURLToPath(new URL('dist/index.html', root))).href
const imageDir = fileURLToPath(new URL('report/img/', root))
const dataDir = fileURLToPath(new URL('report/data/', root))
const exportFile = `${dataDir}eksport.json`

const viewport = { width: 1440, height: 960 }
const scale = 2
/** Longest row or chart animation in src/index.css, with some margin. */
const settleMs = 800

function card(target: Page, title: string): Locator {
    return target.locator('[data-slot="card"]').filter({
        has: target.locator('[data-slot="card-title"]', { hasText: title }),
    })
}

async function settle(target: Page): Promise<void> {
    await target.waitForTimeout(settleMs)
}

async function shot(target: Page | Locator, name: string): Promise<void> {
    await target.screenshot({ path: `${imageDir}${name}.png`, animations: 'disabled' })
    console.log(`zapisano report/img/${name}.png`)
}

async function main(): Promise<void> {
    await mkdir(imageDir, { recursive: true })
    await mkdir(dataDir, { recursive: true })

    const browser = await chromium.launch()
    const context = await browser.newContext({ viewport, deviceScaleFactor: scale, acceptDownloads: true })
    const app = await context.newPage()
    await app.goto(page)
    await settle(app)

    await shot(app, 'start')
    await shot(card(app, 'Dane'), 'dane')

    await app.getByRole('button', { name: 'Oblicz' }).click()
    await settle(app)
    await shot(app, 'wyniki')

    const charts = card(app, 'Wykresy')
    await charts.locator('svg').first().locator('rect[fill="transparent"]').nth(4).hover()
    await settle(app)
    await shot(charts, 'wykresy')

    const download = app.waitForEvent('download')
    await app.getByRole('button', { name: 'Zapisz do pliku' }).click()
    await (await download).saveAs(exportFile)
    console.log('zapisano report/data/eksport.json')

    // Change the data, then open the saved file: the form must return to the saved values.
    await app.locator('#initial-count').fill('20')
    await app.getByRole('button', { name: 'Dodaj wiersz' }).click()
    await settle(app)
    await app.getByLabel('Plik z danymi').setInputFiles(exportFile)
    await settle(app)
    const restored = await app.locator('#initial-count').inputValue()
    const saved = JSON.parse(await readFile(exportFile, 'utf8')) as { data: { n0: number } }
    if (restored !== String(saved.data.n0)) {
        throw new Error(`po wczytaniu pliku n(0) = ${restored}, oczekiwano ${saved.data.n0}`)
    }

    // A fresh page, so the rows table is not left scrolled by the check above.
    await app.reload()
    await settle(app)
    await app.locator('#initial-count').fill('30')
    await app.getByRole('button', { name: 'Oblicz' }).click()
    await settle(app)
    if (!(await card(app, 'Dane').getByText('przekracza liczność próby').isVisible())) {
        throw new Error('brak komunikatu o sumie uszkodzeń większej od n(0)')
    }
    await shot(card(app, 'Dane'), 'blad')

    await browser.close()
}

await main()
