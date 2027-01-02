# Raport testów

## Android 1.0.0-beta.3 · weryfikacja 10003

- Godot 4.7.2, import zakończony. Wszystkie 26 zestawów Godota z README i 15 testów zaplecza przeszło pomyślnie. Zapis syntetyczny utworzony przed zmianą wersji na bazie etapu 18 przeszedł kontrolę odczytu, zapisu i ponownego odczytu w 12 regionach (5/5).
- Warsztat i wulkanizacja 484/484, parking i myjnia 183/183, restauracja i motel 174/174, przypadki graniczne 17/17, panorama i dotyk 151/151. Zestawy wymagające okna uruchomiono w Xvfb na llvmpipe.
- Wywołania w katalogu projektu przy skonfigurowanym JDK 21, SDK 36, Gradle 8.13, szablonie Android 4.7.2 oraz bundletool 1.18.2

```bash
bundle="$PWD/builds/HighwayBusinessTycoon-1.0.0-beta.3-unsigned.aab"
tools/android/build-monetization.sh play-unsigned "$bundle"
tools/android/verify-play-bundle.sh "$bundle" unsigned
```

- ZIP i bundletool validate zakończone powodzeniem. Manifest release, ARM64, min SDK 24, target SDK 36, PAGE_ALIGNMENT_16K i oba ELF z wyrównaniem 16 KiB. Archiwum zawiera modele napraw i skrypt repair_visit. AAB ma 120 056 386 B i SHA-256 `0a3f28f61af8975acc3a0d81fe3fdad6bd2231ef4cfd354ce021c9bfb2fc2fde` przed podpisaniem.
- Szablon zgłasza ostrzeżenie o compileSdk 36 przy AGP 8.6.1 i pakuje biblioteki natywne bez dodatkowego usuwania symboli. Brak podłączonego urządzenia ADB. Do sprawdzenia pozostają podpis upload, aktualizacja przez Play, wydajność i zachowanie na telefonie. Profil testowy ma wyłączone zakupy i testowe identyfikatory reklam.

## Etap 18 · warsztat i wulkanizacja Stacji Północ

[Porównania i filmy](screenshots/repair/README.md) · [Dziennik](screenshots/repair/testy.txt) · [Zdarzenia 17](screenshots/repair/ledgerA/events.csv) · [Zdarzenia 18](screenshots/repair/ledgerB/events.csv) · [Próby](screenshots/repair/profil/wyniki.csv)

- Import w Godocie 4.7.2 przeszedł bez błędów. Zaliczone 26/26 poleceń Godota z README, 15/15 testów Python, 6/6 dodatkowych zestawów, zgodność beta.2 5/5. Pierwsza zmiana doszła do etapu 16 w klatce 902.
- Naprawy 484/484. Przetestowano obie usługi na 22 modelach, anulowanie ze zdjętym kołem, tę samą instancję pojazdu z puli, dwa stanowiska, pracownika i przerwanie przy zmianie regionu. Osobny test zdarzeń 85/85 po każdej stronie dał identyczne czasy i rozliczenia dziesięciu klientów. Każdy miał dokładnie jeden rachunek.
- Parking i myjnia 183/183. JUNIPER i motel 174/174. Wspólna droga i szybkie gesty 17/17. Panorama i dotyk 151/151. Zapisano 48 par zrzutów i 607 klatek dwóch wizyt z HUD.
- Po pomiarze wnętrz, postaci, cieni i animacji połączono powierzchnie narzędzi, ograniczono zbędne przebiegi cieni i powtórzono serię czterech par oraz próbę w ruchu. Mediany p95 dla sceny zatrzymanej na llvmpipe, w ms, etap 17 → 18. Panorama 311,413 → 437,694, warsztat 421,271 → 415,296, wulkanizacja 329,174 → 308,597, motel 314,466 → 320,297. Duży rozrzut. Brak pomiaru na Androidzie.
- Brak opcjonalnego Draco w Blenderze i ostrzeżenie o V-Sync w Xvfb. Przy wyjściu po 60 klatkach baza 17 zgłosiła pozostający zasób muzyki menu. W powtórce na etapie 18 komunikat się nie pojawił. Kod menu i plik dźwiękowy są bez zmian.

## Etap 17 · restauracja i motel w Stacji Północ

[Porównania i filmy](screenshots/hospitality/README.md) · [Dziennik kontroli](screenshots/hospitality/testy.txt) · [Dane z trzech par](screenshots/hospitality/profil/wyniki.csv)

- Import w Godocie 4.7.2 zakończył się bez błędów. W pierwszej serii z README zaliczono 25 z 26 poleceń Godota. Test kariery wykrył brak informacji o zadaniu przy proceduralnej animacji pracownika. Po przywróceniu identyfikatora bieżącego zadania ponowny przebieg `career_window` zaliczył 46/46 i wszystkie 26 zestawów ma wynik pozytywny. Zaliczone także 6 dodatkowych zestawów bez okna, 15 testów zaplecza i 5 kontroli zapisu beta.2.
- Pełna pierwsza zmiana doszła do etapu 16 samouczka w klatce 1606. Z oknem zaliczono 153/153 kontrole pierwszej zmiany, 183/183 parkingu i myjni, 149/149 gestów panoramy, 23/23 ujęcia i kontrole panoramy, 65/65 prób dotyku oraz 33/33 testy akceptacyjne Stacji Północ.
- Restauracja i motel zaliczyły 174/174 kontrole obsługi i 17/17 prób dodatkowych. Pierwsze ustawienie klientów motelu pozostawiało około 0,21 m między środkiem dłoni a kluczem. Po korekcie największa zmierzona przy wejściu w fazę wspólnego chwytu odległość wyniosła 0,124 m. W restauracji największa odległość środka dłoni od punktu chwytu wyniosła 0,085 m. To miary punktów szkieletu, a nie odległości między powierzchniami modeli. Równoległy przejazd do warsztatu i motelu korzystał z oryginalnej blokady drogi. Pomiar powtórzono po dostosowaniu testu do zajętego wjazdu.
- Sprawdzono język polski i angielski, ekrany 9 na 16 i 9 na 20, dzień, deszcz, zmierzch, noc, ograniczony ruch i powrót z panoramy. Profile oraz dzienniki pracy są w galerii. W 34 parach zrzutów stan symulacji jest zgodny. Domyślna kamera zmieniła się celowo, w pozostałych 30 parach odpowiadają sobie także kamery.
- Podczas równoległego uruchamiania prób sterownik GLES3 zgłosił błąd odczytu pamięci podręcznej shadera. Osobny przebieg z nowym katalogiem użytkownika zakończył się wynikiem 153/153 bez tego błędu. Eksporter Blendera zgłosił niedostępność opcjonalnej biblioteki Draco. Modele GLB wyeksportowano bez kompresji Draco.
- Przy `--quit-after 60` z `--audio-driver Dummy` sprawdzono oddzielnie znane ostrzeżenie Ogg z poprzedniego etapu. Tym razem nie wystąpiło ani w bazie, ani w etapie 17. Obie wersje zgłosiły niedostępność VSync w Xvfb. Muzyka menu pozostała bez zmian.

### Pomiar zatrzymanej sceny

Poniżej p95 w ms, mediana wywołań rysowania i pamięć statyczna w MiB. Profil 1, 540 × 960, skala 0,88, 10 klatek rozgrzewki, 40 próbek, Mesa llvmpipe. [Osobne pomiary w ruchu i z wyłączeniem fasad lub postaci](screenshots/hospitality/README.md#wydajność) pokazują duży rozrzut. Nie mierzono wydajności na telefonie.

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
## Etap 16 · parking i myjnia Stacji Północ

[Porównania i filmy](screenshots/services/README.md) · [Testy](screenshots/services/testy.txt) · [Próba wielu stanowisk](screenshots/services/proba/reservations.csv) · [Dane z przebiegów](screenshots/services/profil/wyniki.csv)

Godot 4.7.2 zaimportował projekt. Zaliczone 26/26 zestawów Godota z README po poprawkach, 6/6 testów dodatkowych, 15/15 testów zaplecza i 5/5 testów zgodności zapisu beta.2. Pełny samouczek z nowego profilu osiągnął sklep po zatrudnieniu i odbiorze utargu. Symulacja 12 regionów uzyskała 55/55, test regionów 93/93, audyt zasobów i języków 4301/4301.

- Test `northpoint_services_checks` w oknie GL zaliczył 183/183. Sprawdzono rzeczywiste pojemności parkingu na poziomach 1, 14, 15, 43 i 44, myjni na 1, 24 i 25, równoległe wizyty, Loop 2,78 m, Sundown 5,04 m, czas przygotowania, powrót, cofanie, ponowne zajęcie, zmianę lokalu, sześciokrotny dotyk, pauzę i wznowienie. Wszystkie 11 kontrolowanych wizyt rozliczono po jednym razie. Wykorzystano pracowników. Brak kart automatyzacji pasujących do tych usług.
- Zwykły generator popytu na rozwiniętym profilu przez 180 s rozliczył 14 tankowań, 12 postojów i 8 myć. Bez rezygnacji i bez awaryjnego usuwania pojazdów. Najwyższe naturalne zajęcie wyniosło 2/3 oraz 2/2. Osobny scenariusz QA zapełnił wszystkie trzy miejsca parkingu.
- W oknie GL przeszły panorama 23/23, gesty i tabliczki 149/149, pierwsza zmiana 153/153, dotyk 65/65 i test odbiorczy 33/33. Dwie kontrole starej reklamy dachowej zniknęły wraz z wymianą reklamy na stały znak kropli. Zachowano oryginalny test. Porównano metadane 33 par zdjęć w jakości 1 i 5 par HD w jakości 2. Zestaw obejmuje PL/EN, proporcje 9:16 oraz 9:20, dzień, deszcz, noc i tryb oszczędny.
- Po pierwszej próbie wyodrębniono klip parkomatu, przywrócono krótkie zwilżanie w oddaleniu i usunięto pozostałości danych piany po osuszeniu. Powtórzone testy grafiki 182/182 i usług 183/183. Modele po ponownym eksporcie w Blenderze 4.3.2 mają identyczne sumy SHA-256.
- Wymuszone zamknięcie menu przez `--quit-after 60` pozostawia zasób `music_menu.ogg`. To samo zachowanie odtworzono na `c65fd16`. Nie zmieniano audio. Nagrania są nieme i odtwarzają symulację 24 kl./s.

Trzy naprzemienne pary w chmurze, GL Compatibility i llvmpipe, 540 × 960 przy skali 3D 0,88. Czasy w ms, mediana wywołań rysowania i pamięć statyczna w MiB.

| Scena | Etap | p95 · 1 | p95 · 2 | p95 · 3 | Mediana p95 | Rysowania | MiB |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Panorama | 15 | 309,07 | 434,92 | 728,35 | 434,92 | 509 | 89,98 |
| Panorama | 16 | 381,94 | 597,58 | 428,91 | 428,91 | 498 | 95,51 |
| Parking 3/3 | 15 | 384,45 | 274,12 | 260,32 | 274,12 | 246 | 89,94 |
| Parking 3/3 | 16 | 301,01 | 326,14 | 394,30 | 326,14 | 241 | 91,55 |
| Myjnia | 15 | 363,26 | 266,73 | 666,42 | 363,26 | 303 | 88,82 |
| Myjnia | 16 | 347,64 | 327,73 | 479,96 | 347,64 | 307 | 90,43 |

W serii końcowej zmiana mediany p95 wyniosła -1,4% w panoramie, +19,0% na parkingu i -4,3% w myjni. Niższa wartość oznacza krótszy czas klatki. Rozrzut jest duży. Wyników z llvmpipe nie można przeliczyć na klatki na telefonie. Nie wykonywano pomiarów sprzętowych na Androidzie ani kompilacji APK.

## Etap 15 · panorama Stacji Północ

[Porównania i film](screenshots/overview/README.md) · [Testy](screenshots/overview/testy.txt) · [Pomiary CSV](screenshots/overview/profil/wyniki.csv) · [Dotyk i warunki PL/EN](screenshots/overview/dotyk/run.txt)

Godot 4.7.2, import projektu i 26/26 zestawów Godota wskazanych w README, testy zaplecza 15/15. Zaliczone m.in. regiony 93/93, pełny świat 55/55, galeria 182/182, wydajność 468/468 i audyt zawartości 4288/4288. Zgodność zapisu beta.2 sprawdzono na kopii profilu z 12 regionami (5/5).

- W oknie GL zaliczono test etapu 14 `northpoint_lakeside` 32/32, test pierwszej zmiany `northpoint_shift_checks` 153/153, gesty `mobile_input_window` 65/65 i `northpoint_acceptance` 33/33. W tych czterech testach okienkowych wyłączono ciągłe renderowanie. Test pierwszej zmiany i test etapu 14 rysują klatki na żądanie. Przejście od „Graj” do sklepu obejmuje sześć kroków samouczka, zatrudnienie i odbiór wpływów. Sprawdzono pomijanie, budowę z katalogu, obsługę obu stanowisk i ograniczony ruch.
- `northpoint_overview_input` 151/151. W szerokim widoku widać parking, restaurację, motel, myjnię i warsztat. Sprawdzono po 281 szerokości kamery od 18,3 do 46,3 w 9:16 PL i 9:20 EN. Przy powolnym oddalaniu nie stwierdzono ponownego znikania tych pięciu oznaczeń ani przeskoku większego niż 5 jednostek interfejsu na krok 0,1. Żadne z widocznych pól nie przecięło innego przycisku ani HUD-u.
- Dotknięcie każdego z pięciu znaków otworzyło szczegóły właściwego lokalu z wymaganym poziomem, reputacją i kosztem. Przetestowano cztery kolejne miejsca po przesunięciu kamery oraz przeciąganie od znacznika i na znacznik. Oddzielny profil parkingu sprawdza zamknięcie, młotek z ceną, pobranie 245 zł po potwierdzeniu, poziom 1 po wznowieniu i zieloną strzałkę ulepszenia. Przetestowano progi 1, 15, 35, 65 i 90.
- Porównania przed i po pochodzą z identycznie inicjalizowanych profili. Porównano rozmiar, ustawienie kamery, pogodę, profil, skalę i ziarno dla każdej pary. Nagranie z nowego profilu używa innych, naturalnych warunków rozgrywki. Movie Maker generuje 486 × 864 przy 15 kl./s według ustawienia nagrywania. Brak pomiaru na telefonie, APK i publikacji.

### Czas klatki i obciążenie

Każdy wiersz podaje p95 w ms w trzech naprzemiennych parach 14 → 15 oraz medianę tych p95, medianę liczby wywołań rysowania i medianę pamięci statycznej silnika w MiB. W każdej próbie użyto GL Compatibility, Mesa llvmpipe LLVM 19.1.7, tego samego środowiska chmurowego, okna 540 × 960, profilu 1, skali 0,88, ziarna 68427, dnia i bezchmurnej pogody. Start, pracownik i sklep zachowują dotychczasowe ujęcia. Panoramę zmierzono osobno po pięciu krokach kółka. Symulacja ma stały krok 1/24 s. Czas rzeczywisty mierzono pomiędzy zakończeniami rysowania, po 10 klatkach rozgrzewki na 40 próbkach w każdym ujęciu. Bazą jest `2ff3869`.

| Scena | Etap | p95 · 1 | p95 · 2 | p95 · 3 | Mediana p95 | Wywołania | MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Start | 14 | 232,446 | 300,253 | 312,817 | 300,253 | 232 | 84,90 |
| Start | 15 | 209,600 | 238,111 | 250,417 | 238,111 | 222 | 85,07 |
| Pracownik | 14 | 158,481 | 298,899 | 218,780 | 218,780 | 251 | 92,84 |
| Pracownik | 15 | 204,680 | 209,991 | 216,406 | 209,991 | 240 | 93,02 |
| Sklep | 14 | 252,398 | 301,722 | 151,819 | 252,398 | 326 | 101,11 |
| Sklep | 15 | 161,004 | 174,268 | 308,621 | 174,268 | 323 | 101,41 |
| Panorama | 14 | 236,019 | 230,613 | 166,202 | 230,613 | 458 | 101,09 |
| Panorama | 15 | 185,614 | 149,745 | 158,221 | 158,221 | 438 | 101,37 |

| Panorama • próba osobna | p95 [ms] | Wywołania | MiB |
| --- | ---: | ---: | ---: |
| Całość | 195,651 | 438 | 101,37 |
| Bez tabliczek | 192,566 | 438 | 101,37 |
| Bez grupy Woodland | 287,540 | 412 | 101,37 |

W tabelach podano licznik 3D (`RENDER_INFO_TYPE_VISIBLE`). W dodatkowej próbie `RENDER_INFO_TYPE_CANVAS` pięć znaków zwiększyło liczbę wywołań interfejsu o 10 w [etapie 14](screenshots/overview/profil/canvas-przed.txt) i o 1 w [etapie 15](screenshots/overview/profil/canvas-po.txt). Po ukryciu tabliczek w obu wersjach pozostawało 63 wywołań HUD-u.

W panoramie liczba wywołań spadła z 458 do 438, przy wzroście pamięci statycznej o 0,28 MiB. Mediana p95 spadła o 31,4%. Pojedyncze pomiary znacznie się różnią, np. w trzeciej parze sklep wypadł wolniej. W dodatkowej próbie ukrywano kolejno warstwę przycisków i węzeł Woodland zawierający nowe grupy drzew, krzewów i ich cienie. Pozostałe obiekty sceny i przydzielone zasoby pozostały na miejscu. Wartości z tej pojedynczej próby służą do kontroli zakresu rysowania. Nie wyznaczają stałego kosztu w milisekundach.

## Etap 14 · widok sklepu nad stawem

[Podgląd gry, film i odtworzenie testów](screenshots/lakeside/README.md) · [Wyniki zestawów](screenshots/lakeside/testy.txt) · [Dane każdej próby](screenshots/lakeside/profil/wyniki.csv)

- Godot 4.7.2 zaimportował zasoby. Zaliczone 26/26 zestawów z README oraz 15/15 testów zaplecza. W zestawie znajdują się m.in. galeria 182/182, regiony 93/93, kampania 12 regionów 55/55, reguły ekspansji 151/151 i obciążenie 468/468. Audyt zasobów i języków przeszedł 4282/4282.
- Na osobnym profilu zaliczono pełną zmianę od „Graj” przez zatrudnienie do otwarcia sklepu. Wczytanie starszego zapisu beta.2 przeszło 5/5. Kontrola etapów, kolejności odbioru nagród i zapisu pośredniego 134/134 bez okna, 153/153 w oknie.
- Wąż, pracownik i oba stanowiska 33/33. Pierwsze ulepszenie 30/30 bez okna i 40/40 w oknie. Odbiór stacji 33/33 oraz 59/59. Gesty i budowa 62/62 oraz 72/72. W testach podano zdarzenia dotyku do okna Godota.
- Dodatkowe ujęcia i kontrola materiałów przeszły 32/32 w każdym z profili 1 i 2. Próby objęły 9∶16, 9∶20, PL i EN, zakup i odtworzenie otwartego lokalu po zapisie, ręczne oddalenie, dzień, deszcz, noc i ograniczony ruch. Przed zmianami zarejestrowano po 24/24 z pierwotnego zestawu ujęć, następnie dodano asercje stanu i materiału.
- W pierwszym filmie przy wyborze sklepu pojawił się nieaktualny obraz z katalogu. Po pomiarach zaktualizowano również tę miniaturę 2D i ponowiono import, audyt, galerię, testy sterowania, stacji i nagranie. Geometria 3D i obszary dotyku pozostały takie same.
- Film z Godot Movie Maker pokazuje zakup, zniknięcie komunikatu, gest dwoma palcami w obie strony i wybór sklep → stacja. Ruch pozostał automatyczny. Zapis CSV zawiera pełną zmianę.

### Koszt renderowania

Sześć przebiegów po 14/14 oraz osobna próba diagnostyczna 14/14. Dla każdej pary wykonano kolejno wersję 13 i 14, używając niezmienionego `tests/northpoint_shift_profile.gd`. Stałe parametry to 540 × 960, profil 1, skala 0,88, MSAA wyłączone, ziarno 68427, 10 klatek rozgrzewki i 40 próbek na ujęcie. Wszystkie macierze kamery i szerokości zgadzały się z pomiarem bazowym. Czasy p95 w ms, wywołania i pamięć statyczna w MiB podane jako mediany trzech prób.

| Scena | Etap | p95 · 1 | p95 · 2 | p95 · 3 | Mediana p95 | Wywołania | MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Start | 13 | 345,921 | 434,678 | 427,212 | 427,212 | 237 | 85,31 |
| Start | 14 | 319,720 | 452,371 | 278,768 | 319,720 | 232 | 84,86 |
| Pracownik | 13 | 382,061 | 320,623 | 323,436 | 323,436 | 256 | 93,19 |
| Pracownik | 14 | 323,620 | 347,340 | 331,395 | 331,395 | 251 | 92,80 |
| Sklep | 13 | 417,621 | 268,488 | 398,434 | 398,434 | 344 | 101,45 |
| Sklep | 14 | 294,288 | 258,446 | 342,731 | 294,288 | 326 | 101,07 |

| Sklep w jednej próbie | p95 [ms] | Wywołania | MiB |
| --- | ---: | ---: | ---: |
| Całość | 319,469 | 326 | 101,09 |
| Bez fasady | 330,929 | 322 | 101,04 |
| Bez grupy roślin i kamieni | 217,076 | 302 | 101,04 |

Dla sklepu mediana p95 spadła o 26,1%, przy 18 wywołaniach mniej. Dla startu spadła o 25,2%, dla pracownika wzrosła o 2,5%. Pierwsza iteracja sklepu osiągnęła 531,769 ms wobec 464,237 ms w lokalnej próbie bazowej. Przed serią końcową uproszczono przekroje gałęzi i zmniejszono rozmiar grup drzew liściastych do odrzucania poza kadrem. Próby rozwojowe podczas generowania i oceny grafiki pozostają poza serią końcową.

W diagnozie widoczności ukrycie fasady zmniejszyło liczbę wywołań o 4, a grupy zieleni i kamieni o 24. Obiekty pozostały w pamięci. Wyniki pojedynczych prób podlegają wahaniom, zwłaszcza w przypadku małych różnic czasu. Pomiary wykonano w chmurze na Mesa llvmpipe w trybie Compatibility. Nie wykonano testów na urządzeniu fizycznym, prób długotrwałego obciążenia telefonu, opcjonalnych nagrań innych map ani eksportu Androida.

## Etap 13 · pierwsza zmiana

Od „Graj” do zatrudnienia minęło 11,60 s, a do zakupu sklepu 30,67 s. Pierwsze 120 zł i 35 zł od klienta dały 155 zł. Po zakupie poziomu 2 portfel pokazał 0 zł. W osobnym przejściu z drugim ręcznym tankowaniem liczba klatek z rozbieżnym saldem po pierwszej wypłacie wyniosła 0.

- Import projektu, 26 zestawów Godota z README i 15 testów zaplecza zakończone powodzeniem. Kopia zapisu beta.2 przeszła 5/5, kontrola zasobów i języków 4276/4276.
- W oknie graficznym próba pełnej zmiany i wznawiania przeszła 153/153, pierwsza rozbudowa 40/40, odbiór stacji 59/59, a gesty i katalog 72/72. Testy w oknie obejmują zapis zrzutów.
- Próba kroków 3–6 bez okna przeszła 134/134. Sprawdzono obie kolejności nagród, wznowienie po jednej z nich, zatrudnienie w trakcie ręcznej obsługi, przychód po wznowieniu, dwukrotne dotknięcia i zakup z ręcznym zoomem.
- Kontrola obsługi i dwóch stanowisk przeszła 33/33. Pierwsza próba ujawniła przecinanie tyłu sześciu dłuższych nadwozi. Po zmianie przebiegu węża nie wykryto wejścia w sprawdzane obrysy. Badano siedem modeli aut w 362 pozycjach tankowania. Kontrola obejmuje próbki odcinków i uproszczone bryły.
- [Filmy, surowe dane, porównania i procedura](screenshots/first-shift/README.md). Godot 4.7.2, GL Compatibility i programowy Mesa llvmpipe w Xvfb. Strzałki prowadzą od wersji `c5bd579` do etapu 13.

| Scena | Rysowania | Pamięć statyczna MiB | p95 klatki w ms |
|---|---:|---:|---:|
| Start | 237 → 237 | 85,14 → 85,30 | 231,95 → 245,68 |
| Pracownik przy aucie | 260 → 256 | 91,74 → 93,18 | 161,06 → 149,00 |
| Otwarty sklep | 341 → 344 | 97,03 → 101,45 | 240,94 → 370,94 |

Pomiary dotyczą całego okna. Współdzielony procesor wpływa na p95. Xvfb zgłosił brak obsługi ustawienia V-Sync. Nie wykonano pomiaru na telefonie, eksportu APK ani wydania.

## Etap 12 · wypłata i rozbudowa

- Import zakończony. Wszystkie 26 zestawów Godota z głównego bloku README i 15 testów zaplecza przeszło. Po ostatnich poprawkach aut powtórzono pięć zestawów dotyczących stacji, grafiki, kariery, prezentacji i wydajności. Audyt zasobów i lokalizacji przeszedł 4233/4233.
- W oknie graficznym próba wypłaty i rozbudowy przeszła 40/40, odbiór stacji 59/59, gesty i wybór sklepu 72/72, ograniczenie ruchu i zoom 6/6. Sprawdzono także poziomy 3 i 4, drugi dystrybutor od 15, dwa równoczesne tankowania, zakup ×10 i MAX.
- Zgodność z zapisem beta.2 przeszła 5/5. Test Sprinta objął 64 klatki tankowania. Brak próbek węża wewnątrz samochodu i pompy. Dla sześciu przebudowanych modeli test przeszedł 25/25. Odchylenie końcówki od wlewu w próbkach było mniejsze niż 1 mm. [Pine](testy/auta/pine.png) · [Coast](testy/auta/coast.png) · [Trail](testy/auta/trail.png) · [Regency](testy/auta/regency.png) · [Meridian](testy/auta/meridian.png) · [Crest](testy/auta/crest.png)
- Sterownik Xvfb zgłosił brak obsługi ustawienia V-Sync. Edytor zgłosił niedostępny katalog Android build-tools. Import zasobów i uruchomienia gry zakończyły się poprawnie. Nie testowano fizycznego telefonu ani czytnika ekranowego. Nie tworzono APK ani wydania.
- Powtórzono również pełny test prezentacji w oknie graficznym z aktywnym ruchem (52/52).

Godot 4.7.2, GL Compatibility, Mesa llvmpipe w Xvfb. Mediana wywołań rysowania spadła z 255 do 241 (−5,5%). Mediana trzech wartości p95 zmieniła się z 368,115 do 161,885 ms (-56,0%). Mediana pamięci statycznej wzrosła o 1,41 MiB. Nowe siatki, ikony oraz materiały zajmują dodatkową pamięć. Pomiar obejmuje całą grę i nie izoluje kosztu każdego zasobu. Rozrzut p95 na współdzielonym CPU ogranicza dokładność porównania. W próbach naprzemiennych mediana p95 wyniosła 240,375 ms przed zmianą i 198,333 ms po zmianie. W obu seriach każda próba starszej wersji dała 255 wywołań rysowania, a każda próba nowej wersji 241. Wyniki czasowe zależą także od obciążenia maszyny. W jednej z trzech par naprzemiennych p95 wzrosło z 160,637 do 235,005 ms mimo mniejszej liczby wywołań. Pojedynczy przebieg nie rozstrzyga, jak duży wpływ miały zmienne warunki pracy CPU i koszt geometrii oraz materiałów. Potrzebny jest pomiar na urządzeniu docelowym.

W obu sesjach pierwszy klient był gotowy w chwili otwarcia stacji, a drugi 2,65 s po zakupie. Liczba klatek z rozbieżnym saldem między rozliczeniami spadła z 12 do 0. [Filmy, zrzuty, sześć pomiarów i wyniki](screenshots/first-upgrade/README.md)

## Etap 11 · pierwszy klient

Godot 4.7.2, GL Compatibility, Mesa llvmpipe w Xvfb. Import, 26 podstawowych zestawów Godota i 15 testów zaplecza zakończone powodzeniem. Próby w oknie gry dały 47/47 dla stacji, 72/72 dla gestów i 6/6 dla ograniczenia ruchu oraz zoomu. Zgodność z zapisem beta.2 dała 5/5. W przejeździe od wjazdu do poziomu 2 sprawdzono 64 klatki tankowania, jedną zapłatę i jeden wyjazd.

Profil 1 miał p95 156,68 ms przed zmianą i 391,00 ms po zmianie (+149,5%). Profil 2 miał p95 1909,46 ms przed zmianą i 1718,11 ms po zmianie (-10,0%). Pomiary dotyczą 72 klatek na CPU przy każdym ustawieniu. [Zrzuty, metodyka i wszystkie wyniki](screenshots/first-customer/README.md). Nie testowano urządzeń fizycznych.

## Stacja Północ · testy gałęzi graficznej

Godot 4.7.2, GL Compatibility, Mesa llvmpipe w Xvfb. Import, 26 podstawowych przebiegów Godota z README i 15 testów backendu zakończone powodzeniem. Przejście przez 12 regionów i 84 wpisy katalogu dało 409/409, odbiór w oknie 47/47, a porównanie zapisu z `5a5108e` 5/5. Osobny test stabilności trwał 90 sekund. To przebieg na CPU w chmurze. Pomiary na fizycznych telefonach i sprawdzenie instalacji na urządzeniu pozostają otwarte.

[Pełny zakres, wyniki, ograniczenia i instrukcja odtworzenia](screenshots/northpoint/README.md) · [Lista zestawów README](screenshots/northpoint/readme-tests.txt).

## 1.0.0-beta.2 · Pakiet Google Play

- 41/41 prób galerii i prywatności w dwóch językach, 65/65 prób dotykowych oraz 4/4 kontroli migracji z profilu zapisanego w beta.1.
- 4135/4135 prób zasobów i lokalizacji, 468/468 prób ruchu i cyklu życia, 120/120 prób monetyzacji oraz 15/15 prób backendu w izolacji.
- AAB przeszedł bundletool i kontrolę 16 KiB. Podpis APK i kod wersji są zgodne z aktualizacją z beta.1. Fizyczny Android, podpis upload i rzeczywisty tor Google Play pozostają do odbioru. [Raport testów](release/GOOGLE_PLAY_READY/14_RAPORTY/RAPORT_TESTOW.md) · [Pomiary Linuksa](release/GOOGLE_PLAY_READY/14_RAPORTY/RAPORT_WYDAJNOSCI.md)

## 1.0.0-beta.1 · Monetyzacja 2.0

| Próba | Wynik |
| --- | --- |
| Monetyzacja Godot | 120/120. Pełny BOOST ×2 w 12 regionach, kontekstowa gotówka, dostawa, diamenty na osobnej jednostce, limity, zapis i kontrolowane potwierdzenia SDK. |
| Sklep i dotyk | 54/54 w trybie headless oraz 72/72 w renderowanym Godocie. Dotknięcie skrótów, 10 sekcji, gest przewijania, anulowanie oczekiwania, przejście do tła, odtworzenie panelu oraz niedostępne i oczekujące produkty z adaptera Play. |
| Karta Play | 12/12 rzeczywistych renderów. 8 kadrów telefonu i po 2 dla układów tabletów 7″ i 10″. [Karta aplikacji](release/play-beta/README.md) |
| Gesty i funkcje gry | 62/62 gesty i budowanie, 27/27 stacja, 104/104 flota, 22/22 mini-gry i 95/95 infrastruktura. |
| Zapis | 14/14 przy zapisie w rzeczywistym 9005 i 4/4 po wczytaniu w beta.1. Porównano wszystkie 12 regionów, flotę, historię nagród, ustawienia, BOOST, przepustkę i stan usunięcia przerywników. [Próba migracji](tests/migration_beta.gd) |
| Zasoby i obciążenie | 4121/4121 zasoby i lokalizacja, 468/468 symulacja, ruch i cykl życia. [Pomiary porównawcze](docs/BETA_PERFORMANCE.md) |
| Backend | 15/15. Weryfikacja i transakcje w izolacji. |
| Android | Podpis APK, zgodność z 9005, test `bundletool`, ABI i wyrównanie 16 KB. [Raport plików](docs/BETA_VERIFICATION.md) |

Testy dotyku przekazują zdarzenia `ScreenTouch` i `ScreenDrag`. Próby rejestrują anulowanie, ponawianie po braku filmu, brak dodatkowej wypłaty przy ponowionym potwierdzeniu i blokadę zakupów przy niedostępnym serwerze. Na Androidzie pozostają natywne próby reklam, zgód UMP i instalacji na telefonie oraz sprawdzenie podpisanego AAB w konsoli. [Galeria Godota](screenshots/1.0.0-beta.1/README.md)

## 0.9.5 RC · Advanced Gameplay

### Próby w renderowanym Godocie

Zarejestrowano 65 unikalnych kadrów rozgrywki oraz pięć filmów. Scenariusze na Stacji Północ dotykały rzeczywistych kontrolek, kupiły pojazd, przypisały kierowcę, wysłały go w trasę i sprawdziły zakończony rozładunek. Dalsze próby rozegrały tankowanie i myjnię, zastosowały dekoracje oraz otworzyły pięć wnętrz. Przejazd wieloregionalny rozdzielono na osobne próby po przekroczeniu limitu czasu renderowania pierwszego wspólnego przebiegu. Próba Metro City zakończyła się wynikiem 39/39 i obejmowała układanie paczek dotykiem, aktywnych klientów i zwalnianie czterech wnętrz.

Pięć nagrań zaliczyło odpowiednio 2/2 dla floty, 1/1 dla tankowania, 1/1 dla myjni, 6/6 dla załadunku z otwarciem Metro i 1/1 dla modernizacji drogi. Zapis pochodzi z Godot Movie Maker. Kadry i filmy wykorzystują osobne profile przygotowane do prób. [Galeria i filmy](screenshots/0.9.5/README.md)

### Testy automatyczne

| Obszar | Wynik |
| --- | --- |
| Flota i kontrakty | 104/104. Ceny, kierowcy, naczepy, stan pojazdu, szkolenie, rozładunek po ponownym uruchomieniu, wypłata między regionami i jedno zastosowanie materiałów budowlanych. |
| Mini-gry | 22/22. Ograniczenie odstępu pomiarów, wszystkie strefy mycia, rotacja i zajętość siatki, wynik, blokada powtórnej wypłaty i zapis rezultatu. |
| Wnętrza | 2/2. Trzykrotne otwarcie i zamknięcie panelu podczas asynchronicznego ładowania zwalnia wszystkie żądania modelu. |
| Infrastruktura i opinie | 95/95. 60 opcji, trzy etapy dziesięciu prac, prawdziwe faktury, marketing, reagowanie kolejki, specjalizacja, certyfikat i regionalny zapis. |
| Kampania | 55/55 na trzech ziarnach do 60. dnia. [Raport ekonomii](docs/BALANCE_095.md) |
| Ruch i zapis | Trasy 30/30, katalog regionalny 93/93, ekspansja 82/82, zdarzenia i długie przejazdy sześciu nowszych regionów 151/151, ekonomia 70/70 i stacja 27/27. |
| Prezentacja i zasoby | Kariera 210/210, prezentacja 278/278, oprawa 182/182, profile i obciążenie 468/468, zasoby oraz tłumaczenia 4048/4048. |
| Gesty | Wynik 62/62 w Godocie headless ze zdarzeniami ScreenTouch i ScreenDrag. Sprawdzono przewijanie, kamerę, zakładki i budowę. |
| Reklamy i zakup | 111/111 monetyzacji i BOOST, 58/58 sklepu i pierwszego dotknięcia, 15/15 backendu. Test nagród używa kontrolowanego adaptera zdarzeń SDK, w tym anulowania oraz powtórzonego potwierdzenia. |
| Migracja | Bazowe 9004 zapisuje dwanaście regionów w 13/13 asercji. Wczytanie, zapis i odzyskanie backupu w 9005 przeszły 7/7. [Raport migracji](docs/MIGRATION_095.md) |

### Android

Android ARM64 9005 przeszedł porównanie identyfikatora i podpisu z 9004, test wyrównania 16 KiB i kontrolę mostka reklam oraz Billing. Odbiór na fizycznym telefonie pozostaje otwarty. [Podpis](docs/ANDROID_SIGNING.md#testowy-apk-095) · [Pomiary Linuksa](docs/PERFORMANCE_095.md)

## 0.9.4 RC · World Expansion

### Rozgrywka w renderowanym oknie Godota

Godot 4.7.2 na Linuksie x86_64 z rendererem Compatibility. Scenariusz otwierał każdy region przyciskiem w atlasie, opłacał go z właściwego portfela, tankował u pierwszego klienta i wykonywał wizytę z pracownikiem w każdym biznesie. Sprawdzono zapłatę, wyjazd, odbiór środków, stan magazynu lub wypożyczalni, zapis poziomów oraz powrót do sponsora. Wcześniejszych sześć map przeszło osobny przebieg 164/164 z przyciskami atlasu, etapami magazynu Metro i jednokrotnym odbiorem dochodu offline po powrocie. Powtórka bez zapisu kadrów zaliczyła 112/112 sprawdzeń. Zakończyła się bez wcześniejszego ostrzeżenia o uchwytach audio po dodaniu wygaszania dźwięku na końcu skryptu testowego.

| Nowy region | Usługi sprawdzone w scenie | Asercje |
| --- | ---: | ---: |
| Tropical Island | 8 | 103/103 |
| Route 66 | 6 | 82/82 |
| Industrial Harbor | 8 | 107/107 |
| Luxury City | 7 | 94/94 |
| Japan Highway | 7 | 95/95 |
| Northern Wilderness | 7 | 99/99 |

Film z Godot Movie Maker ma 176 klatek w 486 × 864, 18 FPS i trwa 9,8 s. Podczas nagrania aplikacja rozliczyła wynajęty pojazd oraz obsłużyła transport z ładunkiem. Z galerii można otworzyć zbliżenie każdego z 43 nowych biznesów, wszystkie dwanaście kompleksów i sześć porównań z 9003. [Galeria i film](screenshots/0.9.4/README.md)

### Automatyczne testy gry

| Próba | Wynik |
| --- | --- |
| Wydarzenia, trasy i księga | 151/151 w World Expansion, 82/82 w księdze ekspansji i 93/93 tras regionalnych. Sprawdzono dwanaście wydarzeń, kontrakty, odbiór nagród, termin zwrotu wypożyczonego auta oraz 25 minut symulacji ruchu dla każdego nowego regionu. Test odnotował pojedyncze odzyskanie trasy w Industrial Harbor. |
| Progresja bezpłatna | 55/55, trzy ziarna. Każdy przebieg otworzył wszystkie 84 usługi do 30. dnia. [Raport 1–60 dni](docs/BALANCE_094.md) |
| Ekonomia i działanie istniejących funkcji | Ekonomia 70/70, stacja 27/27, dyspozytornia 30/30, kariera 210/210, prezentacja 278/278 i zasoby graficzne 182/182. |
| Ruch obciążeniowy i profile | 468/468 sprawdzeń dotyczących obciążenia, limitów efektów, cyklu życia, budżetów i kalkulacji wszystkich 84 usług. |
| Katalog i tłumaczenia | 3476/3476 sprawdzeń zasobów oraz wpisów PL i EN. |
| Dotyk | 65/65 w renderowanym oknie i 62/62 headless ze zdarzeniami ScreenTouch i ScreenDrag. Sprawdzono przełączenie rozdziału atlasu, dotknięcie wiersza po przewinięciu, ruch listy, kamerę i emulację zdarzeń myszy. |
| Sklep, BOOST i reklamy | 58/58 prób sklepu i pierwszego dotknięcia, 101/101 prób monetyzacji i BOOST w dwunastu regionach oraz 15/15 prób weryfikatora. Zdarzenia dostawy reklamy i Billing pochodziły z kontrolowanego adaptera. |
| Migracja | 9003 uruchomione z e0196cf utworzyło profil w 7/7 warunkach. Wczytanie w 9004, kolejny zapis i przywrócenie kopii przeszły 6/6. [Zakres migracji](docs/MIGRATION_094.md) |
| Stabilność | 30/30 w 107 s z rzeczywistym zegarem, pełną trasą przez dwanaście map, 17 podróżami, czterema restartami scen i 21 obsłużonymi klientami. Po 107 s zegar pięciominutowego BOOST wskazał pozostałe 193 s. [Próbki](docs/qa-0.9.4/stability.json) |
| Android | Podpis, identyfikator pakietu, manifest, SDK testowe i wyrównanie 16 KiB sprawdzono na wyeksportowanym 9004. [Weryfikacja APK](docs/ANDROID_SIGNING.md#testowy-apk-094) |

Dla fizycznego Androida pozostają do sprawdzenia płynność, dłuższa praca, natywna emisja reklam, testy Play Billing oraz instalacja w miejscu. W Cloud dostępny był renderer programowy bez KVM. [Porównanie wydajności i pamięci](docs/PERFORMANCE_094.md)

## 0.9.3 · Premium Graphics 2.0

Godot 4.7.2, Blender 4.3.2, Linux x86_64, Compatibility i Mesa llvmpipe. Próby uruchamiały istniejące sceny, obiekty i panele gry. Kadry studyjne pokazują aktualne modele silnika. [Galeria, porównania i film](screenshots/0.9.3/README.md) · [Pomiary przed i po](docs/PERFORMANCE_093.md)

| Próba | Wynik |
| --- | --- |
| Stacja Północ i flota | 174/174 w oknie Godota. Pięć konstrukcji zadaszenia, położenia modułów, aktywna woda, piana, szczotki, naprawa pojazdu, światła, koła i 30 modeli. |
| Podróże i praca usług | 164/164 w oknie Godota i 93/93 headless. Przyciski atlasu otwierają sześć map. Sprawdzono wizyty, rozwój, działalność Metro City i jednokrotny odbiór offline po powrocie. |
| Gospodarka i progresja | 70/70 ekonomii, zapisu i offline. 27/27 obsługi stacji, 30/30 tras i rezerwacji, 202/202 kariery i 64/64 wydarzeń, kontraktów i rozliczeń między regionami. |
| Interakcje i integracje | 63/63 dotyku, budowy i gestów w oknie. Panele obsłużyły gesty ScreenTouch i ScreenDrag, a przewijanie przesunęło każdą z 13 list z nadmiarem treści. Przeszło też 60/60 prób bez renderera, 58/58 sklepu i pierwszego dotknięcia reklamy, 89/89 monetyzacji i BOOST oraz 15/15 weryfikatora. Zdarzenia SDK pochodzą z kontrolowanych odpowiedzi adaptera. |
| Zasoby i budżety | 2531/2531 inwentaryzacji i kluczy językowych, 241/241 testów profili, cyklu życia i ruchu pod obciążeniem. Zapis 41 miniatur z aktualnych modeli. |
| Migracja od 9002 | Oryginalny checkout dad4e74 utworzył plik zapisu w 7/7 warunkach. Wczytanie w 0.9.3 i powrót z kopii zapasowej spełniły 6/6. Próba obejmowała sześć zapisanych regionów, aktywny BOOST, uprawnienie i ustawienia. |
| Galeria i film | 85 kadrów z 0.9.3 oraz porównania z 0.9.2. Scena nagrania rozliczyła jednego klienta stacji i kupiła poziom 5. Movie Maker zapisał 168 klatek w 486 × 864, 20 FPS, 8,4 s. |
| Android | APK 9003, ARM64, compile SDK 36. Zweryfikowano podpis 0.9.2, identyfikator pakietu, SDK w pliku oraz wyrównanie ELF i ZIP do 16 KiB. [Podpis i SHA-256](docs/ANDROID_SIGNING.md#testowy-apk-093) |

Końcowa próba sześciu lokalizacji zakończyła się bez ostrzeżeń na wyjściu. Oddzielny skrypt pomiaru wydajności po zapisaniu danych zgłosił 12 instancji i 3 zasoby przy zamykaniu procesu. Pomiar wskazuje element do dalszej diagnostyki pamięci. Przebieg dotyku, instalacja w miejscu, natywna reklama i płynność na fizycznym Androidzie wymagają próby urządzenia. W Cloud nie ma KVM ani podłączonego Androida.

## 0.9.2 · Pierwsze dotknięcie i sklep premium

Próba wydania 0.9.1 potwierdziła mechanizm zgłoszony z telefonu. Pierwsze naciśnięcie zleciło ładowanie i nie otworzyło reklamy. Callback oznaczył jednostkę jako gotową, a drugie naciśnięcie otworzyło jedną reklamę. Przy odtworzeniu użyto odpowiedzi adaptera SDK w Godocie. [Szczegóły i zależności](docs/ANDROID_COMMERCE_092.md)

| Próba | Wynik |
| --- | --- |
| Dotyk w Godot 4.7.2 i Compatibility na Linuksie | 70/70 w próbie galerii oraz 61/61 w oddzielnej próbie z układem EN na trzech proporcjach telefonu i tabletu. Gotowa reklama otwiera się przy pierwszym dotknięciu, a oczekująca po callbacku. Anulowanie, zamknięcie, zmiana zakładki, tło, brak wypełnienia i błąd wyświetlenia nie przyznają nagrody. Przetestowano też ponowne ładowanie, powrót do panelu i stan dźwięku. |
| Sklep | Dotyk otwiera wszystkie dziewięć sekcji i przewija listę bez ruchu kamery. Sprawdzono pusty katalog, błąd sieci, ponowienie, cenę lokalną z odpowiedzi testowej Billing, zakup oczekujący, powrót po zalogowaniu i odmowę płatności bez prawidłowego HTTPS. |
| Regresja | 20 zestawów testów Godota zaliczonych. Dotyk i budowa 60/60, ekonomia 70/70, regiony 93/93, reklamy i monetyzacja 89/89 wraz z dostawą do magazynu, kontrola aktualnego katalogu zasobów i języków 2475/2475. Backend 15/15. |
| Zapis 0.9.1 | Oryginał 038fc08 wygenerował sześć regionów, stan BOOST, ustawienia i uprawnienie. Zapis 7/7, odczyt i odzyskanie w 0.9.2 6/6. |
| Dowody wizualne | 12 zrzutów i 4,4 s zachowania prawdziwego panelu po pierwszym dotknięciu. Nagranie ma oznaczenie kontrolowanych callbacków i zaliczyło 3/3 warunki. |
| Android | Kompilacja natywnego modułu i podpis gotowego APK zweryfikowane. Pakiet 9002, aktualizacja podpisem z 0.9.1, 119 942 564 bajty, ARM64 i wyrównanie 16 KiB. |

Próba akceleracji emulatora zgłosiła brak KVM. Wyniki sklepu i reklam dotyczą testowych odpowiedzi adaptera, bez emisji filmu przez sieć AdMob i bez transakcji Google Play. Odtwarzanie po UMP, fizyczny dotyk, dźwięk i aktualizacja w miejscu wymagają Androida. [Galeria i film](screenshots/0.9.2/README.md) · [Scenariusze odbiorcze](docs/ANDROID_COMMERCE_092.md)

## 0.9.1 · Przewijanie i budowa na telefonie

Próby w Godot 4.7.2 i Compatibility OpenGL na Linuksie. W wydaniu 0.9.0 pionowy gest nad kartami dał przesunięcie 0. Ten sam ciąg `InputEventScreenDrag` po zmianach przesunął listę o 71 jednostek. Test wspólnego panelu wprowadza surowe zdarzenia dotykowe przez Viewport oraz przez `Input.parse_input_event` z aktywną emulacją myszy. [Scenariusz](tests/mobile_input_window.gd) · [Kadry i film](screenshots/0.9.1/README.md)

| Sprawdzenie | Wynik |
| --- | --- |
| Dotyk w renderowanym oknie Godota | 70/70 |
| Dotyk headless | 60/60 |
| Przegląd paneli | 14 ekranów. 13 list z nadmiarem treści przewinęło się. Zespół z obsadą stacji mieścił się w oknie i nie przesuwał kamery ani zawartości. |
| Ochrona interakcji | Przeciągnięcie od ceny nie buduje, puszczenie na tle nie zamyka panelu, dotknięcie hamuje rozpędzoną listę. Aktualizacja stanu gospodarki nie usuwa kart podczas nacisku. Test zużył dokładnie jeden koszt budowy po dotknięciu. |
| Suwak i kamera | Poziomy gest reguluje dźwięk, pionowy przewija treść. Dotknięcie sklepu otwiera zarządzanie. Przesunięcie jednym palcem przesuwa mapę. Szczypnięcie dwoma palcami przybliża kadr. |
| Pełna pierwsza zmiana | 45/45 od pierwszego tankowania po otwarcie sklepu z realnymi przychodami. Zapis odtwarza sklep i ukończenie samouczka. |
| Regresja głównych systemów | Stacja 27/27, ekonomia i zapis 70/70, regiony 93/93, prezentacja 49/49, monetyzacja 86/86. |
| Układ i proporcje | W skali projektowej karta sklepu 232 → 178, około 23% niższa. Górny HUD 221 → 195, około 12% niższy. Zwijanie i rozwijanie oraz dopasowanie panelu na wąskim telefonie i tablecie sprawdzono z symulacją wcięcia. |
| Porównanie światła | To samo ujęcie i szerokość kamery. Oddzielne kadry światła dziennego i złotej godziny z 0.9.0 i 0.9.1. |
| Zapis i Android | Zapis sześciu lokalizacji utworzony przez 0.9.0 przeszedł 6/6 prób odczytu i odzyskania. APK ARM64 9001 ma dotychczasowy pakiet, certyfikat i wyrównanie bibliotek 16 KiB. |

Emulator wymagał KVM i zwrócił brak obsługi VMX/SVM. Próby dotyku i kadrów wykonano w Godocie. Instalacja aktualizacji, odczucie przewijania i ergonomia jednej ręki wymagają jeszcze telefonu. [Podpis Androida](docs/ANDROID_SIGNING.md)

## 0.9.0 · Release Candidate

Godot 4.7.2 na Linuksie x86_64. Próby zakupowe i reklamowe korzystały z kontrolowanych odpowiedzi. Okno Godota z Mesa llvmpipe rejestrowało rzeczywisty obraz i interakcję. [Audyt usterek i oceny](docs/RELEASE_AUDIT.md) · [Pomiary](docs/performance-0.9.0.md) · [Bezpieczeństwo](docs/SECURITY_RC.md)

| Próba | Wynik |
| --- | --- |
| Import całej gry, zasoby i tłumaczenia | 2275/2275. Wczytanie skryptów, modeli, scen, shaderów, obrazów, audio i fontów. Zgodność 592 kluczy PL i EN. |
| Ekonomia, zapis, stacja i samochody | 70/70 w gospodarce, 27/27 w stacji, 30/30 dla tras. |
| Misje, wydarzenia i kontrakty | 202/202 kariery, 64/64 ekspansji, 93/93 regionów. Logika obsługi i jednokrotnej wypłaty z 590 misji rozdziałowych. |
| Przejście okienkowe wszystkich map | 164/164. Realny atlas, obsługa usług, animacje, powrót do wcześniejszej lokalizacji i zarobki offline. |
| Grafika i prezentacja | 113/113 kontroli zasobów 3D, 278/278 danych i ustawień, 81/81 przejścia prezentacji w oknie. Próby niskiego, średniego, wysokiego i Ultra. |
| Dostępność i układ | 15/15 ustawień na trzech proporcjach z wcięciami. 11/11 dla dwóch rozmiarów tabletu i angielskiego tytułu. |
| BOOST, reklamy i sklep | 86/86 granicy logiki. 49/49 w oknie. Potwierdzenie przyznania, odmowy i braku sieci na adapterze testowym. |
| Kampania i monetyzacja | 55/55 kampanii bez reklam i płatności, 21/21 przebiegów z różnym użyciem reklam lub pakietów. [Balans](docs/balance-0.9.0.md) |
| Ruch pod obciążeniem i presety | 241/241. Dodatkowe 4/4 dla symulacji 20, 50, 100 i 200 pojazdów. Cztery regionalne próby ruchu po 25 symulowanych minut bez odzyskiwania zakleszczonych tras. |
| Zapis obu starszych wersji | Dwa zapisy utworzono oryginalnym kodem. 6/6 odczytu dla każdego z 0.7.0 i 0.8.0. Weryfikacja zachowała sześć map, waluty, postęp, menedżerów, zdarzenia, BOOST i trwałe uprawnienia. |
| Przerwanie zapisu i procesu | Uszkodzony plik główny i częściowy zapis odzyskane z kopii. Rzeczywiste `SIGKILL` na Linuksie pozostawiło poprawny zapis oraz kopię. Ponowne uruchomienie odczytało sześć regionów. |
| Weryfikator | 15/15 testów z kontrolowanym dostawcą Google. Lokalny HTTPS przekazał do WSGI zapytania, które otrzymały oczekiwane statusy 200, 401, 404 i 400 dla zbyt dużej treści. |
| Podpis Android | Testowy APK ARM64 kod 9000 z certyfikatem 0.7.0 i 0.8.0. Target API 36, min. 24, wyrównanie ZIP i ELF 16 KiB. |
| Materiały | 88 ujęć po zmianach, 15 bazowych, porównanie, 616 klatek filmu, grafika promocyjna, ikona i 12 zrzutów karty Google Play. [Galeria](screenshots/0.9.0/README.md) · [Materiały](release/play/README.md) |

Pełna próba przez 900 s na Linuksie przy zmianach map co 45 s miała 107 obsłużonych klientów, 92 zakończone wyjazdy, 16 podróży, 4 restarty sceny, 129 otwarć paneli i 29 wymuszonych zapisów. Zaliczyła 21/22 warunków. Wyjazdy pozostały poniżej progu 100. Powtórka co 90 s zaliczyła 18/18 sprawdzeń i 110 zakończonych wyjazdów. [Stabilność](docs/stability-0.9.0.md)

W próbach nie było dostępnego fizycznego Androida. Certyfikat i odczyt zapisów potwierdzono oddzielnie. Próby instalacji z Play, wydajność sprzętowa, faktyczne reklamy SDK, formularz UMP, testy z kontem licencyjnym i podpisany produkcyjny AAB pozostają otwarte. [Instrukcja testów w Play](docs/PLAY_CONSOLE_RC.md)

## 0.8.0 · Wydajność, stabilność i Android

Godot 4.7.2 Stable, Linux x86_64, izolowane profile i rzeczywiste renderowanie Mesa w próbach okienkowych. Bazę do pomiaru stanowił osobny checkout `aec0754`. [Wydajność](docs/performance-0.8.0.md) · [Stabilność](docs/stability-0.8.0.md) · [Galeria i film](screenshots/0.8.0/README.md)

| Próba | Wynik |
| --- | --- |
| Profile, pamięć wyboru ręcznego, oszczędzanie baterii, Boost po pauzie, 41 dokładnych kosztorysów, obciążenie 20–200 pojazdami | 241/241 |
| Czas dispatchera z 20, 50, 100 i 200 rzeczywiście aktywnymi instancjami | 4/4 w obu wersjach |
| 30 minut i 120 minut na 41 maksymalnie rozwiniętych usługach | Dwa rzeczywiste przebiegi headless, po 33/33. Końcowa próba miała 941 wyjazdów, 936 rozliczeń i 32 podróże. |
| Końcowe rundy w renderowanej grze | Trzy pełne rundy. Jedna aktywna scena i stabilne liczniki węzłów, zasobów oraz alokatora po powrocie. |
| Trzy rozmiary okna i zasymulowane wcięcia, ekran diagnostyczny i panel FPS | 15/15, bez pozostających uchwytów audio przy zamknięciu |
| Autentyczny zapis 0.7.0, uszkodzony plik i niedokończony zapis | 7/7 na oryginalnym kodzie przy tworzeniu, 6/6 przy migracji i odzyskiwaniu |
| Rzeczywiste nagłe zamknięcie procesu na Linuksie | `SIGKILL`, kod 137, dwie poprawne kopie i nowy start z tym samym plikiem |
| BOOST, tryb offline, kontrakty i lokalne rozliczenia | 67/67, 69/69 dla gospodarki i zapisu, 93/93 dla regionów |
| Przeciętny ruch, stacja, grafika i animacje | 30/30, 27/27 i 113/113 |
| Kampania, kariera, UI i wczytanie od tytułu | 202/202 i 44/44 dla kariery. 278/278 i 49/49 dla prezentacji. Zimny start zaliczony. |
| Ekspansja i przebiegi ekonomii | 64/64 i 45/45 dla ekspansji, po 45/45 dla bazowej, Desert i pełnej kampanii, 20/20 dla monetyzacji. |
| Weryfikator płatności i kopia SQLite | 10/10 testów. Lokalny Caddy przesłał poprawnie HTTPS do WSGI, blokował niedozwolone trasy i zbyt duże żądania. |
| Obraz i film | 35 nowych ujęć, 12 ujęć odniesienia, 608 klatek filmu. Próba potwierdziła opłaconą dostawę i przejazd do Green Valley. |
| APK | Oba ABI mają osobne pliki z kodem 8000, stałym certyfikatem, min API 24, target API 36 i potwierdzoną zgodnością ELF/ZIP 16 KiB. |

ADB i oficjalne emulatory nie udostępniły działającego urządzenia w Cloud. Weryfikacja reklam, rzeczywistych transakcji Play, instalacji, powrotu z tła na Androidzie, temperatury i FPS poszczególnych telefonów pozostaje otwarta. Przepływ płatności w bieżących próbach korzystał z kontrolowanych odpowiedzi. Publiczny weryfikator oraz AAB wymagają konfiguracji właściciela. [Android QA](docs/ANDROID_QA.md) · [Podpis](docs/ANDROID_SIGNING.md) · [Rozmiar](docs/app-size-0.8.0.md) · [Status etapu](docs/STAGE7_STATUS.md)

## 0.7.0 · BOOST, sklep i przepustka

Godot 4.7.2 uruchomiono na Linuksie z odizolowanymi zapisami i rendererem Compatibility (Mesa llvmpipe). Do kompilacji kodu natywnego użyto Android SDK 36 i JDK 21. [Galeria 30 ujęć i film](screenshots/0.7.0/README.md) · [Balans](docs/balance-0.7.0.md) · [Stan etapu](docs/STAGE6_STATUS.md)

| Próba | Wynik |
| --- | --- |
| Uprawnienia reklamowe, 5 minut i limit 30 minut, wielokrotne zdarzenie, restart, zmiana czasu, przełączanie map, dochód na żywo i offline, zakupy i zapis | 67/67 |
| Rozgrywka w oknie, panel BOOST, sklep, kalendarz, przepustka, pojazdy bonusowe i wariant offline | 49/49, w tym 30 zrzutów |
| Weryfikator zakupów WSGI i SQLite z kontrolowanymi odpowiedziami Play, stany oczekujące, ponowienia, spójność konta i zwroty | 9/9 |
| Cztery scenariusze ekonomii w horyzontach 1 h, 1 dzień, 7 i 30 dni | 21/21 |
| Autentyczny profil z tagu `v0.6.1` | 5/5 przy przygotowaniu, 6/6 po migracji do schematu 8 i ponownym uruchomieniu |
| Ekonomia i zapis, ruch, stacja, grafika i animacje | 69/69, 30/30, 27/27, 113/113 |
| Obsługa kariery i prezentacja gry, w tym rzeczywiste przejścia w oknie | 202/202, 44/44, 278/278, 49/49 oraz zimny start zaliczony |
| Regiony, ekspansja i trzy dotychczasowe przebiegi balansu | 93/93, 64/64, 45/45 oraz po 45/45 dla Stacji Północ, Desert Highway i kampanii |
| Film w Movie Maker | 385 klatek, 486 × 864, 30 FPS, H.264 i AAC. Naliczono 70 zł przy bazowej stawce 35 zł. |

Testy okien i nagranie podają kontrolowane, jawnie oznaczone zdarzenia na granicy adaptera SDK. Sprawdzają m.in. anulowanie bez wypłaty, podwójną dostawę potwierdzenia oraz rozliczenie offline proporcjonalnie do aktywnego BOOST. Próbę offline wykonano bez mostu reklamowego. Model bez płatności i reklam otworzył wszystkie sześć lokalizacji i 41 usług do siódmego dnia symulacji.

Podpisany APK przeszedł kontrolę archiwum, klas natywnego mostu, manifestu i podpisu v2/v3. Ma `applicationId` `pl.krystiandevelopment.highwaytycoon`, kod `7000`, obsługuje `arm64-v8a` i `x86_64` oraz ma ten sam certyfikat co lokalne `0.6.1` (kod `6001`). Emisja reklamy, formularz UMP, zakup z testowym kontem Play i aktualizacja na fizycznym Androidzie pozostają do sprawdzenia. W środowisku nie było osiągalnego urządzenia ani emulatora z akceleracją. AAB wymaga konfiguracji właściciela. [Podpis](docs/ANDROID_SIGNING.md) · [Google Play Billing i bezpieczeństwo](docs/PLAY_BILLING.md) · [Data Safety](docs/DATA_SAFETY.md)

## 0.6.1 · Sześć lokalizacji

Godot 4.7.2 Stable zaimportował projekt i uruchomił próby na Linuksie. Do testów użyto izolowanych profili. Renderowanie okien działało w Compatibility na Mesa llvmpipe. [Galeria 51 kadrów i film](screenshots/0.6.1/README.md) · [Balans kampanii](docs/balance-0.6.1.md) · [Wydajność](docs/performance-0.6.1.md)

| Próba | Wynik |
| --- | --- |
| Ruch, lokalne kontrakty, misje, menedżerowie, zapis sześciu regionów i rozliczenia Metro | 93/93 |
| Gra w oknie, rzeczywiste podróże przez atlas, aktywni pracownicy, płatności i 51 ujęć | 164/164 |
| Kampania 30 dni w trzech przebiegach i sześciu horyzontach | 46/46, 41 czynnych usług do siódmego dnia |
| Autentyczny zapis z tagu `v0.6.0` | 5/5 przy przygotowaniu na starym kodzie, 6/6 przy migracji i ponownym odczycie |
| Trasy Stacji Północ, rezerwacje i cierpliwość | 30/30 |
| Ekonomia, zapis i awaryjne odtwarzanie | 69/69 |
| Gra na stacji oraz kontrola grafiki i animacji | 27/27 i 113/113 |
| Kariera, starsze migracje i pełne przejście karierowe | 199/199 i 44/44 |
| Preferencje, dźwięk, kalendarz, panele i zimny start | 278/278 i 49/49, zimny start zaliczony |
| Podróże Copper Mile, sezonowe programy, kontrakty, kolekcje i prestiż | 64/64 i 45/45 |
| Regresja balansu North i Desert, bez zapisu dodatkowego pliku raportowego | 45/45 i 45/45 |
| Próba wydajności sześciu lokalizacji i trzech ustawień jakości | 112/112, 18 próbek klatek i maksimum RSS |
| Nagranie w Movie Maker | 605 klatek, 486 × 864 przy 30 FPS, H.264 i dźwięk stereo AAC. Test potwierdził rozliczenie dostawy. |

| Nowa trasa | Wyjazdy w 25 min próby | Awaryjne usuwanie | Szczyt kolejki |
| --- | ---: | ---: | ---: |
| Green Valley | 145 | 0 | 3 |
| Alpine Pass | 130 | 0 | 3 |
| Ocean Coast | 141 | 0 | 3 |
| Metro City | 235 | 0 | 5 |

Każda nowa usługa przeszła osobną próbę z wjazdem, rezerwacją, pracownikiem, płatnością i zwolnieniem stanowiska. Mieszane próby rozliczyły lokalne kontrakty. Magazyn i logistyka utrzymały stan równy przyjęciom pomniejszonym o wydania. Salon testował sprzedaż oraz odnowę zapasu. Crossline zarejestrowało obsłużonych kupujących. Wszystkie cztery nowe biznesy pokazują pięć stanów geometrii.

Próby zapisu potwierdziły lokalny koszt pierwszej podróży, wycofanie przy nieudanym zapisie, powrót z ulepszeniami i pojedynczą wypłatę offline. W migracji porównano rzeczywiste pola obu gospodarek, kontrakty, posiadane karty, załogi, kalendarz, misje, waluty i preferencje. Nowe zapisy mają schemat 7.

APK przeszedł kontrolę integralności. `applicationId` to `pl.krystiandevelopment.highwaytycoon`, a `versionCode` to `6001`. Certyfikat zgadza się ze stabilnym lokalnym podpisem `0.5.0` i `0.6.0`. Kontrola manifestów potwierdziła rosnący kod, Android od API 24 oraz architektury arm64-v8a i x86_64. Próba instalacji i pomiary na fizycznym Androidzie pozostają otwarte. [Podpis i dystrybucja](docs/ANDROID_SIGNING.md)

## 0.6.0 · Ekspansja Copper Mile

Godot 4.7.2 Stable, Compatibility, Linux i Mesa llvmpipe. Import oraz wszystkie próby przeprowadzono z izolowanymi ścieżkami danych. Blender 4.3.2 wyeksportował 31 nowych modeli. [39 zrzutów z silnika](screenshots/0.6.0/README.md) · [Balans](docs/balance-0.6.0.md) · [Wydajność](docs/performance-0.6.0.md)

| Próba | Wynik |
| --- | --- |
| Kampania, opłata za wjazd, offline, wydarzenia, kontrakty, kolekcje i prestiż | 64/64 |
| Przejście ekspansji bez okna | 45/45 |
| Przejście w oknie | 84/84, w tym 39 kadrów |
| Balans Copper Mile, trzy ziarna i sześć horyzontów | 46/46 |
| Balans Trasy 17 | 46/46, raport identyczny z 0.4.0 |
| Ekonomia i awaryjne odzyskiwanie zapisu | 69/69 |
| Ruch na Trasie 17 | 30/30 |
| Gra na stacji, geometria i animacje | 27/27, 113/113 |
| Kariera, zapis i gra w kompleksie | 192/192, 44/44 |
| Kalendarz 0.5.0, odznaki, miks i przejście interfejsu | 278/278, 49/49 |
| Migracja pliku utworzonego przez 0.5.0, commit `e121e14` | Zgodność 29 pól, w tym otwarta usługa, awans pracownika, menedżer, kalendarz, odznaki, oczekujące offline i preferencje. Kolejny zapis ma schemat 6. |
| Podpisany APK 0.6.0 | Ten sam identyfikator i certyfikat co lokalny 0.5.0. Kod 6000 wobec 7. Zgodność podpisu v2/v3, Android od API 24, arm64-v8a i x86_64, manifest z `VIBRATE`. |

W odrębnej próbie mieszanego ruchu Desert Highway ukończono 182 przejazdy przy szczycie pięciu pojazdów w kolejce i zerze awaryjnych przerwań. Każda z dziesięciu usług zrealizowała osobną próbę z dojazdem, pracownikiem, płatnością i zwolnieniem stanowiska. Gra w oknie sprawdziła zakup dostępu przez atlas, powrót z zachowaniem ustawień i wypłatą offline, sześć paneli wydarzeń, kontrakt, kolekcję i anulowanie prestiżu. Próba stanu potwierdziła wykonanie resetu wyłącznie przy potwierdzeniu i jednokrotne wydanie nagród. Próba błędnego zapisu wycofała zmianę mapy.

Nagranie obejmuje 434 klatki 486 × 864 przy 30 FPS i ścieżkę stereo 48 kHz. Skrypt przechodzi z istniejącego profilu z kwalifikacją do Desert Highway, płaci za podróż, obsługuje klienta i kupuje poziom. [Nagranie](screenshots/0.6.0/podroz-copper-mile.mp4)

APK ma 76 247 383 bajty. SHA-256 `e1f718328619fb42d92a52f043c494b9d1419fe6d2163e78548f6906ff509c13`. Weryfikator pary wersji potwierdził zgodność lokalnej kompilacji 0.5.0 i odrzucił parę z GitHub 0.5.0 ze względu na odmienny podpis. Próba instalacji na Androidzie pozostaje otwarta. [Procedura podpisywania i migracji](docs/ANDROID_SIGNING.md)

Świeży import archiwum tagu `v0.6.0` przeszedł 64/64 kontroli kampanii i test zimnego startu. Przebieg GitHub Actions z commitu `af78f35` zatrzymał się na kontroli brakujących sekretów przed wygenerowaniem pakietu. [Przebieg publikacji](https://github.com/kogonowski52-png/HighwayBusinessTycoon/actions/runs/45664015493)

## 0.5.0 · Interfejs i rytm Trasy 17

Godot 4.7.2 Stable na Linuxie, renderer Compatibility i Mesa llvmpipe. Próby używają oddzielnych lokalnych profili. [30 zrzutów](screenshots/0.5.0/README.md) · [Porównanie z 0.4.0](screenshots/0.5.0/porownanie-0.4.0.jpg) · [Wydajność](docs/performance-0.5.0.md)

| Próba | Wynik |
| --- | --- |
| Kalendarz, osiągnięcia, doświadczenie kart, miks i zapis | 278/278 |
| Przejście interfejsu bez okna | 49/49 |
| Zimny start przez przycisk Graj w oddzielnych procesach | 6/6 |
| Przejście interfejsu w oknie z wejściami gracza i zapisem 30 kadrów | 81/81 |
| Pętla istniejącej stacji, w tym myjnia i odczyt zapisu | 27/27 |
| Pętla kariery, rozdziały, wypłata i 11 usług | 44/44 |
| Regresja modeli, sylwetek i animacji | 113/113 |
| Ekonomia, odzyskiwanie zapisu i dochód offline | 69/69 |
| Ruch i rezerwacje | 30/30 |
| Kariera, pracownicy, menedżerowie i starsze zapisy | 192/192 |
| Balans w 18 scenariuszach | 46/46 |
| Migracja pliku zapisanego w 0.4.0 z `5161601` | Zapis schematu 5 zachował wszystkie 27 porównanych pól, w tym rozbudowę, awanse, akcje menedżera, aktywną premię, limit 4 h i oczekującą wypłatę. Dawne wyciszenie i brak wibracji zostały przeniesione do osobnych ustawień. |
| Lokalny APK debug | Wersja 0.5.0, kod 7, arm64-v8a i x86_64, Android od API 24, cel API 36. Podpis v2/v3, integralność i uprawnienie `VIBRATE` zweryfikowane. |

Sprawdzono wszystkie 30 dni kalendarza i 50 odbiorów odznak, pominięcie dni, cofnięcie czasu oraz ponowne otwarcie zapisu po każdej nagrodzie. Test okienkowy objął start, kliknięcia w panele, płynny powrót kamery po zmianie wiaty, zakup za walutę gry, suwak każdego kanału i blokadę gestu pod panelem. Animacja bramy wynikała z aktywnej rezerwacji, klient wysiadł przy sklepie, a zakończona sprzedaż uruchomiła dostawę z paczką. Symulacja balansu bez odbierania nowych nagród dała identyczny raport JSON jak 0.4.0. [Raport balansu](docs/balance-0.4.0.md)

Film pokazuje wejście z menu, tankowanie, rozbudowę, zatrudnienie i odebranie nagrody. Zapis zawiera 464 klatki w rozdzielczości 486 × 864 przy 30 FPS oraz kompletną ścieżkę stereo z silnika. Godot Movie Maker zgłosił pozostające zasoby audio przy zamykaniu nagrywania. Zimny start, scenariusz bez nagrywania i przejście galerii zakończyły się bez tego ostrzeżenia. [Nagranie](screenshots/0.5.0/rozgrywka.mp4)

Lokalny APK ma 74 349 357 bajtów i SHA-256 `de17431cbf726a20287e7cb470765b693b35137b30f7f7148aea88345df28780`. Podpis odpowiada lokalnej wersji 0.4.0. Manifest domyślnej kompilacji Android obejmuje wibracje i działanie offline. Fizyczna instalacja, głośność na głośniku telefonu, wibracje i FPS pozostają do sprawdzenia. Po pełnym zamknięciu aplikacji kalendarz offline ufa lokalnemu zegarowi i zachowuje najwyższy znacznik. Cofnięcie nie odnawia wykorzystanej nagrody.

### APK z GitHuba

Plik pobrano z wydania `v0.5.0` zbudowanego z commitu `75de278`. APK ma 74 349 357 bajtów i SHA-256 `ed53c7dc514448e59199a284721aa6998911ec186d2758c95d333fbbcdf17d4f`, zgodne z notą wydania. Pobrany pakiet przeszedł weryfikację archiwum, podpisu v2/v3, wersji i obu architektur. Manifest deklaruje jedynie uprawnienie `VIBRATE`. [APK](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/download/v0.5.0/HighwayBusinessTycoon-0.5.0-debug.apk) · [GitHub Actions](https://github.com/kogonowski52-png/HighwayBusinessTycoon/actions/runs/45652573648)

Debug APK z GitHub Releases 0.4.0 i 0.5.0 mają różne certyfikaty. Aktualizacja istniejącej instalacji na Androidzie wymaga zgodnego certyfikatu. Migrację danych sprawdzono przez bezpośredni odczyt profilu, a para lokalnych APK korzysta z tego samego certyfikatu debug.

## 0.4.0 · Rozwój Trasy 17

Próby wykonano w Godocie 4.7.2 Stable na Linuxie. Okno gry korzystało z renderera Compatibility i Mesa llvmpipe. Modele i portrety wykonano w Blenderze 4.3.2. [Galeria 19 zrzutów](screenshots/0.4.0/README.md)

| Zestaw | Wynik |
| --- | --- |
| Ekonomia, odczyt awaryjny i offline | 69/69 |
| Ruch i rezerwacje 26 stanowisk | 30/30 |
| Balans na trzech ziarnach i w sześciu horyzontach | 46/46 |
| Kariera, 120 nagród, 15 kart, offline i migracja | 192/192 |
| Samouczek i kompleks bez okna | 44/44 |
| Samouczek i kompleks w oknie | 63/63, w tym 19 zapisanych zrzutów |
| Pętla istniejącej stacji bez okna | 27/27 |
| Pętla istniejącej stacji w oknie | 36/36 |
| Regresja istniejących modeli i animacji bez okna | 113/113 |
| Zapis utworzony przez 0.3.2 z `894e8de` | Zachowane waluty, poziomy, pracownik po awansie, karta Ady, misje, ustawienia, limit 8 h i oczekująca wypłata. Kolejny zapis ma schemat 4. |
| Lokalny APK debug | 0.4.0, kod 6, arm64-v8a i x86_64, Android od API 24, cel API 36. Podpis v2/v3 i integralność zweryfikowane. |

W teście ruchu trwającym 20 minut pojazdy wykonały 215 usług. Osiem odjechało bez obsługi. Wszystkie jedenaście usług miało klientów, wszystkie rezerwacje się zwolniły, a awaryjne odzyskiwanie ruchu uruchomiło się wyłącznie w osobnej próbie z celową przeszkodą. Próba w oknie przeszła przez prawdziwe kliknięcia samouczka, dodanie pracownika, wypłatę, odebranie misji rozdziału, awans menedżera, zakup czterogodzinnego limitu i ponowny odczyt stanu. Każda z trzech nowych usług obsłużyła rzeczywisty pojazd. Kabel EV i animacje obsługi odzwierciedlały stan wizyty.

Na rozbudowanym kompleksie z HUD-em w kadrze 1600 × 1080 zarejestrowano 704 wywołania rysowania i 132 623 prymitywy. Uruchomienie instalatora, pomiar FPS, dźwięku i wibracji na fizycznym Androidzie pozostają do sprawdzenia. Wznawianie gry porównuje czas z zegarem monotonicznym tego samego procesu. Naliczanie po zamknięciu aplikacji korzysta z lokalnego znacznika czasu i limitu wypłaty.

Lokalny APK ma 71 798 549 bajtów. SHA-256 pliku to `d2edcd1ab7314d4b49a25161afc591ce04c84d852704520a91bee5cd80cc22d8`. Certyfikat zgadza się z lokalną kompilacją 0.3.2. Manifest zawiera uprawnienie `VIBRATE`. Gra działa bez uprawnienia do internetu. Eksport pomija galerię i zestawy testów. [Raport balansu](docs/balance-0.4.0.md)

### APK z GitHuba

Pobrano APK 0.4.0 z tagu `v0.4.0` i commitu `b6a6cf8`. Archiwum ma 71 798 549 bajtów. SHA-256 `eb835315f725fd5d2b91f80a15df3e6dc9913543cefe3e860c578bda7448fe73` zgadza się z wydaniem. Sprawdzono podpis v2/v3, wersję 0.4.0, kod 6, obie architektury i uprawnienie do wibracji. Certyfikat kompilacji GitHuba jest nowy. Aktualizacja na urządzeniu wymaga zgodnego certyfikatu starego i nowego APK. [Wydanie](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/tag/v0.4.0) · [Przebieg GitHub Actions](https://github.com/kogonowski52-png/HighwayBusinessTycoon/actions/runs/45643795824)

## 0.3.2 · Przebudowa Trasy 17

Testy wykonano w Godocie 4.7.2 Stable na Linuxie, w rendererze Compatibility z Mesa llvmpipe. Modele wygenerowano w Blenderze 4.3.2. Galeria zawiera 22 kadry z uruchomionej gry i plansz modeli, trzy ujęcia wariantów w tej samej scenie oraz porównanie z ujęciami z commitu `7ea8bf9`. [Galeria 0.3.2](screenshots/0.3.2/README.md)

| Próba | Wynik |
| --- | --- |
| Import projektu i start sceny | Zakończone bez błędów |
| Ekonomia, zapis i dochód offline | 63/63 |
| Ruch i rezerwacje stanowisk | 23/23 |
| Symulacja balansu | 46/46 |
| Pętla rozgrywki bez okna | 27/27 |
| Pętla rozgrywki w oknie | 36/36, w tym kliknięcie zakupu w nowym panelu etapów i ponowny odczyt zapisu |
| Geometria i animacje bez okna | 98/98 |
| Geometria i animacje w oknie | 119/119, wraz z zapisem 21 kadrów, ruchem klienta sklepu i obsługą w warsztacie |
| Trzy warianty stacji w oknie | 6/6, w tym zapis trzech kadrów |
| Zapis utworzony przez uruchomioną wersję 0.3.1 | Zachowane saldo, 11 diamentów, poziom 5 stacji, otwarty sklep, pracownik, język angielski i limit 30 FPS. Scena pokazała właściwe zadaszenie wczytanego poziomu. |
| APK debug | Pakiet `pl.krystiandevelopment.highwaytycoon`, wersja 0.3.2, kod 5, arm64-v8a i x86_64, min. API 24, cel API 36, podpis v2/v3 |

W 20-minutowym teście ruchu ukończono 253 obsługi we wszystkich ośmiu usługach. Sześć pojazdów odjechało bez obsługi. Nie wystąpiło awaryjne zwalnianie rezerwacji. W próbie okienkowej sprawdzono tankowanie, zatrudnienie, wypłatę, zakup ulepszenia i widok tabletowy w rzeczywistych kontrolkach.

### Geometria modeli

W tabeli podano liczbę indeksowanych trójkątów przed LOD. Każdy z trzech wariantów dachu ma własną geometrię. W wariantach Łuk, Przełęcz i Taras policzono odpowiednio 3 528, 6 288 i 6 448 trójkątów. Początkowa wiata ma 3 906 trójkątów.

| Model | 0.3.1 | 0.3.2 |
| --- | ---: | ---: |
| Otwarty sklep | 30 660 | 35 548 |
| Warsztat | 8 320 | 13 544 |
| Samochód miejski Sprint | 5 042 | 6 530 |
| Ciężarówka Cargo z naczepą | 9 502 | 14 090 |
| Kierowca | 7 636 | 8 188 |
| Drzewo liściaste | 2 284 | 2 752 |

### Koszt renderowania

Liczniki viewportu z tej samej maszyny. Zbliżenie w formacie telefonu używa ustawień kamery danej wersji. Pozostałe ujęcia zachowują wspólne kadry. Liczniki pozwalają porównać obciążenie sceny. Pomiar FPS, zużycia energii i instalacja APK na fizycznym Androidzie pozostają do wykonania.

| Ujęcie | Wywołania 0.3.1 | Wywołania 0.3.2 | Prymitywy 0.3.1 | Prymitywy 0.3.2 |
| --- | ---: | ---: | ---: | ---: |
| Start, 756 × 1344 | 271 | 282 | 92 229 | 96 821 |
| Mapa za dnia, 1440 × 960 | 360 | 373 | 102 061 | 99 673 |
| Stacja nocą, 1440 × 960 | 306 | 313 | 111 751 | 108 737 |
| Rozbudowany kompleks, 1728 × 1010 | 464 | 478 | 117 415 | 124 355 |

Lokalny APK ma 68 812 692 bajty. SHA-256 pliku to `1105c169e28b970c155ec3743eb162d199627b94581d2c8507a6e9a72e2dced8`. Certyfikat jest zgodny z lokalnym testowym APK 0.3.1. Zweryfikowano integralność archiwum i wyłączenie galerii z eksportu.

### APK z GitHuba

Pakiet pobrany z wydania `v0.3.2` zbudowanego z commitu `8cc68eb` ma 68 812 692 bajty. SHA-256 `0f45b22dc21ca33b992be26342f9ece590476ba4fe14e87b04d09a409ed51fc6` zgadza się z sumą publikacji. `apksigner` potwierdził v2 i v3, a manifest wskazuje wersję 0.3.2, kod 5, architektury arm64-v8a i x86_64 oraz brak uprawnienia do internetu. Wydanie ma nowy certyfikat debug. Android wymaga zgodnego certyfikatu przy aktualizowaniu wcześniej zainstalowanej kompilacji. [Wydanie GitHub](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/tag/v0.3.2) · [Przebieg GitHub Actions](https://github.com/kogonowski52-png/HighwayBusinessTycoon/actions/runs/45597974439)

## 0.3.1 · Modernizacja wizualna

Godot 4.7.2 Stable, Blender 4.3.2 oraz Mesa llvmpipe z rendererem Compatibility. Zrzuty pochodzą z uruchomionej sceny, plansz modeli i testu sterowanego kliknięciami. Przejrzano widoki dzienny, nocny, telefon, tablet i rozbudowany kompleks. W drugiej iteracji skorygowano import kolorów GLB i jasność materiałów. Kolejna próba sprawdziła połączenia nasypów z terenem oraz grupowanie dachów.

| Weryfikacja | Wynik |
| --- | --- |
| Import projektu i uruchomienie GL Compatibility | Zakończone |
| Ekonomia, zapis i dochód offline | 63/63 |
| Ruch i rezerwacje stanowisk | 23/23 |
| Symulacja balansu z raportem | 46/46 |
| Pętla rozgrywki bez okna | 26/26 |
| Pętla rozgrywki w oknie z kliknięciami, myjnią, obsługą TIR i tabletem | 34/34 |
| Test oprawy i progów dachów bez okna | 90/90 |
| Test oprawy z zapisem 16 kadrów z silnika | 106/106 |
| Porównanie kamery w trzech ustawieniach | 3/3 |
| APK debug 0.3.1 | Podpis v2/v3, arm64-v8a i x86_64, portret, min. API 24, cel API 36 |

W 20-minutowym teście ruchu ukończono 253 obsługi we wszystkich ośmiu usługach. Sześć pojazdów zrezygnowało lub ominęło obsługę. Automatyczne odblokowanie rezerwacji nie było potrzebne. Test sceny potwierdził wybór stanowiska, tankowanie, zakup ulepszenia, zatrudnienie, uruchomienie myjni na rzeczywistym kliencie, zmianę języka, tryb 30 FPS i odczyt zapisu.

### Koszt renderowania

Liczniki viewportu z tej samej maszyny testowej. Zbliżenie startowe używa kamery wybranej dla każdej wersji. Ujęcia dzienne mapy i nocne stacji używają tych samych kadrów porównawczych.

| Ujęcie | Wywołania przed | Wywołania po | Prymitywy przed | Prymitywy po |
| --- | ---: | ---: | ---: | ---: |
| Start gry, 756 × 1344 | 301 | 271 | 86 799 | 92 229 |
| Mapa dzienna, 1440 × 960 | 395 | 360 | 94 345 | 102 061 |
| Stacja nocą, 1440 × 960 | 350 | 306 | 106 973 | 111 751 |
| Pełna rozbudowana mapa, 1728 × 1010, przed i po grupowaniu dachów | 656 | 464 | 135 263 | 117 415 |

Tryb oszczędny ogranicza lokalne źródła światła do trzech, upraszcza emitery, wyłącza animację traw i szyldów oraz zmniejsza skalę obrazu 3D. Wyniki wydajności i instalacji na fizycznym Androidzie wymagają urządzenia.

APK ma 66 243 265 bajtów. SHA-256 pliku to `f0bf9651a04ba58a731b3f108bb3ff2b687da8cdfdc58f3ed69230f44143405f`. Kolaż i galeria są wyłączone z eksportu. APK z tej próby ma podpis debug wygenerowany w środowisku lokalnym. Android wymaga zgodnego podpisu przy aktualizacji pakietu z wydania 0.3.0 pobranego z GitHuba.

[Zrzuty z silnika](screenshots/README.md) · [Ocena wizualna](ART_DIRECTION.md)

## 0.3.0 · Kompleks Idle Tycoon

Środowisko używało Godot 4.7.2 Stable na Debianie i OpenGL Compatibility z Mesa llvmpipe. Test sceny głównej korzysta z własnego pliku profilu, wykonuje kliknięcia w prawdziwe kontrolki i ogląda działające modele usług.

| Zestaw | Wynik |
| --- | --- |
| Ekonomia, pracownicy, karty, wydarzenia i zapis | 63/63 |
| Ruch, 19 stanowisk i rezerwacje | 23/23 |
| Symulacja bez płatności, trzy ziarna i sześć horyzontów | 46/46 |
| Pętla gry bez okna | 26/26 |
| Pętla gry w oknie, w tym zdjęcia i układ tabletu | 34/34 |
| Regresja oprawy i światła bez okna | 52/52 |
| Eksport APK debug 0.3.0 | Podpis v2/v3 zweryfikowany, arm64-v8a i x86_64, bez uprawnienia do internetu |
| Kompilacja i publikacja APK debug przez GitHub Actions | Pobrano APK z wydania `v0.3.0`. Zgodność SHA-256, podpis v2/v3, wersja i obie architektury potwierdzone. [Przebieg](https://github.com/kogonowski52-png/HighwayBusinessTycoon/actions/runs/45584178197) |
| Kompilacja opcjonalnego modułu reklamowego | Gradle 8.13 zakończył `assembleRelease` i wytworzył AAR |
| Testowy eksport Android z reklamą | Gradle z szablonu Godot zapakował moduł, a w podpisanym APK sprawdzono rejestrację wtyczki, oba testowe identyfikatory i uprawnienie do internetu |
| Działanie na fizycznym Androidzie | Próba instalacji, wyświetlenie reklamy i pomiar FPS wymagają urządzenia |

W 20-minutowej próbie ruchu obsłużono **253 klientów** we wszystkich ośmiu usługach. Sześciu klientów zrezygnowało lub odjechało bez obsługi. Maksymalnie sześć pojazdów zajmowało dwie kolejki. Po odcięciu przyjazdów każdy pojazd opuścił teren, a wszystkie rezerwacje zostały zwolnione bez interwencji awaryjnej. Osobny test z celową przeszkodą potwierdził zwolnienie zablokowanego wjazdu.

Test zapisu obejmuje stare profile 0.1–0.2, wartości 200-cyfrowe, powrót z pliku tymczasowego po przerwanym zapisie, kopię po uszkodzeniu pliku głównego oraz ochronę nowszego schematu. Test offline sprawdza limit ośmiu godzin, powtarzane i cofnięte czasy, weryfikację monotoniczną oraz jednokrotne przyjęcie potwierdzenia nagrody.

[Galeria rozgrywki](docs/gameplay-0.3.0/README.md) · [Raport symulacji](docs/balance-0.3.0.md)

## 0.2.0 · Przebudowa oprawy

Godot 4.7.2 Stable, Blender 4.3.2 i Mesa llvmpipe z rendererem Compatibility. Przejrzano zbliżenia oraz przebieg gry w trybach telefonu i tabletu.

| Weryfikacja | Wynik |
| --- | --- |
| Import zasobów z nowymi scenami GLB i start sceny głównej | Zakończone |
| Test rozgrywki i zapisu bez okna | 24/24 |
| Test rozgrywki w oknie, w tym układ tabletowy | 29/29 |
| Testy oprawy bez okna | 52/52 |
| Testy oprawy w oknie | 67/67, w tym 15 zapisanych zrzutów |
| Eksport i podpis debug Androida | 0.2.0, min. API 24, cel 36, v2/v3, arm64-v8a i x86_64 |
| Zawartość APK | 56 importów GLB, katalog pojazdów, orientacja pionowa, bez uprawnienia do internetu |
| Pomiar FPS i uruchomienie Androida na sprzęcie | Niewykonane w środowisku chmurowym |

Testy oprawy sprawdzają światła i kierunkowskazy, obrót kół, obecność 20 modeli, szkielet i dziewięć animacji dla każdej roli, pozycję kończyny w biegu, wąż przy tankowaniu, cztery ustawienia światła, cykl wody i piany oraz osobny moduł na każdym poziomie. Zapisy są izolowane od profilu gracza. Test awaryjnego zapisu odtwarza spodziewany komunikat parsera. Sterownik wirtualny zgłasza brak zmiany V-Sync.

## Pomiar sceny

| Kadr renderera Compatibility | Wywołania rysowania | Przetworzone prymitywy |
| --- | ---: | ---: |
| Stacja na telefonie 756 × 1344, dzień | 393 | 103 925 |
| Cała lokalizacja 1440 × 960, dzień | 506 | 125 125 |
| Stacja i część otoczenia 1440 × 960, noc | 470 | 151 065 |

Instancje kół i przewodów ograniczyły liczbę wywołań w porównaniu z pierwszym renderem tego etapu. Import Godota ma włączone generowanie geometrii LOD. Profil 30 FPS obniża rozdzielczość renderu 3D do 80%, pozostawiając HUD w pełnej rozdzielczości i ograniczając emitery oraz lokalne światła. Liczniki viewportu opisują obciążenie sceny na Linuxie. Wydajność GPU i zużycie energii na telefonie wymagają osobnego pomiaru.

[Galeria z silnika](docs/art-gallery/README.md) · [Ocena modeli i materiałów](ART_DIRECTION.md)

## Weryfikacja 0.1.0 · Pierwsza grywalna stacja

Testy wykonano w Godot 4.7.2 Stable na Debianie 13. Tryb okienkowy korzystał z renderera Compatibility i Mesa llvmpipe pod Xorg.

| Sprawdzenie | Wynik |
| --- | --- |
| Import zasobów i uruchomienie sceny głównej | Zakończone |
| `godot --headless --path . --script tests/station_smoke.gd` | 24/24 |
| Test okienkowy z odczytem renderu viewportu | 29/29, w tym cztery zapisane PNG i sprawdzenie przycisków na tablecie |
| Android SDK Build Tools 36.0.0, Java 21, eksport debug | Kod wyjścia 0 |
| Podpis debug, identyfikator pakietu, orientacja, ABI i uprawnienia | Podpis v2/v3 poprawny, pakiet `pl.krystiandevelopment.highwaytycoon`, portret, arm64-v8a i x86_64, bez uprawnienia do internetu |
| Instalacja na Androidzie, próba na iOS i wydajność 60 FPS na urządzeniu | Niewykonane, brak podłączonego urządzenia i emulatora |

Test wykonuje kliknięcia głównych przycisków, przejazd klientów, odmowę ponownego rozpoczęcia tankowania w trakcie obsługi, animację i postęp tankowania, wypłatę, zakup wszystkich poziomów, limit ulepszeń, zmianę języka i trybu FPS oraz ponowny odczyt stanu. Uszkodzenie testowego pliku zapisu celowo wywołuje komunikat parsera i potwierdza wczytanie kopii. Sterownik wirtualnego ekranu zgłasza brak zmiany trybu V-Sync.

### Zrzuty z wersji 0.1.0

- [Stacja po uruchomieniu](docs/screenshots/01-stacja.png)
- [Tankowanie w toku](docs/screenshots/02-tankowanie.png)
- [Ulepszenie i wersja angielska](docs/screenshots/03-upgrade-en.png)
- [Poziom 5 w układzie tabletowym 3:4](docs/screenshots/04-tablet.png)
