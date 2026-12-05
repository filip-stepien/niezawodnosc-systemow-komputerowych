# Empiryczne wskaźniki niezawodności

Program wyznaczający empiryczne wskaźniki niezawodności F\*(t), R\*(t), f\*(t), λ\*(t)
oraz E\*T na podstawie próby losowej lub ręcznie wprowadzonych danych.

Zadanie laboratoryjne z przedmiotu *Niezawodność systemów komputerowych*
(Politechnika Świętokrzyska, Wydział Elektrotechniki, Automatyki i Informatyki, grupa 2ID21A).
Autorzy: Filip Stępień, Bartłomiej Karkoszka, Rafał Grot.

## Uruchomienie

Program działa w przeglądarce pod adresem
**https://filip-stepien.github.io/niezawodnosc-systemow-komputerowych/**.

Strona aktualizuje się automatycznie po każdej zmianie na gałęzi `main`.

Dane razem z wynikami można zapisać do pliku tekstowego (JSON) przyciskiem
*Zapisz do pliku* i wczytać z powrotem przyciskiem *Wczytaj z pliku*.

Program to jeden plik HTML, więc działa też bez dostępu do internetu: wystarczy zapisać
stronę w przeglądarce (Ctrl+S) i otworzyć zapisany plik.

## Budowanie

Potrzebny jest Node.js 24 (albo `nix develop`).

```
npm install
npm run dev     # podgląd na żywo podczas pracy
npm run build   # gotowy plik: dist/index.html
```

## Sprawozdanie

**[Sprawozdanie z zadania laboratoryjnego](report/report.pdf)** - opis teoretyczny,
algorytm działania programu, instrukcja obsługi ze zrzutami ekranu, wyniki dla przykładu,
wyniki testowania, a w załącznikach kod programu i plik eksportu.

Sprawozdanie jest napisane w [Typst](https://typst.app) (`report/report.typ`). Zrzuty ekranu
i plik eksportu (`report/img/`, `report/data/eksport.json`) tworzy automatycznie skrypt
Playwright `scripts/screenshots.ts`, który obsługuje zbudowaną stronę w przeglądarce
Chromium i przy okazji sprawdza, że zapisany plik wczytuje się poprawnie. Ten sam skrypt
wpisuje do programu dane przypadków testowych z rozdziału „Testowanie programu” i robi
im zrzuty ekranu (`report/img/test-*.png`, `report/data/test-*.json`).

```
npx playwright install chromium   # jednorazowo
npm run report                    # zrzuty ekranu + report/report.pdf
```

Do kompilacji potrzebny jest program `typst` (jest w `nix develop`). Sprawozdanie zawiera
kod z `src/`, dlatego kompiluje się je z katalogu głównego: `typst compile --root . report/report.typ`.
