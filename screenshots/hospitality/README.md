# Stacja Północ · restauracja JUNIPER i motel

[Film z restauracji](restaurant.mp4) · [Film z motelu](motel.mp4) · [Panorama](poHD/wide.png) · [Testy](testy.txt) · [Pomiary CSV](profil/wyniki.csv)

| JUNIPER przed | JUNIPER po | Odbiór posiłku |
| --- | --- | --- |
| ![Restauracja przed](przed/restaurant-service.png) | ![Restauracja po](po/restaurant-service.png) | ![Przekazanie tacy](po/restaurant-close.png) |

| Motel przed | Motel po | Odbiór klucza |
| --- | --- | --- |
| ![Motel przed](przed/motel-service.png) | ![Motel po](po/motel-service.png) | ![Przekazanie klucza](po/motel-close.png) |

## Zrzuty z Godota

Dwa przebiegi porównawcze zaczynają się z tym samym ziarnem 68427 i czasem 1795770000 na oddzielnych zapisach. Wersją bazową jest `2437e3169014bd0915987d500197fadb9e83041e`. Profil testowy pomija samouczek, przyznaje środki i reputację oraz wybiera przyjazdy. Kupuje wymagane poziomy przez system gry. W obu wersjach używa tych samych modeli aut, kolejności zdarzeń i kroków po 0,05 s.

Dla każdej wersji zapisano 24 kadry na profilu 1 oraz 10 dodatkowych na profilu 2. [Stan przed](przed/views.json) i [stan po](po/views.json) zawierają transformację i szerokość kamery, rozmiar, skalę, język, pogodę, światło, poziomy oraz dane aktywnych wizyt. Kolejność pól wizyty to lokal, stanowisko, numer, model, lakier, faza, postęp, położenie pojazdu, przebyty odcinek pieszy i flaga rozliczenia. W parach `player` każda wersja sama ustawia domyślną kamerę. W pozostałych parach również kadr jest identyczny. [Sumy kontrolne PNG](sha256.txt).

| Ujęcie | Etap 16 | Etap 17 |
| --- | --- | --- |
| JUNIPER · przed otwarciem | [przed](przed/restaurant-locked.png) | [po](po/restaurant-locked.png) |
| JUNIPER · kamera gracza | [przed](przedHD/restaurant-player.png) | [po](poHD/restaurant-player.png) |
| JUNIPER · obsługa | [przed](przedHD/restaurant-service.png) | [po](poHD/restaurant-service.png) |
| JUNIPER · zbliżenie kontrolne | [przed](przedHD/restaurant-close.png) | [po](poHD/restaurant-close.png) |
| JUNIPER · pełne obłożenie | [przed](przedHD/restaurant-full.png) | [po](poHD/restaurant-full.png) |
| JUNIPER · noc | [przed](przed/restaurant-night.png) | [po](po/restaurant-night.png) |
| JUNIPER · deszcz | [przed](przed/restaurant-rain.png) | [po](po/restaurant-rain.png) |
| JUNIPER · zmierzch | [przed](przed/restaurant-evening.png) | [po](po/restaurant-evening.png) |
| JUNIPER · powrót | [przed](przed/restaurant-return.png) | [po](po/restaurant-return.png) |
| Motel · przed otwarciem | [przed](przed/motel-locked.png) | [po](po/motel-locked.png) |
| Motel · kamera gracza | [przed](przedHD/motel-player.png) | [po](poHD/motel-player.png) |
| Motel · obsługa | [przed](przedHD/motel-service.png) | [po](poHD/motel-service.png) |
| Motel · zbliżenie kontrolne | [przed](przedHD/motel-close.png) | [po](poHD/motel-close.png) |
| Motel · pełne obłożenie | [przed](przedHD/motel-full.png) | [po](poHD/motel-full.png) |
| Motel · noc | [przed](przed/motel-night.png) | [po](po/motel-night.png) |
| Motel · deszcz | [przed](przed/motel-rain.png) | [po](po/motel-rain.png) |
| Motel · zmierzch | [przed](przedHD/motel-evening.png) | [po](poHD/motel-evening.png) |
| Motel · powrót | [przed](przed/motel-return.png) | [po](po/motel-return.png) |
| Panorama obu lokali | [przed](przed/wide.png) | [po](po/wide.png) |
| Parking 3/3 | [przed](przed/parking-full.png) | [po](po/parking-full.png) |
| EN · 9 na 20 | [przed](przed/tall.png) | [po](po/tall.png) |
| Ograniczony ruch | [przed](przed/reduced.png) | [po](po/reduced.png) |

## Dwie wizyty od wjazdu na plac do wyjazdu

W filmach również przyznano środki i wskazano po jednym przyjeździe. Zdarzenie dotykowe naciska prawdziwy przycisk **Obsłuż**. Kamera testowa śledzi auto, zbliża się do rąk i wraca do auta. Zbliżenia inspekcyjne sięgają bliżej niż gest gracza. Gra steruje dojściem, pracą, naliczeniem, powrotem i odjazdem. Wizyta w motelu odbywa się o zmierzchu, a w galerii porównawczej także w dzień. Na wąskiej drodze obok sklepu fragment samochodu czasem znika za zabudową.

- [Restauracja, klatki 0–356](film/restaurant/frames.csv) · Sprint · 14,875 s · przekazanie w klatkach 181–205 · rozliczenie w klatce 260.
- [Motel, klatki 0–457](film/motel/frames.csv) · Coast · 19,083 s · przekazanie w klatkach 236–264 · rozliczenie w klatce 328.

Movie Maker rejestrował jeden krok symulacji na klatkę. Pliki MP4 mają 486 × 864 i 24 kl./s, bez ścieżki audio. Zachowano wszystkie klatki od pierwszej do ostatniej linii CSV. Pominięto pięć technicznych klatek kończenia testu po wyjeździe. [Dziennik restauracji](film/restaurant/run.txt) i [dziennik motelu](film/motel/run.txt) pokazują rzeczywisty czas nagrania na CPU. Tempo odtwarzania filmu nie jest wynikiem pomiaru płynności gry.

## Animacja i logika

- Po wyborze restauracji z bliska widok odsłania taras, pozostawiając nawierzchnię parkingu i auta. Przy motelu kamera odsłania recepcję, ukrywając pobliski słup i odcinek przewodów. Po oddaleniu wraca pełna geometria. Jeden świerk przesunięto z miejsca obsługi na skraj działki.
- Skrypt wizyty w `scripts/art/counter_visit.gd` przechowuje tylko tymczasowy stan wizualny. Sygnał rozpoczęcia utrwala czas samej pracy przed ewentualną zmianą poziomu. Właściwy gest zależy od dojścia i czasu pozostałego w istniejącej wizycie. Ustawienie rąk wynika z położenia dłoni i długości dwóch odcinków kończyny. Położenie tacy interpoluje między dwiema parami dłoni, a brelok przechodzi płynnie między chwytami.
- Za wykonawcę odpowiada `world_crew.gd`. Obsługa ręczna korzysta z czasowego aktora. Pracownik ma stanowisko po zatrudnieniu. Karty menedżerów pozostają osobnym mechanizmem. Przy oddaleniu rekwizyty są ukrywane. Tryb ograniczonego ruchu używa ustalonych póz zamiast kołysania i machania.
- W [kontroli obsługi](proba/run.txt) sprawdzono poziomy 0, 1, 18 i 19 dla restauracji oraz 0, 1, 19, 20, 49 i 50 dla motelu. Pełne obłożenie to 2/2 i 3/3. Testy obejmują wielokrotne dotknięcia, pauzę, ponowne wczytanie, rozbudowę, zmianę kadru, zatrudnienie w trakcie, trening, portfel, kasy, anulowanie i usunięcie gości. [Dane wizyt](proba/reservations.csv) obejmują dwa uruchomienia gry, po wczytaniu numery zaczynają się od nowa.
- W ostatnich 180 sekundach próby dobór klientów prowadził zwykły generator popytu na rozwiniętym profilu. Przyjęto 32 wizyty i odjechało 25 pojazdów. Restauracja obsłużyła 7 wizyt, motel 8. Liczniki porzuceń i awaryjnych odblokowań wyniosły zero. [Osobna próba](proba/granice.txt) sprawdza wspólny przejazd z warsztatem i pojedynczy gest przy syntetycznym dolnym limicie 0,65 s. [Pełna pierwsza zmiana](proba/samouczek.txt) zaczyna się od nowej gry.
- Makiety są odniesieniem stylistycznym. Gra zachowuje działki i skalę Stacji Północ. Różnice obejmują szerokość okienka dla trzech par, proporcje sylwetek, płytszą ekspozycję wnętrza za markizą i prostsze cienie, odbicia oraz roślinność. Ciepłe światło okien wynika z materiału i pory dnia. Okna nie sygnalizują obłożenia.

## Wydajność

Trzy pary A/B uruchomiono kolejno, zawsze od bazy, w oddzielnych procesach Godota 4.7.2. GL Compatibility, Mesa llvmpipe 25.0.7, CPU AMD EPYC 9V74, limit czterech rdzeni, Xvfb bez VSync. Profil 1, 540 × 960 i skala 3D 0,88. Po 10 klatkach rozgrzewki zapisano 40 odstępów między sygnałami zakończenia rysowania. p95 w ms to 38. czas po uporządkowaniu próby. Tabela zawiera trzy surowe p95, ich medianę, medianę wywołań rysowania i pamięć statyczną Godota w MiB. Symulacja w tych próbach jest zatrzymana. [Surowe dane i parametry](profil).

| Scena | Etap | p95 · 1 | p95 · 2 | p95 · 3 | Mediana p95 | Rysowania | MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Panorama | 16 | 342,215 | 421,841 | 323,767 | 342,215 | 569 | 93,19 |
| Panorama | 17 | 529,463 | 400,510 | 490,740 | 490,740 | 523 | 93,37 |
| Parking 3/3 | 16 | 282,240 | 316,541 | 297,305 | 297,305 | 246 | 92,56 |
| Parking 3/3 | 17 | 351,390 | 286,582 | 284,658 | 286,582 | 236 | 92,75 |
| JUNIPER 2/2 | 16 | 230,327 | 371,857 | 316,612 | 316,612 | 279 | 92,88 |
| JUNIPER 2/2 | 17 | 309,081 | 379,489 | 340,166 | 340,166 | 244 | 93,05 |
| Motel 3/3 | 16 | 365,930 | 384,786 | 329,641 | 365,930 | 372 | 93,19 |
| Motel 3/3 | 17 | 494,876 | 328,900 | 447,380 | 447,380 | 320 | 93,36 |
Mediana p95 parkingu spadła o 3,6%, a wzrosła w restauracji o 7,4%, w motelu o 22,3% i w panoramie o 43,4%. Najbardziej konsekwentna była zmiana restauracji, gdzie wszystkie trzy pary wykazały wzrost. W motelu i panoramie dwie pary wykazały wzrost, a jedna spadek. Liczba wywołań rysowania spadła we wszystkich czterech kadrach. Pamięć statyczna zwiększyła się o około 0,17–0,19 MiB. Nie zmieniano domyślnej jakości. Nie wykonywano pomiarów na telefonie.

[Osobny pomiar w ruchu](profil/animacja) obejmuje po jednej wizycie na poziomie 1, z krokiem 1/24 s na klatkę, tym samym początkiem i końcem w obu wersjach oraz rozgrzewką 10 i próbą 40 klatek. W restauracji p95 zmieniło się z 313,006 do 301,479 ms, w motelu z 320,454 do 444,246 ms. To pojedyncze przebiegi.

[Próba widoczności](profil/warstwy/run.txt) porównuje normalny kadr z ukryciem obu fasad oraz osobno z ukryciem wykonawców i gości tych lokali. Kubek i moduły rozbudowy są oddzielnymi obiektami. W teście parkingu przy ladach nie było postaci. Poniżej pojedyncze p95 w ms.

| Scena | Całość | Bez obu fasad | Bez obsługi i gości |
| --- | ---: | ---: | ---: |
| Parking | 355,819 | 268,215 | — |
| JUNIPER | 399,127 | 517,468 | 329,883 |
| Motel | 293,473 | 350,511 | 366,404 |
| Panorama | 377,778 | 355,788 | 382,739 |

Ukrycie postaci obniżyło p95 w restauracji, lecz wyników tej próby nie da się uogólnić na motel ani panoramę. Po ukryciu fasad w zbliżeniach wzrósł czas rysowania mimo mniejszej liczby wywołań. Usunięcie przesłony zmienia też widoczność tła. Duży rozrzut na llvmpipe ogranicza możliwość przypisania różnic jednemu elementowi.

## Odtwarzanie

Wymagany jest Godot 4.7.2 lub zgodny. Polecenia oprócz importu wymagają okna graficznego. Testy korzystają z odrębnych zapisów. Zmiana flagi `--restaurant` na `--motel` przełącza nagranie na recepcję. Do pomiarów bazowych użyto osobnego drzewa etapu 16 i wskazano skrypt testu z etapu 17 ścieżką bezwzględną. Próba w ruchu dodatkowo wymaga skopiowania samego pomocnika `tests/northpoint_hospitality.gd` do katalogu testów bazy.

```sh
godot --headless --editor --import --path . --quit
mkdir -p /tmp/hbt17
godot --path . --fixed-fps 24 --audio-driver Dummy --disable-render-loop --script tests/northpoint_hospitality.gd -- --customer --capture-dir=/tmp/hbt17/stills
godot --path . --fixed-fps 24 --audio-driver Dummy --disable-render-loop --script tests/northpoint_hospitality.gd -- --customer --high --detail --capture-dir=/tmp/hbt17/hd
godot --path . --fixed-fps 24 --audio-driver Dummy --disable-render-loop --script tests/northpoint_hospitality_checks.gd -- --capture-dir=/tmp/hbt17/test
godot --path . --fixed-fps 24 --audio-driver Dummy --disable-render-loop --script tests/northpoint_hospitality_edge.gd -- --customer --capture-dir=/tmp/hbt17/edge
godot --path . --fixed-fps 24 --audio-driver Dummy --script tests/northpoint_hospitality.gd -- --customer --bench --capture-dir=/tmp/hbt17/static
godot --path . --fixed-fps 24 --audio-driver Dummy --script tests/northpoint_hospitality_motion.gd -- --customer --bench --capture-dir=/tmp/hbt17/motion
godot --path . --fixed-fps 24 --audio-driver Dummy --script tests/northpoint_hospitality_layers.gd -- --customer --bench --capture-dir=/tmp/hbt17/layers
godot --path . --fixed-fps 24 --resolution 540x960 --write-movie /tmp/hbt17/restaurant.avi --script tests/northpoint_hospitality_movie.gd -- --customer --restaurant --capture-dir=/tmp/hbt17/restaurant
godot --path . --fixed-fps 24 --resolution 540x960 --write-movie /tmp/hbt17/motel.avi --script tests/northpoint_hospitality_movie.gd -- --customer --motel --capture-dir=/tmp/hbt17/motel
```

Odtworzenie modeli w Blenderze 4.3.2 oraz wygenerowanie miniatur i obszarów wyboru w osobnym katalogu. Z wyników wybiera się tylko pliki i wiersze `north_restaurant` i `north_motel`.

```sh
blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- hospitality
godot --headless --editor --import --path . --quit
cp data/visual/business_bounds.gd data/visual/cards_stage17.gd
godot --path . --script tools/art/render_business_cards.gd -- --district=north --output=/tmp/hbt17/cards --bounds=res://data/visual/cards_stage17.gd
```
