# Stacja Północ · pierwsza wypłata i rozbudowa

[Film po zmianach](po/start.mp4) · [Film przed zmianami](przed/start.mp4) · [Pierwsza wypłata](po/start/03-zaplata.png) · [Ponowne wczytanie](testy/northpoint_upgrade/en-reload.png) · [Wyniki testów](testy/wyniki.txt)

## Co daje pierwsze ulepszenie

| Poziom 1 | Poziom 2 |
| --- | --- |
| ![Po wypłacie, przed zakupem](testy/northpoint_upgrade/poziom-1.png) | ![Podświetlany znak i sześć lamp po zakupie](testy/northpoint_upgrade/poziom-2.png) |

W tej parze Godot zatrzymał symulację po odjeździe Sprinta. Test porównał położenie, orientację i szerokość kamery 7,97 przed zapisaniem zrzutów. W obu ujęciach widać jeden dystrybutor. Po zakupie na wiacie pojawiają się kompas i sześć lamp. Krótki impuls znaku zastępuje najazd na posadzkę. [Widok nocny](testy/northpoint_upgrade/poziom-2-noc.png) i [stan po wczytaniu w trybie oszczędnym](testy/northpoint_upgrade/en-reload.png) pokazują trwałą zmianę.

| Profil 1 · etap 11 | Profil 1 · etap 12 |
| --- | --- |
| ![Licznik na 153 zł](przed/profil1-1/03-zaplata.png) | ![Licznik na 155 zł](po/profil1-1/03-zaplata.png) |

Do czytelnej ceny i ikony dochodzi skrócona wskazówka z numerem kroku, bieżącym zarobkiem i funkcją pomijania samouczka. Podczas pracy miejsce polecenia zajmuje procent tankowania. Karta zachowuje dochód, Etapy, zamknięcie i dolny pasek. Wyżej widać teraz więcej placu. [Początek przed zmianą](przed/profil1-1/01-start.png) i [po zmianie](po/profil1-1/01-start.png) pokazują też prześwit między świerkami. Względem makiety nadal różnią się perspektywa, odległe budynki, roślinność i obsada sceny. Obrazy porównawcze w repozytorium pochodzą z silnika.

## Dwie rozgrywki od czystego startu

Bazą jest `8b35dc9c10fe46bb72b5b77e0e281b18c5ae0b89`. Dwa osobne profile, ekran tytułowy, domyślne okno 486 × 864, profil 2, skala 3D 1,0 i normalny zegar symulacji. Skrypt `tests/northpoint_start.gd` podaje ścieżkę nowego zapisu i wysyła dotknięcia w środki przycisków Graj, Tankuj, Ulepsz i ponownie Tankuj. Gra sama ustala dzień, pogodę, ruch, model auta, stan konta i kadr. Oba filmy są ciągłe, bez dźwięku. Godot Movie Maker zapisywał klatka po klatce przy 20 kl./s. Kodowanie MP4 zachowuje tempo i wszystkie klatki. Czasy odnoszą się do filmu, a start nie mierzy czasu ładowania na telefonie.

| Zdarzenie lub odstęp | Przed | Po |
| --- | ---: | ---: |
| Tankuj od początku filmu | 1,15 s | 1,15 s |
| Tankuj od dotknięcia Graj | 0,35 s | 0,35 s |
| Pierwsza zapłata | 4,80 s | 4,80 s |
| Zakup poziomu 2 | 5,90 s | 5,90 s |
| Drugie auto gotowe | 8,55 s | 8,55 s |
| Od wypłaty do drugiego auta | 3,75 s | 3,75 s |
| Od zakupu do drugiego auta | 2,65 s | 2,65 s |
| Druga zapłata | 11,75 s | 11,75 s |

W pierwszej klatce stacji gracz może już obsłużyć Sprinta. Drugie auto przyjechało naturalnie. W pierwszej sesji był to kolejny Sprint, w końcowej Meridian. Losowy typ klienta może zmienić wysokość drugiej zapłaty. [Pierwszy kadr](po/start/01-start.png) · [Tankowanie](po/start/02-tankowanie.png) · [Zakup](po/start/05-ulepszenie.png) · [Drugi klient](po/start/07-klient.png) · [Obsługa](po/start/08-obsluga.png) · [Druga zapłata](po/start/09-zaplata.png)

## Zgodność salda z zakupem

Pierwszy rachunek to **120 zł + 35 zł = 155 zł**. Po zakupie za 155 zł zostaje **0 zł**. Weryfikacja obejmuje każdą wyrenderowaną klatkę od wypłaty do następnego rozliczenia. [Dziennik przed zmianą](przed/start/frames.csv) · [Dziennik po zmianie](po/start/frames.csv). Numery klatek zaczynają się od zera.

| Zdarzenie | Wcześniej | Teraz |
| --- | --- | --- |
| Aktywny zakup, klatki 96–101 | 132, 141, 147, 151, 153, 154 zł | 155 zł od klatki 96 |
| Po wydatku, klatki 118–123 | 102, 62, 35, 17, 7, 2 zł | 0 zł od klatki 118 |
| Liczba rozbieżnych klatek w tym przedziale | 12 | 0 |

Kiedy przychód odblokowuje ulepszenie, portfel od razu pokazuje wartość końcową i podświetla ją kolorem. Zakup przerywa poprzednią animację. W trybie ograniczonego ruchu zmiana jest statyczna. Wpływy, które nie odblokowują zakupu, nadal mogą być odliczane przez 0,38 s. Dotyczy to drugiego rachunku poniżej ceny poziomu 3.

## Profil 1 · tankowanie pierwszego auta

Godot 4.7.2 stable, OpenGL 4.5 Compatibility, Mesa 25.0.7, llvmpipe LLVM 19.1.7, Xvfb. Host AMD EPYC 9V74, limit kontenera 4 CPU i 32 GiB. To pomiar programowy na współdzielonym komputerze. Na fizycznym Androidzie nie sprawdzano płynności, zużycia energii, pamięci GPU ani obsługi dotyku.

Każdy wiersz pochodzi z osobnego procesu. Ta sama scena i kamera o szerokości 7,03, Sprint, ziarno 68427, dzień, bezchmurnie, 540 × 960, skala 3D 0,88 bez MSAA. Test `northpoint_window.gd -- --customer` rozpoczyna pomiar po 0,85 s tankowania i 10 rozgrzewkowych klatkach. Pobiera 72 odstępy czasu rzeczywistego między kolejnymi sygnałami `frame_post_draw`, przesuwając symulację o 1/60 s na próbkę. Wywołania rysowania pochodzą z widoku gry. Pamięć to odczyt `Performance.MEMORY_STATIC` Godota po próbce. Profil domyślny i rozdzielczości pozostały bez zmian.

| Wersja i próba | Mediana wywołań | p95 klatki [ms] | Mediana kl./s | Pamięć statyczna [MiB] |
| --- | ---: | ---: | ---: | ---: |
| [Przed · 1](przed/profil1-1/benchmark.json) | 255 | 403,916 | 4,87 | 84,249 |
| [Przed · 2](przed/profil1-2/benchmark.json) | 255 | 368,115 | 5,18 | 84,252 |
| [Przed · 3](przed/profil1-3/benchmark.json) | 255 | 284,608 | 5,82 | 84,252 |
| [Po · 1](po/profil1-1/benchmark.json) | 241 | 155,864 | 9,29 | 85,665 |
| [Po · 2](po/profil1-2/benchmark.json) | 241 | 213,493 | 7,21 | 85,665 |
| [Po · 3](po/profil1-3/benchmark.json) | 241 | 161,885 | 8,98 | 85,665 |

Mediana wywołań rysowania spadła z 255 do 241 (−5,5%). Mediana trzech wartości p95 zmieniła się z 368,115 do 161,885 ms (-56,0%). Mediana pamięci statycznej wzrosła o 1,41 MiB. Nowe siatki, ikony oraz materiały zajmują dodatkową pamięć. Pomiar obejmuje całą grę i nie izoluje kosztu każdego zasobu. Rozrzut p95 na współdzielonym CPU ogranicza dokładność porównania.

[Diagnostyka przed zmianą](przed/teren.txt) · [Po zmianie](po/teren.txt) · [Droga przed zmianą](przed/droga-14.png) · [Droga po zmianie](testy/northpoint_acceptance/04-fuel-014.png)

Węża nie uproszczono geometrycznie. Jego 11 odcinków obsługuje jeden MultiMesh. Trzy cienie kontaktowe tworzą drugą grupę. Osobna inspekcja na początku tankowania policzyła zasoby materiałów w widocznych węzłach siatek, także poza kadrem. Liczba materiałów stacji pozostała na poziomie 15, efektów na poziomie 1, a ruchu spadła z 21 do 17. Liczba węzłów rysujących siatki stacji spadła z 12 do 10, efektów z 11 do 1. Gracz może oddalać kamerę i przesuwać widok, dlatego zachowano detale dalszego planu.

### Dodatkowe próby naprzemienne

Wynik p95 zmieniał się w czasie. Dla kontroli wykonano dodatkowe trzy pary na końcowych wersjach. W każdej parze po procesie z bazą uruchomiono świeży proces z etapem 12. Do odtworzenia bazy służyły źródła i modele z archiwum Git tego samego commitu 8b35dc9. Warunki i skrypt pomiarowy pozostały takie jak wyżej.

| Wersja i próba | Mediana wywołań | p95 klatki [ms] | Mediana kl./s | Pamięć statyczna [MiB] |
| --- | ---: | ---: | ---: | ---: |
| [Przed · 1](pary/1-przed/benchmark.json) | 255 | 240,375 | 7,72 | 84,259 |
| [Po · 1](pary/1-po/benchmark.json) | 241 | 182,261 | 8,38 | 85,665 |
| [Przed · 2](pary/2-przed/benchmark.json) | 255 | 160,637 | 8,75 | 84,259 |
| [Po · 2](pary/2-po/benchmark.json) | 241 | 235,005 | 7,59 | 85,665 |
| [Przed · 3](pary/3-przed/benchmark.json) | 255 | 326,865 | 5,57 | 84,259 |
| [Po · 3](pary/3-po/benchmark.json) | 241 | 198,333 | 8,06 | 85,665 |

W próbach naprzemiennych mediana p95 wyniosła 240,375 ms przed zmianą i 198,333 ms po zmianie. W obu seriach każda próba starszej wersji dała 255 wywołań rysowania, a każda próba nowej wersji 241. Wyniki czasowe zależą także od obciążenia maszyny. W jednej z trzech par naprzemiennych p95 wzrosło z 160,637 do 235,005 ms mimo mniejszej liczby wywołań. Pojedynczy przebieg nie rozstrzyga, jak duży wpływ miały zmienne warunki pracy CPU i koszt geometrii oraz materiałów. Potrzebny jest pomiar na urządzeniu docelowym.

Pełne dane wcześniejszej serii roboczej sprzed ostatniej korekty modeli

| Wersja i próba | Mediana wywołań | p95 klatki [ms] | Mediana kl./s | Pamięć statyczna [MiB] |
| --- | ---: | ---: | ---: | ---: |
| [Robocza · 1](robocze/profil1-1.json) | 241 | 236,454 | 7,52 | 85,659 |
| [Robocza · 2](robocze/profil1-2.json) | 241 | 240,285 | 6,70 | 85,659 |
| [Robocza · 3](robocze/profil1-3.json) | 241 | 220,574 | 7,47 | 85,659 |

## Odbiór

- Import zakończony. Wszystkie 26 zestawów Godota z głównego bloku README i 15 testów zaplecza przeszło. Po ostatnich poprawkach aut powtórzono pięć zestawów dotyczących stacji, grafiki, kariery, prezentacji i wydajności. Audyt zasobów i lokalizacji przeszedł 4233/4233.
- W oknie graficznym próba wypłaty i rozbudowy przeszła 40/40, odbiór stacji 59/59, gesty i wybór sklepu 72/72, ograniczenie ruchu i zoom 6/6. Sprawdzono także poziomy 3 i 4, drugi dystrybutor od 15, dwa równoczesne tankowania, zakup ×10 i MAX.
- Zgodność z zapisem beta.2 przeszła 5/5. Test Sprinta objął 64 klatki tankowania. Brak próbek węża wewnątrz samochodu i pompy. Dla sześciu przebudowanych modeli test przeszedł 25/25. Odchylenie końcówki od wlewu w próbkach było mniejsze niż 1 mm. [Pine](testy/auta/pine.png) · [Coast](testy/auta/coast.png) · [Trail](testy/auta/trail.png) · [Regency](testy/auta/regency.png) · [Meridian](testy/auta/meridian.png) · [Crest](testy/auta/crest.png)
- Sterownik Xvfb zgłosił brak obsługi ustawienia V-Sync. Edytor zgłosił niedostępny katalog Android build-tools. Import zasobów i uruchomienia gry zakończyły się poprawnie. Nie testowano fizycznego telefonu ani czytnika ekranowego. Nie tworzono APK ani wydania.
- Powtórzono również pełny test prezentacji w oknie graficznym z aktywnym ruchem (52/52).

Dodatkowe próby techniczne są odrębne od nagrania. `northpoint_upgrade` używa trzech profili, rzeczywistych dotknięć, podwójnego naciśnięcia i ponownego odczytu. W parze zdjęć wyrównuje kamerę. `northpoint_acceptance` zasila konto testowe i steruje ruchem na potrzeby sprawdzenia progów i dwóch stanowisk. `northpoint_arrival` odtwarza dojazd w teście geometrii. `northpoint_road --cars` kolejno kieruje wybrane modele na stanowisko. Żaden z tych scenariuszy nie dostarcza klatek do filmów.

| Poziom | Dzień | Noc |
| --- | --- | --- |
| 1 | [Dzień](testy/northpoint_acceptance/04-fuel-001.png) | [Noc](testy/northpoint_acceptance/04-night-001.png) |
| 2 | [Dzień](testy/northpoint_acceptance/04-fuel-002.png) | [Noc](testy/northpoint_acceptance/04-night-002.png) |
| 5 | [Dzień](testy/northpoint_acceptance/04-fuel-005.png) | [Noc](testy/northpoint_acceptance/04-night-005.png) |
| 14 | [Dzień](testy/northpoint_acceptance/04-fuel-014.png) | [Noc](testy/northpoint_acceptance/04-night-014.png) |
| 15 | [Dzień](testy/northpoint_acceptance/04-fuel-015.png) | [Noc](testy/northpoint_acceptance/04-night-015.png) |

## Jak odtworzyć próby

Do nagrania i zrzutów potrzebne jest okno graficzne Godota. Ustaw `OUT` na osobny katalog poza projektem. Bazową sesję rejestrowano przed edycjami, z kopią skryptu nagrywającego poza drzewem projektu. Dla bazy dodaj `--baseline` za separatorem, aby zachować nagranie z wykrytymi rozbieżnościami. W końcowej wersji skrypt wypisuje również identyfikatory aut. Test zgodności otwiera kopię zapisu beta.2. Ustaw `FIXTURE` na katalog przygotowany przez `northpoint_save.gd` z opcją `--baseline` na wcześniejszej wersji.

```sh
godot --headless --editor --import --path . --quit
godot --path . --write-movie "$OUT/start.avi" --fixed-fps 20 --script tests/northpoint_start.gd -- --capture-dir="$OUT/start"
ffmpeg -i "$OUT/start.avi" -an -crf 15 -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$OUT/start.mp4"
for i in 1 2 3
do
  godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_window.gd -- --customer --capture-dir="$OUT/profil1-$i"
done
godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_upgrade.gd -- --capture-dir="$OUT/northpoint_upgrade"
godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_window.gd -- --comfort --capture-dir="$OUT/comfort"
godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_road.gd -- --customer --capture-dir="$OUT/teren"
godot --audio-driver Dummy --fixed-fps 5 --path . --script tests/northpoint_road.gd -- --customer --cars --capture-dir="$OUT/auta"
godot --audio-driver Dummy --fixed-fps 10 --path . --script tests/northpoint_acceptance.gd -- --capture-dir="$OUT/odbior"
godot --audio-driver Dummy --fixed-fps 10 --path . --script tests/mobile_input_window.gd -- --capture-dir="$OUT/dotyk"
godot --headless --path . --script tests/northpoint_save.gd -- --fixture-dir="$FIXTURE"
godot --headless --fixed-fps 24 --path . --script tests/northpoint_arrival.gd
```
