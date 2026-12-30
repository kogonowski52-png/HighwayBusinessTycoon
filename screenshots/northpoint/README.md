# Highway Business Tycoon · Stacja Północ

Gałąź [feature/northpoint-premium](https://github.com/kogonowski52-png/HighwayBusinessTycoon/tree/feature/northpoint-premium) zaczyna się na `5a5108e`, zgodnie z bazą 1.0.0-beta.2 opisaną w paczce. Gra nadal działa offline. Nie zmieniono formatu zapisów, cen, czasów i progów rozwoju ani ustawień aplikacji, podpisu, reklam, zakupów, serwera i publikacji. Nie przygotowano wydania do sklepu ani nie scalono zmian z main.

## Pierwsza sprzedaż i zakup

[Film z pierwszego klienta i zmiany wiaty 1 → 2](start.mp4) · [Film z montażu dachu z panelami 4 → 5](po.mp4).

Godot Movie Maker zapisał dwa osobne, ciągłe przebiegi sceny `roadside.tscn`, 486 × 864. Pierwszy trwa 8,30 s przy 20 kl./s, drugi 8,25 s przy 24 kl./s. Filmy H.264 są bez dźwięku. Białe kółko wskazuje dotknięcie. Skrypt wysyła zdarzenia ScreenTouch do przycisków Tankuj, Ulepsz i Mapa. W obu przypadkach silnik potwierdził jednego opłaconego klienta, oczekiwany model i widok panoramy. Samouczek został pominięty. W drugim przebiegu profil dostał środki na dojście do poziomu 4. Tempo Movie Makera jest stałe i nie mierzy płynności gry.

## Pary zrzutów z Godota

| Stan | Wersja bazowa | Po zmianach |
| --- | --- | --- |
| Pierwszy klient przy pompie | [Start](przed/01-start.png) | [Start](po/01-start.png) |
| Rozwinięta stacja | [Poziom 25](przed/02-stacja.png) | [Poziom 25](po/02-stacja.png) |
| Widok kompleksu | [Mapa](przed/03-panorama.png) | [Mapa](po/03-panorama.png) |
| Ta sama stacja nocą | [Noc](przed/04-noc.png) | [Noc](po/04-noc.png) |

Obie serie mają 540 × 960 pikseli, stałe ziarno 68427, profil średni i bezchmurną pogodę. Scenariusz `tests/northpoint_window.gd` zatrzymuje automatyczną fizykę na czas zdjęć. Wykonuje 0,3 s symulacji na starcie, rozwija obiekty na odrębnym profilu i wykonuje kolejne 16 s. Kadr w każdej wersji odpowiada jej domyślnej kamerze. Zmiana odległości jest częścią projektu. Warunek pierwszej sprzedaży i jej skutki pokazują filmy.

## Ekrany i regiony

- [Start EN](ekrany/01-en.png), [obsługa w nocy](ekrany/02-en-night.png), [menu lokalizacji](ekrany/03-location.png) i [zakup 14 → 15](ekrany/05-bays.png).
- [Dwa przewody w czasie obsługi](ekrany/06-two-bays.png), [MAX](ekrany/07-max.png), [ekipa](ekrany/10-team.png), [kolekcja](ekrany/10-managers.png), [budowa](ekrany/10-sites.png) i [flota](ekrany/10-fleet.png).
- [Atlas I](ekrany/08-atlas.png), [atlas II](ekrany/09-atlas.png), [sklep](ekrany/10-shop_featured.png) i [nagrody](ekrany/10-free_rewards.png). Bardzo wysokie saldo na części ujęć pochodzi z testu skracania dużych liczb.
- [48 ujęć regionów](regiony/) obejmuje start i rozwój, każdy w dzień i noc. Wzorzec nazwy pliku to `<region>-1-start-day.png`, `<region>-1-start-night.png`, `<region>-2-campus-day.png` oraz `<region>-2-campus-night.png`.

| Region | Usługi | Rozwinięta lokalizacja |
| --- | ---: | --- |
| Stacja Północ | 11 | [Dzień](regiony/north-2-campus-day.png) · [Noc](regiony/north-2-campus-night.png) |
| Desert Highway | 10 | [Dzień](regiony/desert-2-campus-day.png) · [Noc](regiony/desert-2-campus-night.png) |
| Green Valley | 4 | [Dzień](regiony/valley-2-campus-day.png) · [Noc](regiony/valley-2-campus-night.png) |
| Alpine Pass | 4 | [Dzień](regiony/alpine-2-campus-day.png) · [Noc](regiony/alpine-2-campus-night.png) |
| Ocean Coast | 5 | [Dzień](regiony/ocean-2-campus-day.png) · [Noc](regiony/ocean-2-campus-night.png) |
| Metro City | 7 | [Dzień](regiony/metro-2-campus-day.png) · [Noc](regiony/metro-2-campus-night.png) |
| Tropical Island | 8 | [Dzień](regiony/tropical-2-campus-day.png) · [Noc](regiony/tropical-2-campus-night.png) |
| Route 66 | 6 | [Dzień](regiony/route66-2-campus-day.png) · [Noc](regiony/route66-2-campus-night.png) |
| Industrial Harbor | 8 | [Dzień](regiony/harbor-2-campus-day.png) · [Noc](regiony/harbor-2-campus-night.png) |
| Luxury City | 7 | [Dzień](regiony/luxury-2-campus-day.png) · [Noc](regiony/luxury-2-campus-night.png) |
| Japan Highway | 7 | [Dzień](regiony/japan-2-campus-day.png) · [Noc](regiony/japan-2-campus-night.png) |
| Northern Wilderness | 7 | [Dzień](regiony/wilderness-2-campus-day.png) · [Noc](regiony/wilderness-2-campus-night.png) |

## Sprawdzone

Godot 4.7.2, GL Compatibility, Linux, wyświetlacz Xvfb i Mesa llvmpipe. Testy korzystają z odrębnych ścieżek zapisów. Zestawy okienkowe używają renderera i zdarzeń wejścia. Marginesy telefonu są symulowane.

| Zakres | Wynik |
| --- | --- |
| Import projektu i 26 podstawowych przebiegów Godota z README | Import zakończony, [26/26 zestawów](readme-tests.txt), w tym obie symulacje kampanii |
| Backend Play | 15/15 testów jednostkowych |
| Zasoby i lokalizacja | 4180/4180 kontroli, 931 kluczy PL/EN, 719 misji, kontrola dostarczonych ikon 9/9 |
| Jakość i układ | 15/15 przy 486 × 864, 432 × 960 i 780 × 1040 z marginesami |
| Dotyk, gesty i budowa | 72/72 w oknie, również przeciąganie list, pinch, jeden zakup przy emulacji myszy i wybór sklepu za wiatą |
| Przebieg prezentacji | 82/82 w oknie, w tym 30 zrzutów, telefon, tablet pionowo i poziomo, wycięcie, misje, zatrudnianie i powrót offline |
| Sklep, reklamy i zakupy | 72/72 w oknie, testowi dostawcy, obsługa niedostępności i anulowania |
| Nowy scenariusz stacji | 26/26 bez renderowania i 47/47 w oknie z 21 zrzutami. Tankowanie, zmiana oświetlenia, rozwijanie karty, pominięcie samouczka, PL/EN, poziomy 1–5, 14, 15, 25 i 100, brak środków, dwie płatności, +10, MAX, atlas i restart |
| Podróż po świecie | 409/409. Sprawdzono nazwy PL/EN, pliki definicji, identyfikatory, otwarcie i wybór usług z 84 wpisów BIZNESY.csv, spójność ruchu i powrót do north |
| Kopia starszego zapisu | Syntetyczny profil 1.0.0-beta.2 z Northern Wilderness jako aktywną lokalizacją. 5/5 po wczytaniu, zapisie i ponownym odczycie. Porównano migawki 12 regionów, floty, premii, postępu i księgi |
| Krótki test ciągły | 23/23, 90 sekund, 9 zmian regionu, 2 ponowne uruchomienia sceny, 11 obsłużonych klientów |

Przebiegi wykonano podczas prac na gałęzi. Po ostatnich poprawkach powtórzono import, kontrolę zapisu, dotyk w oknie, test stacji, odbiór graficzny, audyt zasobów, testy wydajności i wybrane regresje. Zestawy sklepu, układu i prezentacji były uruchomione przed ostatnimi korektami ikon i kadru. Test pierwszego wyboru sklepu w oknie początkowo trafiał w obszar wiaty. Po zmianie kadru i sprawdzeniu przecięcia z bryłą przy niejednoznacznym trafieniu przeszedł bez zmiany punktu w teście. Przy zamykaniu testu po restarcie poprzednio pojawiały się dwa komunikaty o teksturach. Ostatnie przebiegi po odczekaniu na gotowość sceny zakończyły się bez nich.

## Płynność

Osobne 60 s ruchu w każdej wersji po rozgrzaniu sceny, 360 × 640, profil średni, dzień, bezchmurnie, poziom 25. Kamera ma ten sam środek (0, 0.6, −0.9), wektor (15.3, 34.7, 31.5) i szerokość 22.6. Odstępy między zakończeniami renderowania są mierzone zegarem monotonicznym. Pamięć to monitor Godota MEMORY_STATIC na końcu próby. Wywołania rysowania dotyczą widocznego przebiegu głównego viewportu.

| Miara | [Przed](przed/benchmark.json) | [Po](po/benchmark.json) |
| --- | ---: | ---: |
| Mediana FPS | 8,33 | 9,3 |
| p95 czasu klatki w ms | 237,69 | 192,31 |
| Pamięć statyczna w MiB | 90,45 | 92,52 |
| Mediana wywołań rysowania | 422 | 479 |
| Klatki | 454 | 513 |

Pojedyncza próba na programowym rendererze CPU w chmurze jest podatna na wahania obciążenia. Nie potwierdza celów 30 i 60 FPS na telefonie. Dodatkowo wykonano [12 krótkich prób profilu niskiego](niska-jakosc.json) po 12 klatek, 486 × 864. Część pokrywała się z innymi testami, więc służą kontroli renderowania, bez porównywania szybkości regionów.

## Różnice względem 22 wzorców

- Na starcie zachowano znak skrzydeł, łuk, pomarańczową pompę, żółte auto i układ głównych akcji. Modele mają prostsze twarze i bryły. Kierowca stoi przy samochodzie. Brakuje postaci wychylonej z okna oraz malarskiej szczegółowości kioskowej zabudowy.
- Kształty dróg, stanowiska, wejścia, miejsca świadczenia usług i system ruchu pozostały podporządkowane grze. Panorama ma inny układ niż ilustracja. Roślinność, odbicia w wodzie, nocna poświata i cienie są uproszczone.
- Regionalne dachy, szyldy i dekoracje uzupełniają istniejące budynki. Nie wykonano od podstaw 84 nowych brył. Część modeli aut, portretów, wnętrz i fasad pozostaje wspólna. W oddaleniu nie wszystkie usługi są równie rozpoznawalne.
- Atlas korzysta z miniatur 3D i kontrolek Godota. Proporcje, liternictwo, liczba przycisków i ułożenie kart odbiegają od makiet. Katalog ma cztery filtry. Ekonomia rozstrzyga o cenach, stanie usług i odblokowaniach. Z dostarczonego atlasu wykorzystano dziewięć ikon. Makiet nie włączono do gry.

## Niewykonane i ograniczenia

Brak fizycznego Androida i kompletu Android Build Tools. Nie sprawdzono instalacji aktualizacji na telefonie, dotyku mierzonego w dp, sprzętowego GPU, spadków termicznych ani natywnych dostawców reklam i zakupów. Nie wykonano dwugodzinnej próby, wszystkich historycznych nagrań przykładowych z README, oddzielnej ręcznej inspekcji każdego skrajnego kąta kamery ani nowej paczki sklepowej. Test kopii zapisu dotyczy danych wygenerowanych na bazowym kodzie. Nie używano prywatnych danych gracza.

## Historia zmian

| Etap | Commit | Zakres |
| --- | --- | --- |
| 1 | `b96d4ab` | Kadrowanie i powtarzalne porównania |
| 2 | `80c93eb` | Modele wiat i pomp |
| 3 | `f84b711` | Otoczenie, rozpoznawalność usług i obsługa |
| 4 | `9a95337` | HUD, atlas ikon, karta i nawigacja |
| 5 | `b4dbaa4` | Światło, zoom i ograniczony ruch |
| 6 | `89ad6b4` | Panele, rozbudowa i zespół |
| 7 | `d32dc06` | Sklep, nagrody i powrót do gry |
| 8 | `c9aa744` | Wybrane pojazdy, postacie, wnętrza i minigry |
| 9 | `f427061` | Atlas świata i pozostałe regiony |
| 10 | `git log -1 --format=%h -- screenshots/northpoint/README.md` | Korekty odbiorowe, zapis, pomiary, zrzuty i nagrania |

## Odtworzenie

Uruchom w katalogu projektu. Zmienna HBT wskazuje rozpakowany katalog z BIZNESY.csv. Przed porównaniem starszego zapisu uruchom ten sam skrypt z opcją `--baseline` na kodzie `5a5108e`, kierując go do nowego katalogu poza projektem. Następnie odczytaj ten katalog bez opcji `--baseline` na gałęzi graficznej. Aby uzyskać serię bazową, użyj tego samego scenariusza okienkowego na kodzie bazowym. Dla każdej serii wybierz oddzielny katalog wynikowy.

```sh
out="$(mktemp -d)"
godot --headless --editor --import --path . --quit
godot --path . --script tests/northpoint_window.gd -- --capture-dir="$out/po" --bench
godot --path . --fixed-fps 9 --script tests/northpoint_acceptance.gd -- --capture-dir="$out/ekrany"
godot --path . --script tests/northpoint_regions.gd -- --manifest="$HBT/BIZNESY.csv" --capture-dir="$out/regiony"
godot --path . --script tests/performance_window.gd -- --districts=12 --qualities=1 --frames=12 --no-panorama --report="$out/niska-jakosc.json"
godot --path . --write-movie "$out/start.avi" --fixed-fps 20 --script tests/premium_graphics_recording.gd -- --first-sale
godot --path . --write-movie "$out/po.avi" --fixed-fps 24 --script tests/premium_graphics_recording.gd
godot --headless --path . --script tests/northpoint_save.gd -- --fixture-dir="$FIXTURE"
```
