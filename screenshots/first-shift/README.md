# Stacja Północ · pierwsza zmiana

[Pełna zmiana](po/zmiana.mp4) · [Drugi klient ręcznie](recznie/start.mp4) · [Wersja wyjściowa](przed/zmiana.mp4)

Nagrania z Godot Movie Maker, 486 × 864, domyślna jakość 2, skala 3D 1.0. Każdy przebieg zaczyna się na nowym profilu. Skrypty podają zdarzenia dotyku do okna gry. Ruch, wypłaty, warunki budowy i czas obsługi wynikają z normalnej gry. Zachowano wszystkie klatki. Pliki MP4 zawierają obraz H.264 bez dźwięku.

| Przebieg | Od „Graj” do zatrudnienia | Od „Graj” do zakupu | Całe nagranie |
|---|---:|---:|---:|
| [Etap 12 · c5bd579](przed/zmiana.mp4) | 11,60 s | 23,73 s | 27,73 s · 15 kl./s |
| [Etap 13](po/zmiana.mp4) | 11,60 s | 30,67 s | 34,67 s · 15 kl./s |
| [Drugie tankowanie ręczne](recznie/start.mp4) | — | — | 12,60 s · 20 kl./s |

Czas liczony od dotknięcia „Graj” na osi Movie Maker. W pełnym przebiegu jest to klatka 12. Wersja wyjściowa wymagała zamknięcia oferty po zatrudnieniu. W etapie 13 karta zamyka się sama, a przed wejściem w Buduj skrypt pozostawia sekundę na obejrzenie działki. Różnice w typach klientów, pogodzie, czasie oczekiwania i reputacji są naturalne. Czasy dwóch przejść nie są miarą szybkości interfejsu.

## Zdjęcia z gry

| Moment | Etap 12 | Etap 13 |
|---|---|---|
| Misje | ![Misje wcześniej](przed/04-misje.png) | ![Misje po zmianie](po/04-misje.png) |
| Ekipa | ![Ekipa wcześniej](przed/06-ekipa.png) | ![Ekipa po zmianie](po/06-ekipa.png) |
| Obsługa · ten sam Trail | ![Pracownik wcześniej](przed/profil/worker.png) | ![Pracownik po zmianie](po/profil/worker.png) |
| Buduj | ![Katalog wcześniej](przed/10-buduj.png) | ![Katalog po zmianie](po/10-buduj.png) |
| Kadr po zakupie | ![Plac wcześniej](przed/11-sklep.png) | ![Plac po zmianie](po/11-sklep.png) |

[Powitanie](po/06b-powitanie.png) · [Samodzielna obsługa w filmie](po/07-praca.png) · [Przed odbiorem](po/08-kasa.png) · [Po odbiorze](po/09-portfel.png) · [Miejsce budowy](po/09b-plac.png) · [Sklep w nocy](po/profil/night.png)

### Przed budową i po otwarciu · ta sama kamera

| Przed | Po |
|---|---|
| ![Zamknięty](po/profil/closed.png) | ![Otwarty](po/profil/market.png) |

Para pochodzi z oddzielnego przebiegu kontrolnego. Widok ortograficzny ma szerokość 18,3 m. Test sprawdza identyczny transform kamery. Podczas nagrywania filmów skrypt nie steruje kamerą.

## Dziennik

[Dziennik zdarzeń](po/dziennik.csv) · [Każda klatka od wejścia na stację](po/frames.csv) · [Zapis wersji wyjściowej](przed/frames.csv) · [Drugi klient](recznie/start/frames.csv)

| Od Graj | Akcja lub zdarzenie | Krok | Portfel | Kasa | Diamenty | Misje | Rep. |
|---:|---|---:|---:|---:|---:|---|---:|
| 0,47 s | Wejście na stację | 1/6 | 120 zł | 0 zł | 0 | — | 0 |
| 1,27 s | Tankuj | 1/6 | 120 zł | 0 zł | 0 | — | 0 |
| 4,00 s | Zapłata klienta 1 | 2/6 | 155 zł | 0 zł | 0 | — | 1 |
| 4,80 s | Ulepszenie stacji | 3/6 | 0 zł | 0 zł | 0 | — | 1 |
| 6,20 s | Wejście w Misje | 3/6 | 0 zł | 0 zł | 0 | — | 1 |
| 7,47 s | Nagroda za obsługę | 3/6 | 40 zł | 0 zł | 0 | obsługa | 1 |
| 8,60 s | Nagroda za poziom 2 | 4/6 | 105 zł | 0 zł | 2 | obsługa, poziom 2 | 1 |
| 9,33 s | Powrót na plac | 4/6 | 105 zł | 0 zł | 2 | obsługa, poziom 2 | 1 |
| 10,20 s | Wejście w Ekipę | 4/6 | 105 zł | 0 zł | 2 | obsługa, poziom 2 | 1 |
| 11,60 s | Zatrudnienie | 5/6 | 15 zł | 0 zł | 2 | obsługa, poziom 2 | 1 |
| 11,67 s | Obsługa przez pracownika | 5/6 | 15 zł | 0 zł | 2 | obsługa, poziom 2 | 1 |
| 14,60 s | Zapłata klienta 2 | 5/6 | 15 zł | 48 zł | 2 | obsługa, poziom 2 | 2 |
| 15,47 s | Odbiór utargu | 6/6 | 63 zł | 0 zł | 2 | obsługa, poziom 2 | 2 |
| 18,33 s | Obsługa przez pracownika | 6/6 | 63 zł | 0 zł | 2 | obsługa, poziom 2 | 2 |
| 21,27 s | Zapłata klienta 3 i odbiór | 6/6 | 113 zł | 0 zł | 2 | obsługa, poziom 2 | 3 |
| 25,07 s | Obsługa przez pracownika | 6/6 | 113 zł | 0 zł | 2 | obsługa, poziom 2 | 3 |
| 28,00 s | Zapłata klienta 4 | 6/6 | 113 zł | 48 zł | 2 | obsługa, poziom 2 | 4 |
| 29,00 s | Wejście w Buduj | 6/6 | 113 zł | 48 zł | 2 | obsługa, poziom 2 | 4 |
| 30,67 s | Budowa sklepu | Gotowe | 3 zł | 48 zł | 2 | obsługa, poziom 2 | 4 |
| 31,73 s | Obsługa przez pracownika | Gotowe | 3 zł | 48 zł | 2 | obsługa, poziom 2 | 4 |

## Weryfikacja

W oknie graficznym próba pełnej zmiany i wznawiania przeszła 153/153, pierwsza rozbudowa 40/40, odbiór stacji 59/59, a gesty i katalog 72/72. Testy w oknie obejmują zapis zrzutów. [Wyniki zestawów](testy/wyniki.txt) · [Próby węża](testy/geometry.txt) · [Zapisane stany PL i EN](testy/ekrany)

Testy kontrolne mają osobne zapisy. Sprawdzają okna 540 × 960 i 540 × 1200, marginesy 26/74/30/58 w jednostkach interfejsu, przewijanie, dotyk, cofanie, ograniczony ruch, pomijanie, wznowienie i dostęp do obu budynków. Wykorzystują programowo wysyłane zdarzenia. W ostatniej próbie interfejsu Godot renderował na żądanie wyłącznie badane klatki. Filmy i pomiary wydajności korzystały z ciągłego renderowania. W teście geometrii osobno podstawiono auta do pomiarów i sfinansowano drugie stanowisko na profilu testowym. W nagraniach nie stosowano tych operacji.

## Koszt renderowania

Godot 4.7.2, GL Compatibility, Mesa 25.0.7 llvmpipe, LLVM 19.1.7, Xvfb. Okno 540 × 960, jakość 1, skala 3D 0,88. W obu wersjach użyto identycznych parametrów kamery w każdej parze. Stałe ziarno 68427, dzień, bez opadów, symulacja zatrzymana na czas próby. Po 10 klatkach rozgrzewki test bierze 40 kolejnych odstępów między sygnałami końca rysowania. Podano 38. czas po uporządkowaniu, medianę wywołań rysowania widocznych obiektów i monitor MEMORY_STATIC na końcu próby. Nie mierzono pamięci całego procesu ani VRAM.

| Scena | Rysowania | Pamięć statyczna MiB | p95 klatki w ms |
|---|---:|---:|---:|
| Start | 237 → 237 | 85,14 → 85,30 | 231,95 → 245,68 |
| Pracownik przy aucie | 260 → 256 | 91,74 → 93,18 | 161,06 → 149,00 |
| Otwarty sklep | 341 → 344 | 97,03 → 101,45 | 240,94 → 370,94 |

[JSON przed](przed/profil/benchmark.json) · [JSON po](po/profil/benchmark.json). To pojedyncze serie na programowym rendererze, wrażliwe na obciążenie CPU. Brak danych z fizycznego telefonu.

## Odtworzenie

```sh
godot --headless --editor --import --path . --quit
godot --path . --write-movie /tmp/shift.avi --fixed-fps 15 --script tests/northpoint_shift.gd -- --capture-dir=/tmp/shift
godot --path . --write-movie /tmp/manual.avi --fixed-fps 20 --script tests/northpoint_start.gd -- --capture-dir=/tmp/manual
godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_shift_profile.gd -- --customer --capture-dir=/tmp/shift-profile
godot --disable-render-loop --audio-driver Dummy --fixed-fps 10 --path . --script tests/northpoint_shift_checks.gd -- --on-demand --capture-dir=/tmp/shift-checks
godot --headless --path . --script tests/northpoint_shift_hose.gd
```

Do pomiaru bazowego uruchomiono ten sam plik `northpoint_shift_profile.gd` z zewnętrznej ścieżki na wersji `c5bd579`. Do odtworzenia modeli i ilustracji służą poniższe polecenia.

```sh
blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- first_shift
godot --headless --editor --import --path . --quit
godot --audio-driver Dummy --path . --script tools/art/render_shift.gd
godot --headless --editor --import --path . --quit
```
