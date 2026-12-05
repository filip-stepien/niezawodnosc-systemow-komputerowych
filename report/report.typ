#import "@preview/codly:2.0.0" as codly
#import "@preview/codly-languages:0.1.10": codly-languages
#import "@preview/fletcher:0.5.8" as fletcher: diagram, edge, node
#import "@preview/lovelace:0.3.0": pseudocode-list

// Zrzuty ekranu i plik eksportu tworzy `npm run screenshots` (scripts/screenshots.ts).
// Kod programu jest czytany spoza katalogu report/, dlatego kompilacja wymaga `--root .`.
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

/// Wartość wskaźnika tak, jak pokazuje ją program: trzy miejsca po przecinku, "–" dla braku wartości.
#let indicator(value) = {
  if value == none { return [--] }
  let parts = str(calc.round(value, digits: 3)).split(".")
  let fraction = parts.at(1, default: "")
  parts.at(0) + "," + fraction + "0" * (3 - fraction.len())
}

/// Numer rozdziału lub punktu o danej etykiecie, np. "3.2".
#let chapter(label) = context link(label, numbering("1.1", ..counter(heading).at(label)))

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

= Opis teoretyczny zagadnienia <sec-teoria>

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

// --- Algorytm ------------------------------------------------------------------

= Algorytm działania programu

Program pobiera dane z~formularza albo z~pliku, sprawdza ich poprawność, a~następnie
w~jednym przejściu po kolejnych przedziałach wyznacza wskaźniki opisane w~rozdziale #chapter(<sec-teoria>).
Przebieg programu pokazuje @fig-schemat, a~same obliczenia -- @alg-obliczenia.
W~nawiasach podano nazwy funkcji, które realizują poszczególne kroki (kod w~@app-kod).

+ *Wczytanie danych* (`parseFailureTable`, `parseDataFile`). Program odczytuje liczność
  próby $n(0)$, krok czasu $T$ i~liczby uszkodzeń $Delta m(t_1), dots, Delta m(t_k)$.
  Krok $T$ może mieć przecinek dziesiętny, a~puste pole uszkodzeń oznacza 0. Chwile
  pomiarów wyznacza się jako $t_i = i dot T$. Przy odczycie z~pliku JSON brane są tylko
  dane wejściowe -- wyniki są zawsze liczone od nowa.
+ *Kontrola poprawności* (`validateFailureTable`). Dane są przyjmowane, gdy:
  $n(0)$ jest dodatnią liczbą całkowitą, $T > 0$, tabela ma co najmniej jeden wiersz,
  każde $Delta m(t_i)$ jest nieujemną liczbą całkowitą, chwile $t_i$ rosną oraz
  $sum Delta m(t_i) <= n(0)$. Przy pierwszym naruszonym warunku program przerywa
  obliczenia, wyświetla komunikat i~wyróżnia błędny wiersz.
+ *Obliczenia* (`computeResults`) według @alg-obliczenia. Liczba elementów sprawnych
  $n$ jest aktualizowana po każdym przedziale, więc wszystkie wskaźniki wyznacza się
  w~jednej pętli o~złożoności $O(k)$.
+ *Prezentacja wyników.* Program wyświetla tabelę wskaźników z~dokładnością do trzech
  miejsc po przecinku, wartość $E^* T$ (z~uwagą, gdy jest zaniżona) oraz wykresy
  słupkowe. Wyniki można zapisać do pliku JSON (`serializeDataFile`). Każda zmiana
  danych usuwa wyniki, więc na ekranie nigdy nie ma wyników niezgodnych z~danymi.

#figure(
  diagram(
    node-stroke: 0.6pt,
    edge-stroke: 0.6pt,
    spacing: (12mm, 7mm),
    node((0, 0), [Start], shape: fletcher.shapes.pill),
    edge("-|>"),
    node((0, 1), [Wczytaj $n(0)$, $T$, $Delta m(t_1), dots, Delta m(t_k)$], shape: fletcher.shapes.parallelogram),
    edge("-|>"),
    node((0, 2), [Dane \ poprawne?], shape: fletcher.shapes.diamond),
    edge("r", "-|>", [nie]),
    node((1, 2), [Komunikat o~błędzie, \ wyróżnienie wiersza]),
    edge((0, 2), (0, 3), "-|>", [tak], label-side: left),
    node((0, 3), [$n <- n(0)$, $S <- 0$, $i <- 1$]),
    edge("-|>"),
    node((0, 4), [Wyznacz $F^*$, $R^*$, $f^*$, $lambda^*$ dla $t_i$ \ $S <- S + overline(t)_i dot Delta m(t_i)$ \ $n <- n - Delta m(t_i)$, $i <- i + 1$]),
    edge("-|>"),
    node((0, 5), [$i <= k$?], shape: fletcher.shapes.diamond),
    edge((0, 5), (-1, 5), (-1, 4), (0, 4), "-|>", [tak], label-pos: 0.1),
    edge((0, 5), (0, 6), "-|>", [nie], label-side: left),
    node((0, 6), [$E^* T <- S \/ n(0)$]),
    edge("-|>"),
    node((0, 7), [Wyświetl tabelę, $E^* T$ i~wykresy], shape: fletcher.shapes.parallelogram),
    edge("-|>"),
    node((0, 8), [Koniec], shape: fletcher.shapes.pill),
    edge((1, 2), (1, 8), (0, 8), "-|>"),
  ),
  caption: [Schemat blokowy programu],
) <fig-schemat>

#figure(
  kind: "algorithm",
  supplement: [Algorytm],
  pseudocode-list(booktabs: true, numbered-title: [Wyznaczanie wskaźników niezawodności])[
    + *wejście:* $n(0)$, $T$, $Delta m(t_1), dots, Delta m(t_k)$ (dane po kontroli poprawności)
    + $n <- n(0)$ #h(1fr) _liczba elementów sprawnych na początku przedziału_
    + $S <- 0$ #h(1fr) _suma czasów pracy uszkodzonych elementów_
    + *dla* $i = 1, dots, k$:
      + $t_i <- i dot T$, $Delta t_i <- T$
      + $n' <- n - Delta m(t_i)$ #h(1fr) _$n(t_i)$, liczba sprawnych na końcu przedziału_
      + $F^*(t_i) <- (n(0) - n') \/ n(0)$
      + $R^*(t_i) <- n' \/ n(0)$
      + $f^*(t_i) <- Delta m(t_i) \/ (n(0) dot Delta t_i)$
      + *jeśli* $n > 0$ *to* $lambda^*(t_i) <- Delta m(t_i) \/ (n dot Delta t_i)$ *w przeciwnym razie* $lambda^*(t_i)$ nieokreślona
      + $S <- S + (t_i - Delta t_i \/ 2) dot Delta m(t_i)$
      + $n <- n'$
    + $E^* T <- S \/ n(0)$
    + $E^* T$ jest zaniżona, jeśli $n > 0$ (część elementów przetrwała badanie)
    + *wyjście:* $t_i$, $F^*(t_i)$, $R^*(t_i)$, $f^*(t_i)$, $lambda^*(t_i)$ dla $i = 1, dots, k$ oraz $E^* T$
  ],
) <alg-obliczenia>

// --- Instrukcja ----------------------------------------------------------------

= Instrukcja obsługi programu <sec-instrukcja>

== Uruchomienie

Cały program to jeden plik HTML. Uruchamia się go, otwierając ten plik
w~przeglądarce internetowej (np. dwukrotnym kliknięciem). Program nie wymaga instalacji
ani dostępu do internetu. Okno programu po uruchomieniu pokazuje @fig-start.

#screenshot("img/start.png", [Program po uruchomieniu, z~wczytanym przykładem])
<fig-start>

== Wprowadzanie danych <sec-dane>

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

= Wyniki dla przykładu <sec-wyniki>

Poniżej zestawiono zawartość pliku zapisanego przez program dla przykładu
z~@fig-wyniki ($n(0) = #export.data.n0$, $T = #export.data.T$). Tabela jest
generowana wprost z~tego pliku, a~jego pełną treść przytoczono w~@app-eksport.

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

// --- Testowanie ----------------------------------------------------------------

#let decimal(value) = str(calc.round(value, digits: 6)).replace(".", ",")

/// Ułamek a / (n · T) zapisany tak, jak liczy się go ręcznie; przy T = 1 bez mnożenia.
#let hand-fraction(numerator, count, step) = if step == 1 {
  $display(#numerator / #count)$
} else {
  $display(#numerator / (#count dot #decimal(step)))$
}

/// Wskaźniki z pliku zapisanego przez program, porównane z ułamkami liczonymi ręcznie.
#let hand-check(file, caption) = {
  let n0 = file.data.n0
  let step = file.data.T
  let tolerance = 1e-12
  let close(hand, program) = if hand == none { program == none } else {
    program != none and calc.abs(hand - program) < tolerance
  }
  let rows = ()
  let survivors = n0
  for (i, failures) in file.data.m.enumerate() {
    let after = survivors - failures
    let row = file.results.at(i)
    let hand = (
      F: (n0 - after) / n0,
      R: after / n0,
      f: failures / (n0 * step),
      lambda: if survivors > 0 { failures / (survivors * step) } else { none },
    )
    let matches = ("F", "R", "f", "lambda").all(key => close(hand.at(key), row.at(key)))
    rows.push((
      decimal(row.t),
      str(failures),
      str(survivors),
      $display(#(n0 - after) / #n0)$,
      $display(#after / #n0)$,
      hand-fraction(failures, n0, step),
      if survivors > 0 { hand-fraction(failures, survivors, step) } else { [--] },
      if matches [tak] else [*NIE*],
    ))
    survivors = after
  }
  figure(
    {
    // Ułamki są wyższe od wiersza tekstu: wiersz tabeli ma objąć je w całości.
    set text(top-edge: "bounds", bottom-edge: "bounds")
    table(
      columns: 8,
      align: (x, _) => (if x < 3 { right } else { center }) + horizon,
      stroke: none,
      inset: (x: 6pt, y: 5pt),
      table.hline(),
      table.header(
        $t$, $Delta m(t)$, $n(t_(i-1))$, $F^*(t)$, $R^*(t)$, $f^*(t)$, $lambda^*(t)$, [zgodne],
      ),
      table.hline(stroke: 0.5pt),
      ..rows.flatten(),
      table.hline(),
    )
    },
    kind: table,
    caption: caption,
  )
}

/// E*T policzona ręcznie ze środków przedziałów.
#let hand-mean-time(file) = {
  let terms = file
    .results
    .zip(file.data.m)
    .filter(((row, failures)) => failures > 0)
    .map(((row, failures)) => $#decimal(row.t - file.data.T / 2) dot #failures$)
  $ E^* T = 1 / #file.data.n0 (#terms.join($+$)) = #decimal(file.ET * file.data.n0) / #file.data.n0 $
}

/// Zrzuty kart Dane i Wyniki obok siebie: dane wpisane do programu i to, co z nich wyliczył.
#let test-screens(id, caption, data-width: 38%) = figure(
  grid(
    columns: (data-width, 1fr),
    column-gutter: 4mm,
    align: top,
    box(stroke: 0.5pt + gray, image("img/" + id + "-dane.png", width: 100%)),
    box(stroke: 0.5pt + gray, image("img/" + id + "-wyniki.png", width: 100%)),
  ),
  caption: caption,
)

#let test-example = json("data/test-przyklad.json")
#let test-step = json("data/test-krok.json")

= Testowanie programu

Program przetestowano na sześciu przypadkach zestawionych w~@tab-przypadki. Dane
każdego przypadku wpisano do zbudowanego programu (pliku HTML) w~przeglądarce tak,
jak robi to użytkownik, kliknięto *Oblicz* i~wykonano zrzut ekranu. Wszystkie zrzuty
w~tym rozdziale pochodzą z~tych uruchomień -- jedyna zmiana względem zwykłego widoku
polega na rozwinięciu tabeli uszkodzeń w~całości, aby na zrzucie były widoczne wszystkie
wpisane dane. Dla danych poprawnych wyniki zapisano przyciskiem *Zapisz do pliku*
i~porównano z~obliczeniami wykonanymi ręcznie.

#figure(
  table(
    columns: (auto, auto, 1fr, 1fr),
    align: (center, left, left, left),
    stroke: none,
    inset: (x: 5pt, y: 4pt),
    table.hline(),
    table.header([Nr], [Dane], [Co sprawdza], [Oczekiwany wynik]),
    table.hline(stroke: 0.5pt),
    [1], [$n(0) = 35$, $T = 1$, \ przykład z~@prazewska],
    [wszystkie wskaźniki dla danych z~literatury, nieokreślona $lambda^*$],
    [wyniki zgodne z~obliczeniami ręcznymi],
    [2], [$n(0) = 10$, $T = #[0,5]$, \ $Delta m$: 2, 3, puste pole, 1],
    [krok ułamkowy z~przecinkiem, puste pole, część elementów sprawna do końca],
    [wyniki zgodne z~obliczeniami ręcznymi, uwaga o~zaniżonej $E^* T$],
    [3], [$n(0) = 0$], [liczność próby równa 0], [komunikat o~błędnej liczności próby],
    [4], [$T = 0$], [krok czasu równy 0], [komunikat o~błędnym kroku czasu],
    [5], [$Delta m(t_2) = #[1,5]$], [ułamkowa liczba uszkodzeń], [komunikat z~numerem wiersza, wyróżniony wiersz 2],
    [6], [$n(0) = 3$, \ $Delta m$: 1, 2, 1], [suma uszkodzeń większa od $n(0)$], [komunikat o~przekroczeniu liczności próby],
    table.hline(),
  ),
  caption: [Przypadki testowe],
) <tab-przypadki>

== Test 1: przykład z~literatury

Do programu wpisano dane przykładu z~@prazewska (@fig-test-przyklad). Wskaźniki
policzono ręcznie ze wzorów z~rozdziału #chapter(<sec-teoria>) w~postaci dokładnych ułamków
(@tab-test-przyklad). Ostatnia kolumna mówi, czy wszystkie cztery wartości z~wiersza są
równe (z~dokładnością do $10^(-12)$) wartościom z~pliku zapisanego przez program.

#test-screens("test-przyklad", [Test 1 -- dane wpisane do programu i~wyznaczone wyniki])
<fig-test-przyklad>

#hand-check(test-example, [Test 1 -- wskaźniki policzone ręcznie i~ich zgodność z~programem])
<tab-test-przyklad>

Wartość oczekiwaną policzono ręcznie, przypisując uszkodzenia środkom przedziałów:
#hand-mean-time(test-example)
czyli $E^* T approx #indicator(test-example.ET)$. Program pokazał tę samą wartość (@fig-test-przyklad). W~chwili $t = 10$ nie ma już
elementów sprawnych, więc intensywność $lambda^*$ jest nieokreślona -- program pokazuje
w~tym miejscu znak „--”, tak jak oczekiwano.

== Test 2: krok ułamkowy, puste pole i~elementy sprawne do końca

Krok czasu wpisano z~przecinkiem dziesiętnym ($T = #[0,5]$), a~pole uszkodzeń
w~trzecim wierszu pozostawiono puste, co ma oznaczać brak uszkodzeń. Uszkodzeniu uległo
tylko 6 z~10 elementów (@fig-test-krok).

#test-screens("test-krok", [Test 2 -- dane wpisane do programu i~wyznaczone wyniki])
<fig-test-krok>

#hand-check(test-step, [Test 2 -- wskaźniki policzone ręcznie i~ich zgodność z~programem])

Wartość oczekiwana policzona ręcznie:
#hand-mean-time(test-step)
czyli $E^* T approx #indicator(test-step.ET)$.
Program przyjął przecinek dziesiętny i~puste pole (jako 0), wyznaczył chwile pomiarów
0,5; 1; 1,5; 2 i~tę samą wartość $E^* T$, a~ponieważ 4 elementy przetrwały badanie,
wyświetlił uwagę, że wartość jest zaniżona.

== Testy 3--6: błędne dane

W~testach 3--6 wpisano dane, których nie da się przeliczyć. W~każdym z~nich program
nie wyznaczył wyników, tylko wyświetlił komunikat opisujący błąd (@fig-test-bledy);
w~teście 5 dodatkowo wskazał numer wiersza i~wyróżnił błędne pole na czerwono.

#figure(
  grid(
    columns: 2,
    column-gutter: 5mm,
    row-gutter: 3mm,
    align: top,
    ..(
      ("test-blad-n0", [Test 3: $n(0) = 0$]),
      ("test-blad-T", [Test 4: $T = 0$]),
      ("test-blad-m", [Test 5: $Delta m(t_2) = #[1,5]$]),
      ("test-blad-suma", [Test 6: $sum Delta m > n(0)$]),
    ).map(((id, label)) => stack(
      spacing: 2mm,
      box(stroke: 0.5pt + gray, image("img/" + id + ".png", width: 100%)),
      align(center, text(size: 0.9em, label)),
    )),
  ),
  caption: [Testy 3--6 -- komunikaty programu dla błędnych danych],
) <fig-test-bledy>

== Podsumowanie testów

Wszystkie sześć przypadków testowych dało oczekiwany wynik: dla poprawnych danych
wskaźniki $F^*$, $R^*$, $f^*$, $lambda^*$ i~$E^* T$ są zgodne z~obliczeniami ręcznymi,
a~błędne dane są odrzucane z~czytelnym komunikatem.

#bibliography("bibliography.yml", title: "Literatura")

// --- Załączniki ----------------------------------------------------------------

#pagebreak()
#set heading(numbering: "A.1.", supplement: [Załącznik])
#counter(heading).update(0)

/// Kod bez komentarzy. W kodzie programu komentarze zajmują zawsze całe linie
/// (`// …` albo `/* … */`, także wielowierszowe), więc wystarczy pominąć te linie.
#let without-comments(code) = {
  let lines = ()
  let inside = false
  for line in code.split("\n") {
    let trimmed = line.trim()
    if inside {
      inside = not trimmed.ends-with("*/")
    } else if trimmed.starts-with("//") {
      // pominięty komentarz jednowierszowy
    } else if trimmed.starts-with("/*") {
      inside = not trimmed.ends-with("*/")
    } else {
      lines.push(line)
    }
  }
  lines.join("\n")
}

#let code-file(path, description) = {
  heading(level: 2, numbering: none, outlined: false, raw(path))
  par(justify: false, description)
  let code = without-comments(read("../" + path))
  text(size: 7.5pt, raw(code, lang: path.split(".").last(), block: true))
}

= Kod programu <app-kod>

Program napisano w~języku TypeScript z~biblioteką React; narzędzie Vite składa go
w~jeden plik HTML. Poniżej zamieszczono cały kod napisany na potrzeby zadania. Pominięto
gotowe komponenty interfejsu z~katalogu `src/components/ui/` (wygenerowane narzędziem
shadcn) oraz arkusz stylów `src/index.css`; są one dostępne w~repozytorium projektu.

== Obliczenia i~dane

#code-file("src/lib/reliability.ts", [Wyznaczanie wskaźników $F^*$, $R^*$, $f^*$, $lambda^*$ i~$E^* T$ (@alg-obliczenia).])
#code-file("src/lib/validation.ts", [Kontrola poprawności danych.])
#code-file("src/lib/errors.ts", [Błędy danych z~numerem błędnego wiersza.])
#code-file("src/lib/parsing.ts", [Odczyt danych z~formularza.])
#code-file("src/lib/row-time.ts", [Chwile pomiarów $t_i = i dot T$.])
#code-file("src/lib/data-file.ts", [Zapis i~odczyt pliku JSON.])
#code-file("src/lib/form-values.ts", [Stan formularza: wiersze tabeli, przykład, wczytane dane.])
#code-file("src/lib/format.ts", [Formatowanie liczb do wyświetlenia.])
#code-file("src/lib/download.ts", [Pobieranie zapisanego pliku w~przeglądarce.])
#code-file("src/lib/utils.ts", [Łączenie klas CSS.])
#code-file("src/constants/example.ts", [Dane przykładu z~literatury @prazewska.])

== Interfejs użytkownika

#code-file("index.html", [Strona, do której Vite wstawia cały program.])
#code-file("src/main.tsx", [Punkt startowy programu.])
#code-file("src/app.tsx", [Układ okna: karty Dane, Wyniki i~Wykresy.])
#code-file("src/hooks/use-failure-table.ts", [Stan programu: dane, obliczenie wyników, wczytywanie i~zapis pliku.])
#code-file("src/hooks/use-element-width.ts", [Szerokość elementu strony (do wykresów).])
#code-file("src/hooks/use-scroll-to-end-on-add.ts", [Przewijanie tabeli do nowo dodanego wiersza.])
#code-file("src/components/failure-table-form.tsx", [Karta Dane: formularz z~przyciskami.])
#code-file("src/components/failure-rows-table.tsx", [Tabela uszkodzeń z~animacją wierszy.])
#code-file("src/components/error-description.tsx", [Komunikaty o~błędach w~danych.])
#code-file("src/components/open-file-button.tsx", [Przycisk wczytywania pliku.])
#code-file("src/components/results-table.tsx", [Tabela wyników.])
#code-file("src/components/mean-time.tsx", [Wartość $E^* T$ z~uwagą o~zaniżeniu.])
#code-file("src/components/indicator-charts.tsx", [Wykresy słupkowe wskaźników.])
#code-file("src/components/scrollable-table.tsx", [Przewijana tabela.])
#code-file("src/components/tex.tsx", [Wzory matematyczne (KaTeX).])

= Plik eksportu <app-eksport>

#text(size: 8pt, raw(read(export-path), lang: "json", block: true))
