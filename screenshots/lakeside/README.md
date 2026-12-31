# Stacja Północ · sklep nad stawem

[Zakup, oddalenie i wybór obu lokali · MP4](nad-stawem.mp4) · [Klatki i zdarzenia](film/frames.csv) · [Surowe pomiary](profil/wyniki.csv)

| Etap 13 · 57778b8 | Etap 14 · sklep nad stawem |
|---|---|
| ![Etap 13, zakup](przed/market.png) | ![Etap 14, zakup](po/market.png) |
| ![Etap 13, noc](przed/night.png) | ![Etap 14, noc](po/night.png) |
| ![Etap 13, witryna](przed/hd/detail.png) | ![Etap 14, witryna](po/hd/detail.png) |

Wersje porównano w grze na tym samym etapie zmiany. Pierwsze ujęcie pochodzi z niezmodyfikowanego skryptu `northpoint_shift_profile.gd`. W obu wersjach pozostawiono rzeczywiste ceny, portfel, przyciski i powiadomienie. Ilustracja z galerii użytkownika znajduje się wyłącznie w przekazanym osobno porównaniu HTML.

1. Sklep ma zaokrąglony szyld, pasy z wywiniętą krawędzią, półki o różnej głębokości, słoiki i kartony. Odbicie w jednej płaszczyźnie witryny zależy od kierunku patrzenia. Nocą ramy oddzielają półki i wejście.
2. Chodnik z obniżonym przejściem łączy sklep i wiatę. Pod skrzynką, donicą, drzewami i budynkami widać cienie styku. Oznaczenia miejsc i przejścia pozostają na placu.
3. Na drugim planie widać obramowania dachów, okna i przerwę między drzewami nad wodą. Kolor tafli zmienia się z odległością od nieregularnej linii brzegowej. Delikatny ruch wody i roślin korzysta z istniejącego przełącznika ograniczonego ruchu.

Makieta ma bardziej szczegółowe liście, nieregularne odbicia i miększe światło. Różnice widać też w sylwetkach ludzi, samochodu i na krawędziach przy skali 0,88. W grze zachowano istniejące modele klienta, pracownika i aut, rzeczywistą wielkość HUD-u oraz lampy i kompas wiaty.

## Oryginalne zrzuty PNG

| Widok | Przed | Po |
|---|---|---|
| Start | [13](przed/start.png) | [14](po/start.png) |
| Pracownik | [13](przed/worker.png) | [14](po/worker.png) |
| Lokal z roletami | [13](przed/closed.png) | [14](po/closed.png) |
| Sklep otwarty | [13](przed/market.png) | [14](po/market.png) |
| Zbliżenie witryny | [13](przed/detail.png) | [14](po/detail.png) |
| Noc | [13](przed/night.png) | [14](po/night.png) |
| Deszcz | [13](przed/rain.png) | [14](po/rain.png) |
| Kamera gracza w trakcie zakupu | [13](przed/purchase.png) | [14](po/purchase.png) |
| Po zniknięciu komunikatu | [13](przed/settled.png) | [14](po/settled.png) |
| Ręczne oddalenie | [13](przed/wide.png) | [14](po/wide.png) |
| EN, 9∶20, ograniczony ruch | [13](przed/tall.png) | [14](po/tall.png) |
| Po wczytaniu | [13](przed/resume.png) | [14](po/resume.png) |
| Profil 2, 1080 × 1920, MSAA 2× | [Sklep](przed/hd/market.png) · [Pracownik](przed/hd/worker.png) | [Sklep](po/hd/market.png) · [Pracownik](po/hd/worker.png) |

Ujęcia kamery gracza pochodzą z osobnego przebiegu. Po zakupie kamera podjeżdża do lokalu na szerokość ok. 13, następnie wraca do 18,3 z miejscem na kartę u dołu. Pięć impulsów kółka myszy oddala ją do ok. 38,44. W sekwencji porównawczej oba zrzuty na wprost sklepu używają `JOINT = (-2.3, 1.28, -1.1)`, `OFFSET = (-3.2, 15, 28)` i szerokości 18,3.

## Film z działającej gry

Godot Movie Maker, 486 × 864, 15 kl./s, 26,07 s, MP4 H.264 bez dźwięku. Przebieg zaczyna się na nowym profilu. Film wycięto od sekundy przed zakupem, bez zmian tempa i bez cięć w środku. Wiersze CSV odnoszą się do całej zmiany. Pierwsza klatka wycinka ma numer 368 w pełnym nagraniu. Skrypt podaje dotknięcia przycisków i gest dwoma palcami. Gra steruje ruchem, kamerą, porą dnia i pogodą. Pracownik obsługuje auto w okolicy 2,60 s, a klient jest przy sklepie w okolicy 18,20 s. Dotknięcia sklepu i stacji następują w 19,67 s i 22,73 s. Ustawione 15 kl./s to tempo filmu, nie wynik wydajności.

| Klient przy sklepie | Pracownik przy dystrybutorze | Powrót z panoramy |
|---|---|---|
| ![Zakupy](film/shopper.png) | ![Pracownik](film/worker.png) | ![Powrót](film/return.png) |

[Wybrany sklep](film/market.png) · [Wybrana stacja](film/fuel.png) · [Log Movie Maker](film/run.txt)

## Koszt w chmurze

Godot 4.7.2, Compatibility, Mesa 25.0.7, llvmpipe LLVM 19.1.7, 256 bitów. Rozdzielczość 540 × 960, profil 1, skala 3D 0,88, MSAA wyłączone. Ziarno 68427, zegar 1795770000, bezchmurny dzień, krok symulacji 1/24 s. Czasy pochodzą z zegara rzeczywistego. Każda próba ma 10 klatek rozgrzewki i 40 próbek. p95 to 38. czas po uporządkowaniu rosnąco. Wywołania oznaczają medianę widocznych wywołań rysowania, pamięć to `MEMORY_STATIC` w MiB. Każda para obejmuje osobny proces dla etapu 13, następnie osobny dla 14. We wszystkich sześciu przebiegach porównano też macierze kamer.

| Scena | Etap | p95 · 1 | p95 · 2 | p95 · 3 | Mediana p95 | Wywołania | MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Start | 13 | 345,921 | 434,678 | 427,212 | 427,212 | 237 | 85,31 |
| Start | 14 | 319,720 | 452,371 | 278,768 | 319,720 | 232 | 84,86 |
| Pracownik | 13 | 382,061 | 320,623 | 323,436 | 323,436 | 256 | 93,19 |
| Pracownik | 14 | 323,620 | 347,340 | 331,395 | 331,395 | 251 | 92,80 |
| Sklep | 13 | 417,621 | 268,488 | 398,434 | 398,434 | 344 | 101,45 |
| Sklep | 14 | 294,288 | 258,446 | 342,731 | 294,288 | 326 | 101,07 |

Mediana p95 sklepu zmieniła się z 398,434 do 294,288 ms (-26,1%). Liczba wywołań spadła z 344 do 326, a pamięć z 101,45 do 101,07 MiB. Zmiana mediany p95 dla startu wynosi -25,2%, a dla pracownika +2,5%. To wyniki renderera programowego. Wahania czasu między próbami ograniczają dokładność porównania.

[Pomiar bazowy przed pracami](profil/baza.json) służył do weryfikacji kadru. Seria końcowa obejmuje trzy pary po optymalizacji koron. Wcześniejsze próby podczas iteracji i generowania zasobów są poza tą serią.

### Osobny koszt widoczności

| Sklep w jednej próbie | p95 [ms] | Wywołania | MiB |
| --- | ---: | ---: | ---: |
| Całość | 319,469 | 326 | 101,09 |
| Bez fasady | 330,929 | 322 | 101,04 |
| Bez grupy roślin i kamieni | 217,076 | 302 | 101,04 |

W obrębie tego samego kadru wyłączono najpierw samą siatkę `Storefront` z witryną, markizą i szyldem, pozostawiając napis i bryłę. Następnie przywrócono siatkę i ukryto grupę `LakesideGrove` z drzewami, kwiatami, kamieniami, trzcinami i cieniami pod świerkami. Woda i dotychczasowe nasadzenia poza tą grupą pozostały widoczne. Zasoby pozostawały w pamięci. To pojedyncza diagnoza, czas podlega wahaniom obciążenia maszyny. Nie wykonano pomiaru na urządzeniu fizycznym.

## Odtworzenie

Modele są w repozytorium. Do ich ponownego wygenerowania służy Blender 4.3.2. Generator zostawia materiał `Tint` na półkach i we wnęce drzwi oraz `Ceramic` na ramie i markizie. Importer poprzedniej wersji zamieniał `Light` na `Practical fixture`, dlatego przypisywanie nowego materiału po nazwie `Light` nie obejmowało produktów. Nowy materiał przyjmuje światło sceny i dodaje tylko ciepłe doświetlenie. Całość wykorzystuje nieprzezroczystą geometrię. Mniejsze grupy drzew pozwalają na odrzucanie niewidocznych instancji, a las w oddali ma uproszczone korony.

```sh
blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- lakeside
godot --headless --editor --import --path . --quit
godot --audio-driver Dummy --path . --script tools/art/render_shift.gd -- --market
godot --headless --editor --import --path . --quit
```

Miniaturę w katalogu i w panelu przebudowy odtworzono osobno. Katalog tymczasowy pozwala pobrać tylko zaktualizowaną ilustrację sklepu i zachować dotychczasowe obszary wyboru oraz pozostałe karty.

```sh
out=$(mktemp -d)
cp data/visual/business_bounds.gd "$out/bounds.gd"
godot --audio-driver Dummy --path . --script tools/art/render_business_cards.gd -- --output="$out" --bounds="$out/bounds.gd" --district=north
cp "$out/north_market.png" assets/ui/business/north_market.png
godot --headless --editor --import --path . --quit
```

Wymagany jest wyświetlacz OpenGL. Do każdego pomiaru wybierz osobny katalog. Wersję 13 można mierzyć bez modyfikacji jej skryptu profilującego. Aby zrobić tam również dodatkowe zdjęcia, uruchom skrypt `northpoint_lakeside.gd` z tego etapu z bezwzględnej ścieżki i dodaj `--baseline` po `--`. Tryb ten pomija tylko asercję nazwy nowego materiału. Opcja `--disable-render-loop` dotyczy wyłącznie zdjęć dodatkowych, gdzie każda zapisana klatka jest rysowana na żądanie.

```sh
godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_shift_profile.gd -- --customer --capture-dir=/tmp/hbt-pair
godot --audio-driver Dummy --fixed-fps 24 --path . --script tests/northpoint_lakeside_cost.gd -- --customer --capture-dir=/tmp/hbt-cost
godot --audio-driver Dummy --fixed-fps 24 --disable-render-loop --path . --script tests/northpoint_lakeside.gd -- --customer --capture-dir=/tmp/hbt-views
godot --audio-driver Dummy --fixed-fps 24 --disable-render-loop --path . --script tests/northpoint_lakeside.gd -- --customer --high --capture-dir=/tmp/hbt-hd
godot --path . --write-movie /tmp/hbt-lakeside.avi --fixed-fps 15 --script tests/northpoint_lakeside_movie.gd -- --capture-dir=/tmp/hbt-movie
```
