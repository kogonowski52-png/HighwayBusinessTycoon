# Stacja Północ · etap 11

[Film z rozgrywki](rozgrywka.mp4) · [Sprint](po/q2/04-auto.png) · [Kierowca](po/q2/05-klient.png) · [Noc](testy/comfort/01-noc.png) · [Wyniki zestawów](readme-tests.txt)

Gałąź `feature/northpoint-first-customer` wychodzi z `feature/northpoint-premium` w stanie `8f0c99c`. Zakres obejmuje pierwszy plan Stacji Północ i widoczny fragment otoczenia. Pozostały dotychczasowe zasady obsługi i cen, miejsca kół, trasy, format zapisu, HUD, ustawienia jakości i wydania. Nie zmieniano pozostałych regionów ani monetyzacji. Bez APK, publikacji i scalenia.

## Co widać na obrazach

| Profil | Scena | 8f0c99c | Etap 11 |
|---|---|---|---|
| 1 | Oczekiwanie | [Przed](przed/q1/01-start.png) | [Po](po/q1/01-start.png) |
| 1 | Tankowanie | [Przed](przed/q1/02-tankowanie.png) | [Po](po/q1/02-tankowanie.png) |
| 1 | Zapłata | [Przed](przed/q1/03-zaplata.png) | [Po](po/q1/03-zaplata.png) |
| 2 | Oczekiwanie | [Przed](przed/q2/01-start.png) | [Po](po/q2/01-start.png) |
| 2 | Tankowanie | [Przed](przed/q2/02-tankowanie.png) | [Po](po/q2/02-tankowanie.png) |
| 2 | Zapłata | [Przed](przed/q2/03-zaplata.png) | [Po](po/q2/03-zaplata.png) |

![Pierwszy klient w grze](po/q1/01-start.png)

- W wersji bazowej kanciaste słupki, ostre przejście od dachu do szyb oraz słabo widoczna twarz występują w obu profilach. Przy wyższej rozdzielczości gładszy jest sam kontur. Zmiana modelu i kąta obserwacji poprawia sylwetki w obu rozmiarach.
- Pierwsze zlecenie ma `model_id=sprint`, wariant lakieru 0. Nowe nadwozie ma łukowe nadkola, zaokrąglone szyby, odblaski, zderzaki, osobne reflektory i wlew. Nowy klient w bluzie, dżinsach i czapce ma brwi, rumieńce i uśmiech. Przed zatrudnieniem obsługi sam tankuje po dotknięciu przycisku.
- Profil wiaty łączy ciemną zieleń z kremowym brzegiem i bursztynowym znakiem. Dystrybutor ma ruchomy wskaźnik. Półki pod dachem są dekoracją. Sklep za wiatą pozostaje osobną inwestycją. Jasne płyty placu odcinają się od jezdni. Przy kołach, butach i pompie są miękkie cienie. Świerki, krzewy i kwiaty korzystają z instancjonowania.
- Po porównaniu z `wzor-start` z załączonego przeglądu poprawiono kąt kamery, oprawy reflektorów, styki z podłożem, wąż i ułożenie ręki. Zmieniono też cel najazdu kamery przy ulepszaniu oraz ujęcia diagnostyczne. W ciemności włączają się reflektory i podświetlenia.
- Różnice względem makiety pozostają widoczne w uproszczonej roślinności, połysku szyb, kształcie reflektorów i proporcjach. Kadr obejmuje istniejący plac i ruch drogowy. Nie ma widoku mostu nad rzeką ani pasażerki wychylonej z auta. Pozostawiono rzeczywiste 120 zł, samouczek i dotychczasową kartę. W profilu 1 widać schodki na cienkich krawędziach.

Trzy główne pary pokazują działający interfejs. Pliki 04 i 05 to dodatkowe ujęcia diagnostyczne. W serii bazowej pozostawał w nich pasek samouczka. W nowych kadrach ukryto HUD i pasek oraz przesunięto kamerę, by drzewa nie zasłaniały sylwetki. Plik 06 przedstawia noc po zapłacie. Oddzielny [nocny test tankowania](testy/comfort/02-tankowanie.png) korzysta z trybu oszczędnego.

## Testy i nagranie

- Import Godota 4.7.2 zakończył się pomyślnie. W trakcie etapu uruchomiono 26 podstawowych zestawów z README oraz 15 testów zaplecza. Po korektach powtórzono testy stacji, galerii, wydajności, dotyku i inwentaryzacji.
- `northpoint_acceptance` w oknie 47/47. Poziomy [1](testy/northpoint_acceptance/04-fuel-001.png), [2](testy/northpoint_acceptance/04-fuel-002.png), 3, 4, [5](testy/northpoint_acceptance/04-fuel-005.png), [14](testy/northpoint_acceptance/04-fuel-014.png), [15](testy/northpoint_acceptance/04-fuel-015.png), [dwa równoczesne tankowania](testy/northpoint_acceptance/06-two-bays.png), zakup ×10, MAX, PL i EN oraz ponowne otwarcie zapisu. Kwoty w tych próbach obejmują testowe doładowanie potrzebne do sprawdzenia wysokich poziomów.
- `mobile_input_window` w oknie 72/72. Test obejmuje między innymi dostęp do sklepu za dachem, przewijanie, budowę i gest zoomu. `--comfort` 6/6. W trybie oszczędnym klient od razu przyjmuje pozycję tankowania, a własny zoom przechodzi przez zapłatę i zakup.
- `northpoint_save` 5/5. Odczytano kopię syntetycznego zapisu beta.2 z `5a5108e`, obejmującego 12 regionów, aktywną flotę, portfel i postęp. Stan porównano przed i po ponownym zapisaniu. Testy używają odrębnych ścieżek.
- Godot Movie Maker, 720 × 1280, 293 klatek, 24 kl./s, 12,21 s, MP4 bez dźwięku i cięć. Skrypt testowy przestawia startowe zlecenie z pompy na początek trasy i prowadzi kamerę za autem. Wyłącza dopływ kolejnych zleceń. W zwykłej grze klient nadal zaczyna przy dystrybutorze. Nie doładowano portfela. Zdarzenia dotykowe aktywują przyciski „Tankuj” i „Ulepsz”. 120 zł + 35 zł − 155 zł = 0 zł. Gra przechodzi z poziomu 1 na 2, następuje jeden wyjazd bez awaryjnego odzyskania pojazdu.
- W 64 klatkach obsługi sprawdzono widoczność przewodu i pistoletu, odległość od wlewu poniżej 5 mm oraz po trzy punkty każdego odcinka węża. Żaden badany punkt nie znalazł się wewnątrz przybliżonych obrysów pompy i auta. To test próbkowany dla pierwszego Sprinta. Nie obejmuje dokładnej kolizji siatek każdego pojazdu.

## Wydajność

| Profil | Wersja | Wywołania rysowania, mediana | MEMORY_STATIC, MiB | p95 klatki, ms | Mediana, kl./s |
|---|---|---:|---:|---:|---:|
| 1 | przed | 221 | 83,93 | 156,68 | 9,29 |
| 1 | po | 255 | 84,26 | 391,00 | 6,64 |
| 2 | przed | 220 | 83,80 | 1909,46 | 0,96 |
| 2 | po | 231 | 84,12 | 1718,11 | 0,84 |

Profil 1 miał p95 156,68 ms przed zmianą i 391,00 ms po zmianie (+149,5%). Profil 2 miał p95 1909,46 ms przed zmianą i 1718,11 ms po zmianie (-10,0%). W profilu 2 mediana klatek na sekundę spadła mimo niższego p95. W obu profilach wzrosła liczba wywołań rysowania i pamięć statyczna. W trakcie korekt zmniejszono geometrię kół, krzewów i kwiatów, zgrupowano cienie oraz uproszczono obliczenia dla matowych liści.

Profil 1 ma 540 × 960, rzeczywiste `scaling_3d_scale` 0,88 oraz `msaa_3d` 0. Profil 2 ma 1080 × 1920, skalę 1,00 i `msaa_3d` 1 (MSAA 2×). W obu profilach danej wersji zgadzają się zapis startowy, transformacja kamery, rozmiar logiczny 1080 × 1920, ziarno 68427, dzień i pogoda. Pomiędzy wersjami zmieniło się kadrowanie pierwszego planu. Na starszym kodzie użyto tego samego scenariusza pomiarowego. Ustawienia profilu dotyczą wyłącznie prób.

Pomiary z Linuksa w chmurze. AMD EPYC 9V74, limit czterech CPU i 32 GiB RAM, Xvfb, GL Compatibility, Mesa 25.0.7, llvmpipe LLVM 19.1.7. Sterownik nie obsługuje zmiany V-Sync. Przed próbką odczekano 10 klatek. Mierzono zegarem rzeczywistym 72 kolejne odstępy po renderowaniu przy tankowaniu, po jednym kroku gry 1/60 s. Użyto `--fixed-fps 24` dla powtarzalnego kroku animacji. Wartość p95 odpowiada 69. uporządkowanej próbce. Pamięć statyczna Godota to pojedynczy odczyt po próbie. Nie obejmuje całego procesu ani VRAM.

Każda para to pojedynczy przebieg na współdzielonym CPU z renderowaniem programowym. Ruch drogowy, widoczność obiektów i obciążenie maszyny wpływają na wynik. 24 kl./s filmu to tempo odtwarzania. Nie mierzono wydajności, pamięci GPU, nagrzewania, zużycia baterii ani instalacji aktualizacji na telefonie. Nie powtarzano historycznych galerii i nagrań innych regionów ani prób sklepów produkcyjnych.

## Odtworzenie

Modele są dostarczone w GLB. Ich odtworzenie ze źródeł wymaga Blendera 4.3.2. Po opcjonalnym poleceniu `blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- first_customer` należy zaimportować zasoby. Podglądy wiat odświeża `godot --path . --script tools/art/render_canopies.gd` i ponowny import.

Ustaw `FIXTURE` na katalog poza projektem z wynikiem `tests/northpoint_save.gd -- --baseline --fixture-dir=...` na bazie beta.2. Dla pary bazowej użyj skryptu okienkowego z etapu 11 na kodzie 8f0c99c w osobnym katalogu. Do filmu użyto odrębnej kopii projektu z oknem 720 × 1280, ponieważ Movie Maker korzysta z rozmiaru okna zapisanego w konfiguracji przy starcie. Zwykłe uruchomienie nie wymaga tych testów.

```sh
out="$(mktemp -d)"
godot --headless --editor --import --path . --quit
godot --path . --fixed-fps 24 --script tests/northpoint_window.gd -- --customer --capture-dir="$out/q1"
godot --path . --fixed-fps 24 --script tests/northpoint_window.gd -- --customer --high --capture-dir="$out/q2"
godot --path . --fixed-fps 24 --script tests/northpoint_window.gd -- --comfort --capture-dir="$out/comfort"
godot --path . --fixed-fps 10 --script tests/northpoint_acceptance.gd -- --capture-dir="$out/northpoint_acceptance"
godot --path . --fixed-fps 10 --script tests/mobile_input_window.gd -- --capture-dir="$out/mobile_input_window"
godot --headless --path . --script tests/northpoint_save.gd -- --fixture-dir="$FIXTURE"
mkdir -p "$out/movie"
cp -R .godot assets scripts scenes localization tests project.godot addons data "$out/movie/"
printf '[display]\nwindow/size/window_width_override=720\nwindow/size/window_height_override=1280\n' > "$out/movie/override.cfg"
godot --path "$out/movie" --write-movie "$out/film.avi" --fixed-fps 24 --script tests/northpoint_arrival.gd
ffmpeg -i "$out/film.avi" -an -crf 15 -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$out/rozgrywka.mp4"
```
