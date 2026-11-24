#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.10": codly-languages

// Zrzuty ekranu i plik eksportu tworzy `npm run screenshots` (scripts/screenshots.ts).
#let export-path = "data/eksport.json"
#let export = json(export-path)

#set document(
  title: [Empiryczne wskaźniki niezawodności -- sprawozdanie],
  author: ("Filip Stępień", "Bartłomiej Karkoszka", "Rafał Grot"),
)
#set page(paper: "a4", margin: 2.5cm, numbering: "1")
#set text(lang: "pl", size: 11pt)
#set par(justify: true)
#set heading(numbering: "1.1.")
#set math.equation(numbering: "(1)")
#set figure(gap: 1em)
#show figure.caption: set text(size: 0.9em)
#show: codly.lang-set_(languages: codly-languages)
#show raw.where(block: true): codly.new

// Plik eksportu jest też dołączony do PDF jako załącznik.
#pdf.attach(
  export-path,
  mime-type: "application/json",
  description: "Plik zapisany przez program dla przykładu z instrukcji",
)

/// Wartość wskaźnika tak, jak pokazuje ją program: trzy miejsca po przecinku, "–" dla braku wartości.
#let indicator(value) = {
  if value == none { return [--] }
  let parts = str(calc.round(value, digits: 3)).split(".")
  let fraction = parts.at(1, default: "")
  parts.at(0) + "," + fraction + "0" * (3 - fraction.len())
}

#let screenshot(path, caption, width: 100%) = figure(
  box(stroke: 0.5pt + gray, image(path, width: width)),
  caption: caption,
)

// --- Strona tytułowa ---------------------------------------------------------

#page(numbering: none, align(center)[
  #text(size: 16pt)[Politechnika Świętokrzyska] \
  #v(2mm)
  #text(size: 13pt)[Wydział Elektrotechniki, Automatyki i~Informatyki]
  #v(3.5cm)
  #text(size: 13pt)[Niezawodność systemów komputerowych]
  #v(8mm)
  #text(size: 20pt, weight: "bold")[Sprawozdanie z~zadania laboratoryjnego]
  #v(1.2cm)
  #block(width: 86%, text(size: 13pt)[
    *Temat:* Wyznaczenie empirycznych wskaźników niezawodności
    $F^*(t)$, $R^*(t)$, $f^*(t)$, $lambda^*(t)$, $E^* T$ na podstawie próby losowej
    oraz ręcznie wprowadzonych danych
  ])
  #v(1fr)
  #grid(
    columns: 2,
    column-gutter: 1em,
    row-gutter: 1.2em,
    align: (right, left),
    [*Autorzy:*], [inż. Filip Stępień \ inż. Bartłomiej Karkoszka \ inż. Rafał Grot],
    [*Grupa:*], [2ID21A],
    [*Rok akademicki:*], [2026/2027],
  )
  #v(2cm)
])

#outline()
#pagebreak()

// --- Teoria ------------------------------------------------------------------

= Opis teoretyczny zagadnienia

Niezawodność elementu opisuje się rozkładem jego czasu poprawnej pracy $T$. Gdy rozkład
nie jest znany, wskaźniki niezawodności wyznacza się empirycznie z~badania próby
losowej @prazewska. Badaniu poddaje się $n(0)$ jednakowych elementów i~w~kolejnych
chwilach $t_1 < t_2 < dots < t_k$ odnotowuje, ile z~nich uległo uszkodzeniu.
W~programie chwile pomiarów są równo odległe o~krok $T$, czyli $t_i = i dot T$,
a~długość przedziału wynosi $Delta t_i = t_i - t_(i-1) = T$ (przy czym $t_0 = 0$).

Oznaczenia:
- $n(0)$ -- liczność próby, czyli liczba elementów sprawnych na początku badania,
- $Delta m(t_i)$ -- liczba elementów uszkodzonych w~przedziale $(t_(i-1), t_i]$,
- $n(t_i) = n(0) - sum_(j=1)^i Delta m(t_j)$ -- liczba elementów sprawnych w~chwili $t_i$.

Brak pomiaru w~danym przedziale oznacza, że nie zaobserwowano w~nim uszkodzeń,
czyli $Delta m(t_i) = 0$.

== Empiryczna funkcja zawodności

Funkcja zawodności $F(t) = P(T <= t)$ to prawdopodobieństwo uszkodzenia elementu do
chwili $t$. Jej estymatorem jest względna liczba elementów uszkodzonych:
$ F^*(t_i) = (n(0) - n(t_i)) / n(0). $

== Empiryczna funkcja niezawodności

Funkcja niezawodności $R(t) = P(T > t) = 1 - F(t)$ to prawdopodobieństwo, że element
pracuje poprawnie co najmniej do chwili $t$. Jej estymatorem jest względna liczba
elementów sprawnych:
$ R^*(t_i) = n(t_i) / n(0) = 1 - F^*(t_i). $

== Empiryczna gęstość uszkodzeń

Gęstość $f(t) = F'(t)$ opisuje, jak szybko przybywa uszkodzeń w~odniesieniu do
całej próby:
$ f^*(t_i) = (Delta m(t_i)) / (n(0) dot Delta t_i). $

== Empiryczna intensywność uszkodzeń

Intensywność uszkodzeń $lambda(t) = f(t) / R(t)$ to gęstość uszkodzeń odniesiona do
elementów, które dotrwały do początku przedziału:
$ lambda^*(t_i) = (Delta m(t_i)) / (n(t_(i-1)) dot Delta t_i). $
Gdy w~chwili $t_(i-1)$ nie ma już elementów sprawnych ($n(t_(i-1)) = 0$),
intensywność nie jest określona; program pokazuje wtedy znak „--”, a~w~pliku zapisuje
wartość `null`.

== Empiryczna wartość oczekiwana czasu poprawnej pracy

Wartość oczekiwaną $E T$ szacuje się średnią czasów poprawnej pracy elementów
próby. Przy danych zgrupowanych w~przedziały każde uszkodzenie przypisuje się środkowi
przedziału $overline(t)_i = (t_(i-1) + t_i) / 2$:
$ E^* T = 1 / n(0) sum_(i=1)^k overline(t)_i dot Delta m(t_i). $
Jeśli w~chwili $t_k$ część elementów jest nadal sprawna ($n(t_k) > 0$), ich czas pracy
nie jest znany i~tak wyznaczona wartość jest zaniżona. Program wyświetla wtedy
odpowiednią uwagę.

// --- Instrukcja ----------------------------------------------------------------

= Instrukcja obsługi programu

== Uruchomienie

Cały program to jeden plik `index.html`. Uruchamia się go, otwierając ten plik
w~przeglądarce internetowej (np. dwukrotnym kliknięciem). Program nie wymaga instalacji
ani dostępu do internetu. Okno programu po uruchomieniu pokazuje @fig-start.

#screenshot("img/start.png", [Program po uruchomieniu, z~wczytanym przykładem])
<fig-start>

== Wprowadzanie danych

Dane wprowadza się w~karcie *Dane* (@fig-dane):
+ W~polu *Liczność próby $n(0)$* wpisz liczbę badanych elementów.
+ W~polu *Krok czasu $T$* wpisz odstęp między pomiarami (dopuszczalny jest przecinek
  dziesiętny). Kolumna *Czas $t$* wypełnia się sama: $t_i = i dot T$.
+ W~kolumnie *Uszkodzenia $m(t)$* wpisz, ile elementów uszkodziło się od poprzedniego
  pomiaru. Puste pole oznacza 0.
+ Przycisk *Dodaj wiersz* dopisuje kolejny pomiar, a~przycisk *×* usuwa wiersz.
+ *Wczytaj przykład* wypełnia formularz danymi z~przykładu z~literatury @prazewska.

#screenshot("img/dane.png", [Karta z~danymi wejściowymi], width: 55%) <fig-dane>

== Obliczenia i~wyniki

Po kliknięciu *Oblicz* program wyznacza wskaźniki dla każdego wiersza i~pokazuje je
w~karcie *Wyniki* (@fig-wyniki). Pod tabelą podaje średni czas poprawnej pracy
$E^* T$, a~niżej rysuje wykresy słupkowe (@fig-wykresy).
Po najechaniu myszą na słupek pojawia się dokładna wartość. Każda zmiana danych
czyści wyniki -- trzeba je obliczyć ponownie.

#screenshot("img/wyniki.png", [Program po obliczeniu wskaźników]) <fig-wyniki>

#screenshot("img/wykresy.png", [Wykresy wskaźników z~podpowiedzią dla $t = 5$])
<fig-wykresy>

== Błędy w~danych

Jeśli danych nie da się przeliczyć, nad przyciskami pojawia się komunikat, a~błędny
wiersz zostaje wyróżniony. @fig-blad pokazuje sytuację, w~której suma uszkodzeń
przekracza liczność próby.

#screenshot("img/blad.png", [Komunikat o~błędzie w~danych], width: 55%) <fig-blad>

== Zapis i~odczyt pliku

Przycisk *Zapisz do pliku* w~karcie *Wyniki* zapisuje dane wejściowe razem z~wynikami
do pliku tekstowego w~formacie JSON. Przycisk *Wczytaj z~pliku* w~karcie *Dane*
odczytuje taki plik: wypełnia formularz i~od razu oblicza wyniki. Wyniki są zawsze
liczone na nowo z~danych, więc ręcznie poprawiony plik nie pokaże wyników niezgodnych
z~danymi. Plik bez poprawnych danych wejściowych jest odrzucany z~komunikatem.

Struktura pliku:
- `data.n0` -- liczność próby $n(0)$, `data.T` -- krok czasu $T$,
- `data.m` -- liczby uszkodzeń $Delta m(t_i)$ w~kolejnych przedziałach,
- `results` -- wyniki dla kolejnych chwil: `t`, `F`, `R`, `f`, `lambda`
  (pełna dokładność, `null` dla nieokreślonej intensywności),
- `ET` -- średni czas poprawnej pracy $E^* T$, `ETcomplete` -- `false`, gdy nie wszystkie
  elementy uległy uszkodzeniu i~wartość $E^* T$ jest zaniżona.

// --- Eksport -------------------------------------------------------------------

= Wyniki dla przykładu

Poniżej zestawiono zawartość pliku zapisanego przez program dla przykładu
z~@fig-wyniki ($n(0) = #export.data.n0$, $T = #export.data.T$). Tabela jest
generowana wprost z~tego pliku, a~sam plik jest dołączony do dokumentu PDF jako
załącznik (`eksport.json`) i~przytoczony w~całości w~@app-eksport.

#figure(
  table(
    columns: 6,
    align: right,
    stroke: none,
    table.hline(),
    table.header($t$, $Delta m(t)$, $F^*(t)$, $R^*(t)$, $f^*(t)$, $lambda^*(t)$),
    table.hline(stroke: 0.5pt),
    ..export
      .results
      .zip(export.data.m)
      .map(((row, failures)) => (
        str(row.t),
        str(failures),
        indicator(row.F),
        indicator(row.R),
        indicator(row.f),
        indicator(row.lambda),
      ))
      .flatten(),
    table.hline(),
  ),
  caption: [Wskaźniki niezawodności odczytane z~pliku eksportu],
)

Program wyznaczył dla tych danych empiryczną wartość oczekiwaną czasu poprawnej pracy
$E^* T approx #indicator(export.ET)$#if not export.ETcomplete [ (wartość zaniżona, bo nie
wszystkie elementy uległy uszkodzeniu)].

#bibliography("bibliography.yml", title: "Literatura")

// --- Załącznik -----------------------------------------------------------------

#pagebreak()
#set heading(numbering: "A.1.", supplement: [Załącznik])
#counter(heading).update(0)

= Plik eksportu <app-eksport>

#text(size: 8pt, raw(read(export-path), lang: "json", block: true))
