# Stacja Północ · parking i myjnia

[Film z parkingu](parking.mp4) · [Film z myjni](wash.mp4) · [Panorama HD](po/hd/wide.png) · [Testy](testy.txt) · [Pomiary](profil/wyniki.csv)

| Parking · etap 15 | Parking · etap 16 |
|---|---|
| [![Sprint przed](przed/parking-service.png)](przed/hd/parking-service.png) | [![Sprint po](po/parking-service.png)](po/hd/parking-service.png) |
| **Myjnia · etap 15** | **Myjnia · etap 16** |
| [![Coast przed](przed/wash-service.png)](przed/hd/wash-service.png) | [![Coast po](po/wash-service.png)](po/hd/wash-service.png) |

Kliknięcie ujęcia otwiera dodatkowy przebieg 1080 × 1920 w profilu 2. Zestawienie z dwiema ilustracjami użytkownika przekazano oddzielnie. W grze zachowano oryginalny HUD, ustawienie lokali, role pracowników i lakier pojazdów. Różnice względem ilustracji widać przede wszystkim w sylwetkach, odbiciach na asfalcie i kształtach zieleni. Przy szerokim ujęciu ekran i dłoń kierowcy są małe.

## Przebiegi kontrolne

Podstawą jest `c65fd165055b97e03ab1f5a272408fe042dd87d4` z `feature/northpoint-overview`. Oddzielny profil QA pomija samouczek, przyznaje gotówkę i reputację, kupuje poziomy i zleca przyjazd wybranego modelu. Ruch auta, kolejka, wejście do usługi, upływ czasu, rozliczenie i zwolnienie miejsca wynikają z tej samej symulacji co w grze. Parę stanowią dwa przebiegi od tego samego stanu początkowego.

Dla 33 par w profilu podstawowym i 5 par HD porównano całe [metryki przed](przed/views.json) i [po](po/views.json) oraz [HD przed](przed/hd/views.json) i [HD po](po/hd/views.json). Uwzględniają ziarno 68427, zegar, pogodę, światło, saldo, poziomy, aktywne wizyty, model, wariant koloru, pozycję, pokonany odcinek pieszy, fazę, postęp, płatność oraz ustawienia widoku. Pojedyncze krople i ruch listowia mogą różnić się między klatkami. [Sumy kontrolne](sha256.txt) dotyczą oryginalnych PNG z bufora okna Godota.

| Sytuacja | Parking 15 → 16 | Myjnia 15 → 16 |
|---|---|---|
| Zamknięte | [15](przed/parking-locked.png) → [16](po/parking-locked.png) | [15](przed/wash-locked.png) → [16](po/wash-locked.png) |
| Można zbudować | [15](przed/parking-ready.png) → [16](po/parking-ready.png) | [15](przed/wash-ready.png) → [16](po/wash-ready.png) |
| Po zakupie | [15](przed/parking-open.png) → [16](po/parking-open.png) | [15](przed/wash-open.png) → [16](po/wash-open.png) |
| Wjazd | [15](przed/parking-arriving.png) → [16](po/parking-arriving.png) | [15](przed/wash-arriving.png) → [16](po/wash-arriving.png) |
| Postój | [15](przed/parking-stopped.png) → [16](po/parking-stopped.png) | [15](przed/wash-stopped.png) → [16](po/wash-stopped.png) |
| Początek obsługi | [15](przed/parking-start.png) → [16](po/parking-start.png) | [15](przed/wash-start.png) → [16](po/wash-start.png) |
| Praca | [15](przed/parking-service.png) → [16](po/parking-service.png) | [15](przed/wash-service.png) → [16](po/wash-service.png) |
| Kamera gracza | [15](przed/parking-player.png) → [16](po/parking-player.png) | [15](przed/wash-player.png) → [16](po/wash-player.png) |
| Deszcz | [15](przed/parking-rain.png) → [16](po/parking-rain.png) | [15](przed/wash-rain.png) → [16](po/wash-rain.png) |
| Noc | [15](przed/parking-night.png) → [16](po/parking-night.png) | [15](przed/wash-night.png) → [16](po/wash-night.png) |
| Ostatnia część obsługi | [15](przed/parking-rinse.png) → [16](po/parking-rinse.png) | [15](przed/wash-rinse.png) → [16](po/wash-rinse.png) |
| Przed rozliczeniem | [15](przed/parking-finish.png) → [16](po/parking-finish.png) | [15](przed/wash-finish.png) → [16](po/wash-finish.png) |
| Wycofanie | [15](przed/parking-reverse.png) → [16](po/parking-reverse.png) | [15](przed/wash-reverse.png) → [16](po/wash-reverse.png) |
| Zwolnione miejsce | [15](przed/parking-clear.png) → [16](po/parking-clear.png) | [15](przed/wash-clear.png) → [16](po/wash-clear.png) |

| Dodatkowe ujęcie | Przed | Po |
|---|---|---|
| Trzy auta na parkingu | [15](przed/hd/parking-full.png) | [16](po/hd/parking-full.png) |
| Dwa stanowiska jednej myjni | [15](przed/hd/wash-double.png) | [16](po/hd/wash-double.png) |
| Oba lokale w panoramie | [15](przed/hd/wide.png) | [16](po/hd/wide.png) |
| EN, ekran 9:20 | [15](przed/tall.png) | [16](po/tall.png) |
| EN, ograniczony ruch | [15](przed/reduced.png) | [16](po/reduced.png) |

## Filmy i ruch wielu pojazdów

Oba nagrania przedstawiają profil QA. Zbliżenia korzystają ze stałych kamer diagnostycznych. Ujęcia `player` pokazują zwykłą kamerę po wyborze lokalu. Przyciski i interfejs pozostały widoczne. Każda klatka odpowiada 1/24 s symulacji. Movie Maker na CPU renderował wolniej niż w czasie rzeczywistym. Pliki MP4 nie służą do oceny wydajności telefonu.

| Film bez dźwięku · 486 × 864 | Klatki | Dotyk „Obsłuż” | Sprzedaż | Początek cofania |
|---|---|---|---|---|
| [Parking](parking.mp4) · [CSV](film/parking/frames.csv) · [log](film/parking/run.txt) | 0–238 · 9,96 s | 80 | 183 · 78 zł | 207 |
| [Myjnia](wash.mp4) · [CSV](film/wash/frames.csv) · [log](film/wash/run.txt) | 0–220 · 9,21 s | 52 | 186 · 156 zł | 186 |

W każdym pliku zachowano jeden ciąg od pierwszej klatki dojazdu na plac do wyjazdu z kadru usługi. Przy konwersji pominięto pięć technicznych klatek kończenia testu po wyjeździe. W profilu włączono nagrywanie po dojeździe z autostrady do strefy obiektu.

[Zapis próby wielu pojazdów](proba/reservations.csv) ma krok 0,05 s. [Wyniki i rachunki](proba/run.txt) obejmują 11 kontrolowanych wizyt. Przy parkingu numery 4–6 oznaczają trzy jednocześnie zajęte miejsca. W myjni numery 7 i 8 oznaczają Sprinta i Pine z przesunięciem rozpoczęcia pracy o 0,85 s. Kolumna `wash_drive` identyfikuje właściciela wspólnego przejazdu, `reserved` informuje o blokadzie stanowiska. Po ponownym wczytaniu profilu numeracja wizyt zaczyna się od nowa.

W ostatnich 180 sekundach tej próby po zakupie poziomów i zatrudnieniu personelu klientów wybiera zwykły generator popytu. Przyjęto 38 wizyt, odjechały 33 auta, nikt nie zrezygnował i nie było interwencji mechanizmu usuwania zablokowanych aut. Rozliczono 14 tankowań, 12 postojów i 8 myć. Szczyt zajętości wyniósł wtedy 2/3 oraz 2/2. Osobny test `northpoint_shift` prowadzi od pierwszego uruchomienia do sklepu bez zasilania portfela.

## Co kontroluje symulacja

- Parking wymaga stacji na poziomie 2, reputacji 9 i 245 zł. Pojemność na poziomach 1, 14, 15, 43 i 44 to odpowiednio 1, 1, 2, 2 i 3. Wygaszenie z krzyżem, zieleń i bursztyn pokazują stan każdego miejsca. Rezerwacja trwa do `release_bay`, również podczas wycofywania. Ekran i bilet reagują na istniejącą wizytę.
- Myjnia wymaga stacji na poziomie 3, reputacji 14 i 580 zł. Na poziomach 1, 24 i 25 działa odpowiednio 1, 1 i 2 stanowiska. Oddzielne zestawy dysz pracują na dwóch wysokościach. Zależnie od szerokości kamery gra ogranicza cząstki, a w trybie oszczędnym zatrzymuje szczotki i wyłącza rozpryski. Lampki nie dodają świateł dynamicznych.
- Punkty ruchu symulacji są niezmienione. W warstwie graficznej ostatni odcinek podejścia rozkłada kierowców obok siebie. Pozycje obsługi przy autach odsunięto od walców i sąsiednich miejsc. Pracownik rozpoczyna pracę automatycznie, a płatność trafia do kasy lokalu. Ręczna obsługa zasila portfel. W tej wersji brak karty menedżera z umiejętnością automatyzacji dla tych dwóch usług. Tom i Zofia przyspieszają obsługę.
- Świeży odczyt zapisu nie odtwarza tymczasowych wizyt. Sprawdzono zapis podczas pracy, wznowienie tej samej sesji oraz ponowne wczytanie po płatności. Bez zmian schematu zapisu i bez ponownego naliczania.

## Pomiar czasu klatki

Godot 4.7.2, GL Compatibility, Mesa 25.0.7, llvmpipe LLVM 19.1.7, 256 bitów. Linux z CPU AMD EPYC 9V74 i limitem czterech rdzeni, Xvfb bez synchronizacji pionowej. Okno 540 × 960, profil 1, skala 3D 0,88. Brak danych z telefonu z Androidem.

Każda para to osobne procesy A (etap 15) i B (etap 16). Po 10 klatkach rozgrzewki zapisano 40 kolejnych odstępów między sygnałami `frame_post_draw`. W tabeli p95 to 38. czas po uporządkowaniu, w milisekundach. Wywołania rysowania to mediana wartości środkowych z trzech przebiegów. MiB oznaczają medianę `MEMORY_STATIC`. Symulacja zatrzymuje się w ustalonej fazie na czas odczytu. To koszt renderowania ustalonego kadru. Film i test wielu stanowisk obejmują także przebieg symulacji.

| Scena | Etap | p95 · 1 | p95 · 2 | p95 · 3 | Mediana p95 | Rysowania | MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Panorama | 15 | 309,07 | 434,92 | 728,35 | 434,92 | 509 | 89,98 |
| Panorama | 16 | 381,94 | 597,58 | 428,91 | 428,91 | 498 | 95,51 |
| Parking 3/3 | 15 | 384,45 | 274,12 | 260,32 | 274,12 | 246 | 89,94 |
| Parking 3/3 | 16 | 301,01 | 326,14 | 394,30 | 326,14 | 241 | 91,55 |
| Myjnia | 15 | 363,26 | 266,73 | 666,42 | 363,26 | 303 | 88,82 |
| Myjnia | 16 | 347,64 | 327,73 | 479,96 | 347,64 | 307 | 90,43 |

W serii końcowej zmiana mediany p95 wyniosła -1,4% w panoramie, +19,0% na parkingu i -4,3% w myjni. Niższa wartość oznacza krótszy czas klatki. Rozrzut jest duży. Wyników z llvmpipe nie można przeliczyć na klatki na telefonie.

[CSV](profil/wyniki.csv) i [surowe przebiegi](profil) zawierają dane trzech par w kolejności 1a, 1b, 2a, 2b, 3a, 3b. [Pierwsza seria](pierwszy-pomiar) pochodzi sprzed oddzielenia klipu kierowcy od wspólnych animacji i końcowej poprawki czyszczenia efektów. Zachowano obie serie z uwagi na zmienność czasu klatki w chmurze.

## Odtwarzanie

Z katalogu projektu. Do zrzutów i filmów potrzebne jest okno graficzne. Flaga `--high --detail` w teście zrzutów wybiera pięć dodatkowych ujęć HD. W testach bazowych skrypt z tej gałęzi podano przez ścieżkę bezwzględną, uruchamiając Godota w kopii projektu na `c65fd16`.

```sh
godot --headless --editor --import --path . --quit
godot --path . --audio-driver Dummy --fixed-fps 24 --disable-render-loop --script tests/northpoint_services_checks.gd -- --trace-blockage --capture-dir=/tmp/hbt16/proba
godot --path . --audio-driver Dummy --fixed-fps 24 --disable-render-loop --script tests/northpoint_services.gd -- --customer --capture-dir=/tmp/hbt16/widoki
godot --path . --audio-driver Dummy --fixed-fps 24 --script tests/northpoint_services.gd -- --customer --bench --capture-dir=/tmp/hbt16/pomiar
godot --path . --write-movie /tmp/hbt16/parking.avi --fixed-fps 24 --script tests/northpoint_service_movie.gd -- --customer --parking --capture-dir=/tmp/hbt16/parking
godot --path . --write-movie /tmp/hbt16/wash.avi --fixed-fps 24 --script tests/northpoint_service_movie.gd -- --customer --wash --capture-dir=/tmp/hbt16/wash
```

Generowanie modeli, wspólnego tarasu i miniatur z użyciem Blendera 4.3.2 oraz Godota.

```sh
blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- courtyard
godot --headless --editor --import --path . --quit
godot --path . --script tools/art/render_business_cards.gd -- --district=north --output=/tmp/hbt16/cards
cp /tmp/hbt16/cards/north_parking.png /tmp/hbt16/cards/north_wash.png assets/ui/business/
godot --headless --editor --import --path . --quit
```
