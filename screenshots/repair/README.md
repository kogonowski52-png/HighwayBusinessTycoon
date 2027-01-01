# Stacja Północ · MILE 17 GARAGE i REDLINE TYRES

[Film z warsztatu](workshop.mp4) · [Film z wulkanizacji](tires.mp4) · [Testy](testy.txt) · [Pomiary](profil/wyniki.csv) · [Klatki](profil/klatki.csv) · [Sumy SHA-256](sha256.txt)

## Ten sam kadr z otwartą kartą

| Etap 17 | Etap 18 |
| --- | --- |
| [![Warsztat przed](przed/workshop-service.png)](przedHD/workshop-service.png) | [![Warsztat po](po/workshop-service.png)](poHD/workshop-service.png) |
| [![Opony przed](przed/tires-service.png)](przedHD/tires-service.png) | [![Opony po](po/tires-service.png)](poHD/tires-service.png) |

Kliknięcie zdjęcia otwiera render 1080 × 1920. Coast jest w 71,3% wizyty od rozpoczęcia pracy, Sprint w 47,1% z uwzględnieniem dojścia. Oba auta zachowują orientację i wymiary z gry. Przy REDLINE TYRES wybrano koło bliżej wjazdu po stronie mechanika.

| Wynik diagnostyki | Klucz przy feldze | Odsłonięta piasta |
|---|---|---|
| [![Tester](po/workshop-close.png)](poHD/workshop-close.png) | [![Nasadka](po/tires-close.png)](poHD/tires-close.png) | [![Piasta](po/tires-hub-close.png)](poHD/tires-hub-close.png) |

## Kamera gracza

| Lokal | Przed | Po | Praca równoległa i wyjazd |
|---|---|---|---|
| Warsztat 1 | [Karta i plac](przed/workshop-player.png) | [Karta i plac](po/workshop-player.png) | [Wjazd](po/workshop-arrival.png) · [Opuszczanie](po/workshop-lower.png) · [Cofanie](po/workshop-reverse.png) |
| Warsztat 17 | [Dwa auta](przedD/workshop-double-player.png) | [Dwa auta](poD/workshop-double-player.png) | [Pierwszy odjeżdża](po/workshop-split.png) |
| Wulkanizacja 1 | [Karta i plac](przed/tires-player.png) | [Karta i plac](po/tires-player.png) | [Wjazd](po/tires-arrival.png) · [Dokręcanie](po/tires-tighten.png) · [Cofanie](po/tires-reverse.png) |
| Wulkanizacja 21 | [Dwa auta](przedD/tires-double-player.png) | [Dwa auta](poD/tires-double-player.png) | [Pierwszy klient wraca do auta](po/tires-split.png) |

| Dwa podnośniki | Dwie wymiany | Panorama po zakupie |
|---|---|---|
| [![Dwa auta](poD/workshop-double.png)](przedD/workshop-double.png) | [![Dwie wymiany](poD/tires-double.png)](przedD/tires-double.png) | [![Plac](po/wide.png)](poHD/wide.png) |

Pierwsze dwa zdjęcia prowadzą do wcześniejszego wyglądu z tą samą kamerą. [Panorama przed](przedHD/wide.png) · [Motel 3/3](po/motel-full.png) · [Deszcz](po/workshop-rain.png) · [Zmierzch](po/tires-evening.png) · [Noc](po/tires-night.png) · [Oszczędzanie energii i język angielski](po/tires-reduced.png).

### Co zmieniono

- Po zakupie nad kremową fasadą warsztatu pojawia się srebrny klucz. Trzy dawne słupki przy bramie z modelu `terrace` zastępuje nowa rama. Wewnątrz są szafka i podświetlana tablica. Na drugim budynku widać koralowe wykończenie, granatową markizę i oponę z przestrzennym bieżnikiem. Pod markizą stoją regał i kompresor.
- Brama reaguje na główne stanowisko od dojazdu do zwolnienia przejazdu. Podnoszenie zaczyna się po zatrzymaniu i podjęciu pracy. Wysokości podnoszenia wynoszą 0,71 i 0,385 jednostki nad odpowiednią nawierzchnią. Przed odjazdem auto wraca na ziemię. Na czas diagnozy nie ma iskier.
- Lewarek podnosi auto o 0,177 jednostki. Transformacja wybranej instancji MultiMesh uwzględnia rzeczywistą oś, obrót i promień. Podczas wymiany pojedyncza instancja ma zerową skalę również po aktualizacji obrotu. Koła trzymane przez mechanika używają tej samej siatki co auto. Piasta jest widoczna między zdjęciem i osadzeniem koła. Po anulowaniu, zakończeniu i powrocie do puli auto odzyskuje koła i kontakt z podłożem.
- Widok jest przypisany do numeru wizyty, usługi i stanowiska. Czas na pracę zapamiętywany jest w chwili przyjęcia zlecenia. Po odliczeniu dojścia poza wynika z postępu `WORKING`. Zmiana kamery nie inicjuje następnego cyklu. Postać ręczna lub pracownik korzysta z istniejącego szkieletu. W trybie ograniczonego ruchu mechanik przyjmuje kolejne stałe pozy. Przy wulkanizacji różnią się wizualne miejsca oczekiwania klientów. Trasy pieszych i pojazdów w symulacji pozostały te same.
- Ceny otwarcia to 1750 zł po myjni 2 i reputacji 31 oraz 2720 zł po warsztacie 3 i reputacji 53. Drugie stanowiska wymagają poziomów 17 i 21. Czasy bazowe to 7,5 i 6,3 s, minima w danych to 3,25 i 2,75 s przed premiami. W obu przypadkach pozostają rola `mechanic` i zadanie `repair`. Za wypłatę odpowiada wyłącznie rozliczenie gry.

### Różnice względem makiet

Zachowano staw, drogi, sąsiednie biznesy, HUD i istniejącą flotę. Koralowy Coast ma inne nadwozie niż czerwony samochód na ilustracji. Sprint wjeżdża przodem w stronę budynku. Położenie osi i dojście od strony placu przesądzają o wyborze tylnego koła. Postaci mają proporcje z gry. Oświetlenie, odbicia w szybach, drobne elementy kwiatów i otoczenie są prostsze niż na wzorcach. Rolety, rekwizyty i praca dłoni są animowane w silniku. Analiza chwytów dotyczy próbkowanych punktów szkieletu, a nie fizycznej symulacji palców.

Przy niskim ręcznym ustawieniu kamery auta, świerki i sąsiednia myjnia częściowo zasłaniają pierwszy plan. Po wyborze rozbudowanego lokalu kamera domyślna patrzy wyżej. W zbliżeniu warsztatu lokalnie chowane są latarnia i fragment przewodów. Po oddaleniu wracają. Wzorce są wyłącznie w porównaniach dostarczonych użytkownikowi poza projektem.

## Warunki i dowody

Zrzuty pochodzą bezpośrednio z bufora widoku Godota 4.7.2. Test kontroluje stan konta, zakupy i przyjazd. Losowy ruch jest wyłączony. Wybór stanowisk, ruch, przejścia stanów, czas i rachunki obsługuje gra. Ziarno 68427. Pliki `views.json` zawierają transformację, szerokość kamery, wymiary, poziomy, jakość, pogodę, światło, język, zegar, stan portfela i wizyty. Każdy rekord `active` opisuje kolejno usługę, stanowisko, numer, model, lakier, fazę, postęp, położenie, przebytą drogę pieszą, zapłatę, obrót, czas całkowity i pozostały.

| Serie | Liczba par | Ustawienia |
|---|---|---|
| [Przed](przed/views.json) · [Po](po/views.json) | 34 | 540 × 960, profil 1, skala 0,88. Warianty EN z ograniczonym ruchem mają 540 × 1200, profil 0 i skalę 0,74. |
| [Przed HD](przedHD/views.json) · [Po HD](poHD/views.json) | 10 | 1080 × 1920, profil 2, skala 1,0 |
| [Przed 2/2](przedD/views.json) · [Po 2/2](poD/views.json) | 4 | 540 × 960, profil 1. Starty dzieli 0,7 s. W serii standardowej 0,5 s. |

42 pary mają zgodną kamerę. W sześciu parach `*-player` użyto docelowego ustawienia kamery gracza w danej wersji. Na poziomie 1 szerokość widoku warsztatu zmienia się z 22,6 do 10,25, a wulkanizacji z 17,2 do 9,84. Przy dwóch stanowiskach wynosi odpowiednio 10,96 i 10,16. Zdjęcia `*-full` zachowują niższy kąt kontrolny. Zbliżenia 4,2 i 3,84 służą inspekcji dłoni.

### Nagrania i płatności

Godot Movie Maker rejestruje po jednym kroku gry na klatkę. Nagrania mają 24 kl./s, natywne 486 × 864 i nie zawierają dźwięku. Po dojeździe do placu skrypt podąża kamerą za autem, ustawia widok biznesu, dotyka przycisku HUD i pokazuje narzędzia z bliska. Każdy film biegnie bez cięcia aż do opuszczenia placu. Pominięto pięć technicznych klatek kończenia procesu po ostatnim wpisie wizyty. Czas odtwarzania jest niezależny od szybkości renderowania.

| Lokal | Klatki | Czas | Zdarzenia |
|---|---|---|---|
| Warsztat | 289 | 12,04 s | [CSV](film/workshop/frames.csv) · [Godot i ffprobe](film/workshop/run.txt) |
| Wulkanizacja | 318 | 13,25 s | [CSV](film/tires/frames.csv) · [Godot i ffprobe](film/tires/run.txt) |

W kolumnie `gesture` wartość 2 oznacza widoczny znak na testerze albo zdjęte koło. Każdy film zawiera jedno użycie `serve`, jedno przejście do `paid` i jednego obsłużonego klienta. [Dziennik ujęć A](przed/ledger.json) i [B](po/ledger.json) są identyczne. Dodatkowy test rejestruje sygnały rozpoczęcia, płatności i ostatecznego usunięcia wizyty co do kroku 50 ms.

## Testy

[Pełny dziennik](testy.txt) · [Kontakty i osie](contacts.csv) · [Zdarzenia A](ledgerA/events.csv) · [Zdarzenia B](ledgerB/events.csv)

- Naprawy 484/484. Poziomy 0/1/16/17 i 0/1/20/21, wielokrotny dotyk, zatrudnienie w trakcie, trening, pauza, ulepszenie, oddalenie i powrót, przerwanie przy zdjętym kole, wznowienie zapisu oraz przejście na pustynię i z powrotem. Przy odstępach startu 1,74 i 3,09 s pierwsze auto wyjeżdża w trakcie pracy na drugim stanowisku. Brak porzuconych wizyt i awaryjnych odblokowań w teście napraw.
- Niezależna próba geometrii obejmuje 22 modele osobowe, obie usługi i 21 chwil od 0 do 100% czasu. Wymuszono graniczny czas 0,65 s wyłącznie dla tej próby pozy. Największa odległość środka dłoni od celu w próbkach wyniosła 0,00564 jednostki. Kolumna `socket_gap` ma znaczenie przy założonym kluczu.
- Parking i myjnia 183/183. JUNIPER i motel 174/174. Wspólny dojazd do motelu i warsztatu oraz szybkie gesty 17/17. Panorama i dotyk 151/151. Zapis beta.2 5/5. Pierwsza zmiana doszła do etapu 16 w klatce 902.
- Blender 4.3.2 zgłasza brak opcjonalnej biblioteki Draco. Eksport 20 standardowych GLB i import w Godocie zakończyły się poprawnie. Xvfb zgłasza brak możliwości zmiany V-Sync. W bazie 17 przy zamknięciu menu po 60 klatkach wystąpił komunikat ObjectDB o pozostającym zasobie `music_menu.ogg`. Ta sama próba na etapie 18 nie zgłosiła błędu. Nie zmieniano muzyki ani kodu menu.

Osobne próby zdarzeń zaliczyły po 85/85 sprawdzeń. Dla każdej z dziesięciu wizyt w pliku CSV występują dokładnie jedno rozpoczęcie, jedno rozliczenie i jedno zwolnienie. Pliki dla obu wersji są zgodne bajt po bajcie. Porównanie obejmuje obsługę ręczną, drugie stanowisko, zatrudnienie w trakcie, 10 szkoleń i poziom 32, na którym osiągane są minima z danych. Po szkoleniu sama praca przed doliczeniem przygotowania zajmuje w tym profilu 1,837 s i 1,555 s.

## Wydajność

Godot 4.7.2, Xvfb, GL Compatibility, Mesa 25.0.7, llvmpipe LLVM 19.1.7, procesor EPYC 9V74, limit czterech rdzeni. Osobne procesy, profil 1, rozdzielczość 540 × 960 i skala 3D 0,88. Tryb A oznacza etap 17, B etap 18. W każdej serii kolejność była AB, BA, AB, BA. Osobna para m1A i m1B obejmuje ruch przy kroku symulacji 1/24 s na renderowaną klatkę.

Pomiary obejmują 10 klatek rozgrzewki i 40 odstępów między kolejnymi sygnałami `frame_post_draw`. W trybie zatrzymanym nie tyka zegar rozgrywki. W ruchu wszystkie 50 klatek, włącznie z rozgrzewką, wykonuje pełny krok gry. p95 jest 38. czasem po posortowaniu 40 wartości. Liczba rysowań to wynik środkowy licznika widocznego widoku, MiB to `Performance.MEMORY_STATIC` na końcu próby. Tabela zbiorcza podaje mediany prób. Wartość dodatnia zmiany p95 oznacza dłuższe oczekiwanie na klatkę.

### Kontrola poprzedniego etapu

Dla historycznej kamery o szerokości 38,435 powtórzono próbę w osobnych katalogach na [etapie 17](profil/control17/benchmark.json) i [etapie 16](profil/control16/benchmark.json) z commitu `2437e31`. Wstępne odczyty odrzucono, ponieważ kamera nie zatrzymała się na wybranym kadrze. Po ponownym ustawieniu po `settle()` metadane widoku i transformacja zgadzały się z archiwalnym ujęciem. Wynik 16 → 17 wyniósł 468,638 → 426,800 ms, 569 → 523 rysowania i 93,53 → 93,72 MiB. Ta pojedyncza para dała inny kierunek zmiany niż [trzy wcześniejsze pary](../hospitality/profil/wyniki.csv). W głównym porównaniu 17 → 18 panorama ma szerokość 53, aby pomieścić obie reklamy.

### Próba uproszczeń

W [pierwszej serii](profil/pierwsza/table.md) mediana p95 dla wulkanizacji wzrosła z 244,043 do 337,466 ms, a czas był dłuższy w trzech z czterech par. Sprawdzono osobno wnętrza, postaci, cienie kierunkowe oraz koszt wykonywania animacji. Fasady i dachy pozostały na miejscu. Po każdej zmianie przywracano pełny widok. Każdy wariant ma jedną próbę. Ostatnia kolumna dotyczy wyłącznie czasu CPU dwóch aktywnych napraw przy zatrzymanym zegarze, 10 rozgrzewek i 200 pomiarów bez rysowania.

| Widok | Całość p95 [ms] | Bez wyposażenia | Bez postaci załogi i gości | Bez cieni słońca | CPU animacji p95 [ms] |
|---|---|---|---|---|---|
| Warsztat | 468,132 | 290,997 | 484,348 | 374,301 | 0,158 |
| Wulkanizacja | 244,056 | 287,746 | 262,516 | 165,229 | 0,158 |

[Surowe pomiary wariantów](profil/warstwy/benchmark.json). Najniższy czas wulkanizacji wystąpił w próbie bez cieni. Czasy po ukryciu aktorów były czasem wyższe, więc różnicy tych pojedynczych odczytów nie można utożsamiać z kosztem samej warstwy.

Zachowano kierunkowe cienie budynków, pojazdów, podnośników i postaci. Wyposażenie pod dachem korzysta z wypieczonego cieniowania kontaktowego. Małe elementy pod błotnikiem pomijają dodatkowy przebieg cieni. W ośmiu modelach połączono nieprzezroczyste powierzchnie bez zmiany liczby trójkątów. Współczynnik połysku przeniesiono do kanału UV. W panoramie pomijane są wnętrza i drobne narzędzia. Utworzenie rekwizytów i wybór osi odłożono do pierwszej widocznej klatki auta. Dodatkowe 44 kontrole obejmują rozpoczęcie pracy poza kadrem.

### Wyniki końcowe

Panorama +40,6%, Warsztat 2/2 −1,4%, Wulkanizacja 2/2 −6,3%, Motel 3/3 +1,9%. W programowym rendererze rozrzut jest duży. Wyniki w ruchu pochodzą z jednej pary, więc pokazują koszt konkretnego przebiegu. Tempo Movie Maker i dane z llvmpipe nie określają płynności gry na Androidzie. Do etapu nie wykonywano kompilacji ani pomiarów na telefonie.

### Zatrzymana scena

| Widok | Etap | p95 prób [ms] | Mediana p95 [ms] | Min–maks p95 [ms] | Rysowania | MiB | Zmiana p95 |
|---|---|---|---|---|---|---|---|
| Panorama | 17 | 296,174 / 408,277 / 303,294 / 319,533 | 311,413 | 296,174–408,277 | 587 | 91,12 | — |
| Panorama | 18 | 337,670 / 374,573 / 532,045 / 500,816 | 437,694 | 337,670–532,045 | 585 | 91,46 | +40,6% |
| Warsztat 2/2 | 17 | 469,389 / 305,927 / 383,405 / 459,138 | 421,271 | 305,927–469,389 | 342 | 87,60 | — |
| Warsztat 2/2 | 18 | 336,692 / 456,700 / 426,133 / 404,458 | 415,296 | 336,692–456,700 | 331 | 87,88 | -1,4% |
| Wulkanizacja 2/2 | 17 | 318,625 / 241,150 / 339,724 / 363,186 | 329,174 | 241,150–363,186 | 196 | 90,67 | — |
| Wulkanizacja 2/2 | 18 | 256,018 / 240,128 / 467,337 / 361,177 | 308,597 | 240,128–467,337 | 193 | 91,02 | -6,3% |
| Motel 3/3 | 17 | 262,917 / 241,294 / 366,015 / 397,094 | 314,466 | 241,294–397,094 | 321 | 91,15 | — |
| Motel 3/3 | 18 | 301,406 / 299,854 / 682,964 / 339,187 | 320,297 | 299,854–682,964 | 321 | 91,48 | +1,9% |

### Ruch

| Widok | Etap | p95 prób [ms] | Rysowania | MiB | Zmiana p95 |
|---|---|---|---|---|---|
| Panorama | 17 | 366,139 | 586 | 91,00 | — |
| Panorama | 18 | 358,956 | 584 | 91,34 | -2,0% |
| Warsztat 2/2 | 17 | 334,837 | 342 | 87,68 | — |
| Warsztat 2/2 | 18 | 486,819 | 331 | 87,95 | +45,4% |
| Wulkanizacja 2/2 | 17 | 187,857 | 197 | 90,72 | — |
| Wulkanizacja 2/2 | 18 | 282,441 | 194 | 91,05 | +50,3% |
| Motel 3/3 | 17 | 378,559 | 325 | 91,10 | — |
| Motel 3/3 | 18 | 365,675 | 325 | 91,42 | -3,4% |

### Dodatkowa kontrola panoramy

Po pełnej serii ponownie sprawdzono statyczną panoramę. Wnętrza są już pomijane na tym dystansie, a liczba czynnych napraw wynosi 0. Przy zachowanych bryłach budynków odczytano 642,461 ms w komplecie, 583,907 ms po ukryciu aktorów załogi i gości oraz 324,651 ms bez cieni kierunkowych. To próby diagnostyczne. W grze zachowano postaci i cienie.

W [dwóch osobnych parach AB, BA](profil/panorama/wyniki.csv) z opcją `--bench --wide-only` pominięto oczekiwanie na 50 klatek dla każdego z wcześniejszych widoków. Zachowano scenariusz, metadane widoków, ruch symulacji i dzienniki głównych prób. p95 dla etapu 17 wyniosło 528,121 i 783,032 ms, a dla etapu 18 wyniosło 700,657 i 506,833 ms. Zmiana mediany wynosi -7,9%. Wyniki kontrolne podajemy osobno, bez włączania do czterech głównych par. Stabilność kosztu panoramy wymaga dalszej weryfikacji na urządzeniu.

## Odtwarzanie

Użyj oddzielnego katalogu HOME do testów i działającego wyświetlacza X11 dla skryptów okienkowych. W poleceniach `$BASE` to osobna, zaimportowana kopia etapu 17 z commitu `3de389e`. Sceny w obu kopiach muszą mieć własne katalogi `.godot`. Przebudowa modeli jest opcjonalna. Gotowe GLB są w repozytorium.

```bash
blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- repair
godot --headless --editor --import --path . --quit
export HOME="$(mktemp -d)"
export LIBGL_ALWAYS_SOFTWARE=1
out="$(mktemp -d)"
for suite in northpoint_repair_checks northpoint_services_checks northpoint_hospitality_checks northpoint_hospitality_edge northpoint_overview_input; do
  godot --audio-driver Dummy --fixed-fps 24 --disable-render-loop --path . \
    --script "tests/$suite.gd" -- --customer --views --capture-dir="$out/$suite"
done
for version in A B; do
  project="$PWD"
  if [ "$version" = A ]; then project="$BASE"; fi
  for suite in northpoint_repair northpoint_repair_pair northpoint_repair_ledger; do
    godot --audio-driver Dummy --fixed-fps 24 --disable-render-loop --path "$project" \
      --script "$PWD/tests/$suite.gd" -- --customer --capture-dir="$out/$suite-$version"
  done
  godot --audio-driver Dummy --fixed-fps 24 --disable-render-loop --path "$project" \
    --script "$PWD/tests/northpoint_repair.gd" -- --customer --capture-dir="$out/hd-$version" --high --detail
done
cmp "$out/northpoint_repair_ledger-A/events.csv" "$out/northpoint_repair_ledger-B/events.csv"
for run in 1A 1B 2B 2A 3A 3B 4B 4A m1A m1B; do
  project="$PWD"
  case "$run" in *A) project="$BASE" ;; esac
  motion=""
  case "$run" in m*) motion="--motion" ;; esac
  godot --audio-driver Dummy --fixed-fps 24 --path "$project" \
    --script "$PWD/tests/northpoint_repair.gd" -- --customer --capture-dir="$out/$run" --bench $motion
done
godot --audio-driver Dummy --fixed-fps 24 --path . \
  --script tests/northpoint_repair_layers.gd -- --customer --capture-dir="$out/layers" --bench --tires-full --workshop-full
for id in workshop tires; do
  godot --path . --resolution 540x960 --fixed-fps 24 --write-movie "$out/$id.avi" \
    --script tests/northpoint_repair_movie.gd -- --customer "--$id" --capture-dir="$out/$id"
  n=$(($(wc -l < "$out/$id/frames.csv")-1))
  ffmpeg -i "$out/$id.avi" -an -frames:v "$n" -c:v libx264 -pix_fmt yuv420p -crf 15 -movflags +faststart "$out/$id.mp4"
done
```

Skrypty testowe korzystają z odrębnych plików zapisów. Do zgodności beta.2 służy `tests/northpoint_save.gd` z argumentem `--fixture-dir` wskazującym archiwalną kampanię. Weryfikacja obejmuje także [zestaw projektu](../../README.md).
