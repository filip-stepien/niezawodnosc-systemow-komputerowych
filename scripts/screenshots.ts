/**
 * Takes the report's screenshots, runs its test cases and saves the export files, by driving the built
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

/**
 * The report's test cases (chapter "Testowanie programu"). Each is typed into the form as a
 * user would. A case with `error` must end with that message; any other case must compute,
 * and its saved file goes to report/data/ so the report can check it against hand calculations.
 */
type TestCase = {
    id: string
    initialCount: string
    timeStep: string
    failures: string[]
    error?: string
}

const testCases: TestCase[] = [
    { id: 'test-przyklad', initialCount: '35', timeStep: '1', failures: ['0', '3', '3', '5', '8', '7', '6', '2', '1', '0'] },
    { id: 'test-krok', initialCount: '10', timeStep: '0,5', failures: ['2', '3', '', '1'] },
    { id: 'test-blad-n0', initialCount: '0', timeStep: '1', failures: ['1', '2', '1'], error: 'Liczność próby' },
    { id: 'test-blad-T', initialCount: '5', timeStep: '0', failures: ['1', '2', '1'], error: 'Krok czasu' },
    { id: 'test-blad-m', initialCount: '5', timeStep: '1', failures: ['1', '1,5', '1'], error: 'Wiersz 2:' },
    { id: 'test-blad-suma', initialCount: '3', timeStep: '1', failures: ['1', '2', '1'], error: 'przekracza liczność próby' },
]

/** Smaller than the main viewport, so the text in the test screenshots stays legible. */
const testViewport = { width: 1100, height: 900 }

function failureInputs(target: Page): Locator {
    return card(target, 'Dane').locator('tbody tr:not(.row-removing) input:not([disabled])')
}

async function enterData(target: Page, testCase: TestCase): Promise<void> {
    await target.locator('#initial-count').fill(testCase.initialCount)
    await target.locator('#time-step').fill(testCase.timeStep)
    let count = await failureInputs(target).count()
    for (; count > testCase.failures.length; count--) {
        await target.getByRole('button', { name: `Usuń wiersz ${count}` }).click()
        await settle(target)
    }
    for (; count < testCase.failures.length; count++) {
        await target.getByRole('button', { name: 'Dodaj wiersz' }).click()
        await settle(target)
    }
    for (const [index, failures] of testCase.failures.entries()) {
        await failureInputs(target).nth(index).fill(failures)
    }
}

/** Shows every row of a table instead of scrolling it, so a screenshot holds all the data. */
const unscrolledTables = '[data-slot="table-container"] { max-height: none !important; }'

async function runTestCase(target: Page, testCase: TestCase): Promise<void> {
    await target.goto(page)
    await target.addStyleTag({ content: unscrolledTables })
    await settle(target)
    await enterData(target, testCase)
    await target.getByRole('button', { name: 'Oblicz' }).click()
    await settle(target)

    const alert = card(target, 'Dane').getByRole('alert')
    if (testCase.error !== undefined) {
        const message = (await alert.count()) > 0 ? await alert.innerText() : 'brak komunikatu'
        if (!message.includes(testCase.error)) {
            throw new Error(`${testCase.id}: oczekiwano komunikatu „${testCase.error}”, jest: ${message}`)
        }
        await shot(card(target, 'Dane'), testCase.id)
        return
    }
    if ((await alert.count()) > 0) {
        throw new Error(`${testCase.id}: nieoczekiwany błąd: ${await alert.innerText()}`)
    }
    const download = target.waitForEvent('download')
    await target.getByRole('button', { name: 'Zapisz do pliku' }).click()
    await (await download).saveAs(`${dataDir}${testCase.id}.json`)
    console.log(`zapisano report/data/${testCase.id}.json`)
    await shot(card(target, 'Dane'), `${testCase.id}-dane`)
    await shot(card(target, 'Wyniki'), `${testCase.id}-wyniki`)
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

    const testContext = await browser.newContext({ viewport: testViewport, deviceScaleFactor: scale, acceptDownloads: true })
    const testPage = await testContext.newPage()
    for (const testCase of testCases) {
        await runTestCase(testPage, testCase)
    }

    await browser.close()
}

await main()
