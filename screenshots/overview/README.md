# Stacja Północ · panorama i wybór kolejnego biznesu

[Film z gry](panorama.mp4) · [Dziennik klatek](film/frames.csv) · [Test dotyku i zapisu](dotyk/run.txt) · [Wyniki zestawów](testy.txt) · [Pomiary](profil/wyniki.csv)

| Etap 14 · 2ff3869 | Etap 15 · feature/northpoint-overview |
|---|---|
| ![Przed, panorama](przed/wide.png) | ![Po, panorama](po/wide.png) |
| ![Przed, widok pośredni](przed/middle.png) | ![Po, widok pośredni](po/middle.png) |
| ![Przed, zbliżenie](przed/close.png) | ![Po, zbliżenie](po/close.png) |

Zrzuty pochodzą z gry. Dla każdej pary porównano wielkość okna, szerokość i transformację kamery, pogodę, profil, skalę i ziarno. [Parametry przed](przed/views.json) i [po](po/views.json) zawierają też prostokąty przycisków we współrzędnych interfejsu. Okno 540 × 960 odpowiada układowi 1080 × 1920. Podczas gry czas animacji wody i roślin może się różnić.

| Widok | Przed | Po |
|---|---|---|
| Panorama 1080 × 1920, profil 2 | [14](przed/hd/wide.png) | [15](po/hd/wide.png) |
| Noc | [14](przed/dark.png) | [15](po/dark.png) |
| Deszcz | [14](przed/rain.png) | [15](po/rain.png) |
| 9:20, EN | [14](przed/tall.png) | [15](po/tall.png) |
| Ograniczony ruch | [14](przed/reduced.png) | [15](po/reduced.png) |
| Gotowość do budowy sklepu | [14](przed/closed.png) | [15](po/closed.png) |
| Pracownik | [14](przed/worker.png) | [15](po/worker.png) |

Ilustracja docelowa została w przekazanym osobno porównaniu. Ma gładsze krawędzie, miększe cienie i bardziej szczegółowe liście. W grze zachowano rzeczywiste położenie lokali, trasę przejazdu, obsługę stacji, kompas z sześcioma lampami, ceny, komunikaty i kartę wybranego obiektu.

## Wybór miejsca

[Widok po geście](film/panorama.png) · [Warunki restauracji](film/conditions.png) · [Sklep](film/market.png) · [Stacja](film/fuel.png) · [Powrót do zbliżenia](film/close.png)

Po otwarciu sklepu widać pięć charakterystycznych znaków. P oznacza parking, burger restaurację, łóżko motel, kropla myjnię, klucz warsztat. Na przesuniętej mapie są też [ciężarówki](dotyk/pan-truck.png), [opony](dotyk/pan-tires.png), [parking ciężarówek](dotyk/pan-truck_park.png) i [ładowanie](dotyk/pan-charge.png). W widoku całej stacji sklep i dystrybutor mają własne znaki. Dotknięcie otwiera istniejący panel. Gest rozpoczęty na tabliczce może płynnie przejść w przesuwanie.

Film pokazuje jeden fragment od sekundy przed zakupem sklepu. Skrypt od początku nowej gry wysyła zdarzenia dotykowe. Nie ustawia salda, ruchu pojazdów ani kamery. Plik MP4 jest bez dźwięku. Dziennik CSV obejmuje klatki od wejścia na plac. W pliku run.txt zapisano też moment naciśnięcia „Graj”.

Wideo obejmuje 333 kolejne klatki z 790 klatek pełnego nagrania (od klatki 457). Przy 15 kl./s po 2,1 s widać komunikat o zakupie, po 7,1 s panoramę, po 9,5 s warunki restauracji, po 13,5 s sklep, po 16,5 s stację, a po 20,6 s zbliżenie. Zdarzenia i wybrane klatki są w [dzienniku Movie Maker](film/run.txt).

## Osobny zapis testowy

Na profilu QA uzupełniono wymagania i dokładną kwotę otwarcia parkingu. Po ponownym wczytaniu przyznano koszt jednego ulepszenia. Ta próba jest oddzielona od nagrania.

| Można budować | Potwierdzenie | Po wznowieniu | Można ulepszyć |
|---|---|---|---|
| ![Młotek](dotyk/fixture-build.png) | ![Zakup](dotyk/fixture-confirm.png) | ![Parking](dotyk/fixture-resumed.png) | ![Strzałka](dotyk/fixture-upgrade.png) |

## Odtworzenie

Godot 4.7.2, GL Compatibility. Wszystkie katalogi wyjściowe należy utworzyć poza projektem. Modele GLB są w repozytorium. Do ponownego wygenerowania służy Blender 4.3.2 i polecenie `blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- overview`.

```sh
godot --headless --editor --import --path . --quit
mkdir -p /tmp/hbt15/{widoki,dotyk,film,profil,koszt}
godot --path . --audio-driver Dummy --fixed-fps 24 --disable-render-loop --script tests/northpoint_overview.gd -- --customer --views --capture-dir=/tmp/hbt15/widoki
godot --path . --audio-driver Dummy --fixed-fps 24 --disable-render-loop --script tests/northpoint_overview_input.gd -- --customer --views --capture-dir=/tmp/hbt15/dotyk
godot --path . --write-movie /tmp/hbt15/gra.avi --fixed-fps 15 --script tests/northpoint_overview_movie.gd -- --capture-dir=/tmp/hbt15/film
godot --path . --audio-driver Dummy --fixed-fps 24 --script tests/northpoint_overview.gd -- --customer --capture-dir=/tmp/hbt15/profil
godot --path . --audio-driver Dummy --fixed-fps 24 --script tests/northpoint_overview.gd -- --customer --cost --capture-dir=/tmp/hbt15/koszt
```

Dla bazy `2ff3869` użyj osobnego, zaimportowanego katalogu projektu. Wskaż go przez `--path` i podaj bezwzględną ścieżkę do tego samego skryptu `northpoint_overview.gd` z etapu 15. Kolejność pomiarów to 1a, 1b, 2a, 2b, 3a, 3b. Litera a oznacza etap 14, b etap 15. Każde uruchomienie wymaga własnego katalogu wyników. Opcje `--views` i `--disable-render-loop` dotyczą zrzutów. Pomiar korzysta z normalnej pętli renderowania.

Do zmierzenia partii 2D dodaj `--canvas` do argumentów użytkownika po `--views`. Przy nieruchomej kamerze próba odczytuje licznik `RENDER_INFO_TYPE_CANVAS` po pięciu narysowanych klatkach dla każdego stanu. W kolejności pokazywanie, ukrycie i ponowne pokazanie warstwy tabliczek uzyskano [etap 14](profil/canvas-przed.txt) 73 → 63 → 73 oraz [etap 15](profil/canvas-po.txt) 64 → 63 → 64. Do ujęcia 1080 × 1920 służy przełącznik `--high`.

[Raport testów i ograniczenia pomiarów](../../TEST_REPORT.md)
