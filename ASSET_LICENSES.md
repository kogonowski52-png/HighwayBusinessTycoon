# Licencje zasobów

## Etap 18 · MILE 17 GARAGE i REDLINE TYRES

Skrypt Blendera `tools/art/repair.py` generuje modele architektury `garage_*`, `redline_*`, `shop_blind`, podnośniki, tester, znak wyniku, piastę i klucz. Cztery warianty mechaników wykorzystują istniejący szkielet z `tools/art/characters.py`. Do szyldów użyto [Open Sans ExtraBold](assets/fonts/LICENSE-Open-Sans.txt) z projektu. Dwie miniatury biznesów są renderami Godota.

Materiały w `screenshots/repair` pochodzą z działającej gry. Makiety przekazane przez użytkownika służyły jako odniesienie poza repozytorium. Nie dodano zewnętrznych modeli, tekstur, dźwięków ani fontów.

## Etap 17 · JUNIPER i motel nad stawem

Modele Stacji Północ `restaurant_north`, `motel_north`, `juniper_cup`, `meal`, `key_fob` i `suitcase` powstały z autorskiego skryptu Blendera `tools/art/hospitality.py`. Generator wykorzystuje też geometrię projektu z `courtyard.py` do widoku parkingu z tarasu oraz z `overview.py` do wspólnego modelu `terrace`. Napisy na budynkach wykorzystują krój Open Sans ExtraBold z projektu. [Licencja fontu](assets/fonts/LICENSE-Open-Sans.txt).

Cztery stroje i fryzury w `hosts.py` rozwijają postacie, szkielet i paletę z `characters.py`. Miniatury wygenerowano z modeli w Godocie. Zrzuty i nieme nagrania w `screenshots/hospitality` pochodzą z gry. Dwie ilustracje koncepcyjne od użytkownika posłużyły do analizy i prywatnego zestawienia. Nie są dołączone do kodu ani do zasobów gry.

## Etap 16 · parking i myjnia Stacji Północ

Modele `parking_north.glb`, `wash_north.glb` oraz `wash_silk.glb` powstały w Blenderze z autorskiego generatora `tools/art/courtyard.py`. Wspólny `terrace.glb` pochodzi z `tools/art/overview.py`. Miniatury `north_parking.png` i `north_wash.png` wyrenderowano z modeli w Godocie. Gest kierowcy wykorzystuje istniejący szkielet i model `driver_north`. Autorskie shadery `north_spray`, `north_suds` i `north_bubble` tworzą efekty bez zewnętrznych tekstur.

Zdjęcia i nieme filmy w `screenshots/services` pochodzą z uruchomionej gry. Dwie ilustracje dostarczone przez użytkownika służą wyłącznie do porównania w osobnym raporcie poza repozytorium.

## Etap 15 · panorama Stacji Północ

Autorski atlas wektorowy `assets/ui/northpoint/signs.svg` zawiera 11 symboli w trzech wariantach. Stan budowy nadal korzysta z młotka projektu. Modele `landscape/overview.glb` i `architecture/terrace.glb` powstają w Blenderze z `tools/art/overview.py` i narzędzi projektu. Materiał `north_woods.gdshader` wykorzystuje istniejące sterowanie ruchem. Film i zrzuty powstały w Godocie. Ilustracja użytkownika służy wyłącznie do porównania poza repozytorium. Nie dodano zewnętrznych bibliotek ani zasobów.

## Etap 14 · sklep nad stawem

Modele sklepu, motelu i warsztatu wykorzystują autorskie bryły z `tools/art/architecture.py` i `premium_facades.py`. Nowa witryna, chodnik i roślinność powstają w Blenderze z `tools/art/lakeside.py`. Miniatury sklepu do HUD-u i katalogu wyrenderowano w Godocie z tych samych modeli za pomocą `render_shift.gd` i `render_business_cards.gd`. Materiał stawu korzysta z istniejącej tekstury `paving_noise.png`. Obrazy w repozytorium i film pochodzą z gry. Dostarczona ilustracja pozostała poza repozytorium.

## Etap 13 · pracownik i witryna Stacji Północ

Własne modele `attendant_north.glb` oraz `market_front.glb` wygenerowano w Blenderze z `tools/art/characters.py`, `tools/art/first_shift.py` i narzędzi projektu. Wykorzystują dotychczasowy szkielet, animacje, model sklepu oraz materiały Stacji Północ. Portret i widok sklepu w `assets/ui/northpoint/` renderuje Godot za pomocą `tools/art/render_shift.gd`. Tło `spotlight.svg` powstało w projekcie. Zrzuty i nagrania pochodzą z gry. Nie dołączono grafik referencyjnych ani zewnętrznych zasobów.

## Etap 12 · pierwsza rozbudowa

Własne modele `north_marquee.glb` oraz północne wersje Coast, Crest, Meridian, Pine, Regency i Trail powstają w Blenderze z `tools/art/first_upgrade.py`. Wykorzystują funkcje modelowania i dane wymiarowe projektu. Ikona pistoletu, dwie grafiki przycisków SVG i materiał lamp powstały w projekcie. Podglądy wiat, kadry porównawcze oraz filmy pochodzą z Godota. Nagrania nie zawierają ścieżki audio. Materiały referencyjne użytkownika służyły do przeglądu poza repozytorium.

## Etap 11 · Stacja Północ

Modele Sprinta, koła, kierowcy, gabloty, świerka, krzewów, kwiatów, pomp i wiat wykonano w projekcie w Blenderze. Źródła znajdują się w `tools/art/first_customer.py`, `vehicles.py`, `characters.py` i `northpoint.py`. Materiały i grafiki podglądów powstały w Godocie. Zrzuty i film pokazują działającą grę. Załączone makiety służyły jako punkt odniesienia i nie są zasobami gry.

## Zasoby 1.0.0-beta.2

Materiały beta.2 wykorzystują autorskie modele, logo i utwór dzienny projektu oraz używaną już czcionkę Open Sans na licencji Apache 2.0. [Wykaz zasobów karty Google Play](release/GOOGLE_PLAY_READY/14_RAPORTY/LICENCJE_ZASOBOW.md)

## Zasoby 1.0.0-beta.1

Ilustracje Polecane, nagród i BOOST korzystają z własnych renderów skrzyń, monet i diamentów. Ikona wideo powstała w autorskim skrypcie oferty. Grafika promocyjna wykorzystuje rzeczywisty render Stacji Północ i dotychczasowe fonty. [Generator ilustracji](tools/art/premium_offer_art.py) · [Materiały](release/play-beta/README.md)

## Zasoby 0.9.5

Baza transportowa, cysterna, naczepy, przekroje dziewięciu wnętrz, elementy małej architektury i kafelki gier są autorskimi zasobami Highway Business Tycoon. Palety istniejących modeli powstały z ich pierwotnych parametrów i kolorów. Nagrania korzystają z renderów Godota i dotychczasowych dźwięków gry. [Baza i naczepy](tools/art/transport_yard.py) · [Wnętrza](tools/art/interiors.py) · [Elementy personalizacji](tools/art/estate_decor.py)

## Zasoby 0.9.4

Plany i architektura sześciu map, moduły przebudowy, modele 48 pojazdów, osiem nowych portretów, instalacje wydarzeń i mapa fal to własna geometria lub ilustracje Highway Business Tycoon. Wydanie korzysta też z dotychczasowych bibliotek Androida, fontów i muzyki projektu. Galeria i film zostały nagrane w Godocie. [Modele dzielnic](tools/art/frontier_art.py) · [Moduły](tools/art/legacy_works.py) · [Flota](tools/art/vehicles.py) · [Portrety](tools/art/frontier_managers.py) · [Instalacje wydarzeń](tools/art/frontier_events.py)

## Zasoby 0.9.3

Geometria budynków, pojazdów, postaci i roślinności, materiały, tekstury nawierzchni, ikony oraz kadry w 0.9.3 są własnością projektu. Powstały z autorskich generatorów Blender i wcześniejszych zasobów Highway Business Tycoon. [Architektura](tools/art/premium_facades.py) · [Roślinność](tools/art/premium_botany.py) · [Flota](tools/art/vehicles.py) · [Postacie](tools/art/characters.py) · [Kadry kart z Godota](tools/art/render_business_cards.gd)

Sprawdzono dostęp do katalogów Poly Pizza, Kenney, Quaternius i Poly Haven. Ich strony zwróciły HTTP 403 w Cloud. Dostępny był publiczny kod projektu Poly Haven w GitHub. W wydaniu wykorzystano modele i tekstury projektu, bez włączania zewnętrznych pakietów. Film wykorzystuje muzykę i efekty gry. Plansze porównawcze wykorzystują DejaVu Sans z systemu Linux do podpisów poza grą. [Font i licencja](https://dejavu-fonts.github.io/License.html)

## Zasoby 0.9.2

Ilustracje kart sklepu i cieniowane tła w 0.9.2 są zasobami autorskimi. Skrypt tools/art/premium_offer_art.py składa je z renderów modeli tej gry i nowych elementów rysowanych proceduralnie. [Zasoby](assets/ui/premium/offers)

## Zasoby 0.9.1

Ilustracje 41 usług pochodzą z własnych modeli gry i zostały wyrenderowane w Godocie. Kolorowy młotek i kłódka są autorskimi ikonami tego wydania. [Generator kadrów](tools/art/render_business_cards.gd)

## Zasoby 0.9.0 RC

Ikonę, grafikę promocyjną i zdjęcie tła wykonano na własnym modelu stacji i samochodu Vela w Godot. Kompozycja i znaki graficzne powstają w skrypcie projektu z użyciem wcześniej licencjonowanego Open Sans. Kadry i film zachowują własne modele, tekstury i miks. [Scena przechwytująca](tests/release_brand_view.gd) · [Źródło kompozycji](tools/release/brand.py) · [Licencja Open Sans](assets/fonts/LICENSE-Open-Sans.txt)

## Zasoby 0.7.0

Błyskawica, monety, kryształy, skrzynie, flaga sezonu, brama, helikopter i wirnik są autorskimi modelami generowanymi w Blenderze. W tym samym źródle powstają portrety i rigi Sana Ito, Reese Morgan i Rhea Foster oraz dźwięk BOOST. Modele drogowe korzystają z dotychczasowych zasobów projektu i dodanych elementów nagrody. [Źródło](tools/art/monetization_art.py)

Mobile Ads, UMP, Play Billing, Credential Manager i Google ID pochodzą z oficjalnych pakietów Google Maven. Biblioteki są pobierane w czasie kompilacji Gradle i podlegają warunkom dostawców. Dźwięk i obrazy gry pozostają zasobami projektu. [Zależności i konfiguracja](docs/MONETIZATION.md)

## Zasoby regionalne 0.6.1

Autorskie skrypty Blendera przygotowują architekturę, geometrię rozbudowy, mosty, tarasy, latarnię i elementy skyline oraz siedem rigów i portretów. Są w `tools/art/regional_atlas.py`, `tools/art/regional_scenery.py` i `tools/art/regional_managers.py`. Modele używają palet i wypalanej okluzji projektu. Oświetlenie, woda, animowana roślinność i warianty oznakowania floty powstały w kodzie projektu. Nagranie używa istniejącej muzyki gry. Wydanie nie dodaje zewnętrznych pakietów zasobów.

| Zasób | Pochodzenie | Licencja lub źródło |
| --- | --- | --- |
| Modele stacji, samochodów, klienta, pracowników, menedżerów, terenu i wyposażenia | Autorskie generatory w `tools/art/`, eksportowane w Blenderze do GLB | Zasób projektu |
| Shadery gruntu, wody, cieni kontaktowych, źródeł światła i ikony SVG | Oryginalne pliki w `assets/` | Zasób projektu |
| Tekstura kruszywa, tła paneli i ikony 3D HUD-u | Oryginalne generatory `tools/art/surfaces.py` oraz `tools/art/hud_icons.py` | Zasób projektu |
| Route 17 Counter | Oryginalne glify z `tools/art/display_font.py` | Zasób projektu |
| Portrety menedżerów | Autorskie modele i własny render Blendera z `tools/art/portraits.py` | Zasób projektu |
| Dźwięki obsługi, wypłaty, budowy i awansu | Autorska synteza w `tools/art/feedback_audio.py` | Zasób projektu |
| Logo Trasy 17, powierzchnie paneli oraz 50 odznak | Oryginalne rysunki generowane przez `tools/art/presentation_art.py` | Zasób projektu |
| Ikony kalendarza, kart, ustawień, nagród i pomocy | Oryginalne modele i rendery `tools/art/presentation_icons.py` | Zasób projektu |
| Karton i wózek dostawy | Oryginalny model GLB z `tools/art/delivery.py` korzystający z palety projektu | Zasób projektu |
| Muzyka menu, dnia i nocy, atmosfera usług, sygnały interfejsu | Oryginalna kompozycja i synteza `tools/art/presentation_audio.py` | Zasób projektu |
| Zdjęcie na ekranie startowym i nagranie rozgrywki | Kadr Stacji Północ z własnej galerii 0.3.2 oraz nagranie z Godota 0.5.0 | Zasób projektu |
| Open Sans Regular, Bold i ExtraBold | Pakiet fontów Open Sans dostarczony w Debianie, Steve Matteson | Apache License 2.0, zob. [informacja o prawach](assets/fonts/LICENSE-Open-Sans.txt) i [pełna licencja](assets/fonts/Apache-2.0.txt) |
| Zrzuty ekranu | Render bieżącej gry w Godocie | Zasób projektu |
| Copper Mile, wyposażenie pustyni, ozdoby wydarzeń i warianty prestiżu | Autorskie generatory `tools/art/desert_diorama.py` oraz `tools/art/desert_roadkit.py` i 31 eksportów GLB | Zasób projektu |
| Trójwymiarowy atlas, szyldy i shader pustyni | Autorska geometria Godota, podglądy modeli projektu i `assets/materials/desert_ground.gdshader` | Zasób projektu |

Dołączony kolaż Roadside Empire był materiałem do obserwacji stylistyki. Galeria i zasoby w repozytorium pochodzą z Highway Business Tycoon.

## Northpoint

Pakiet HBT-Komplet dostarczony przez właściciela projektu, grafika wygenerowana przy użyciu AI.
W `assets/ui/northpoint/` znajduje się atlas `icons.png` i dziewięć zasobów AtlasTexture.
Pięć ikon obsługuje nawigację, pozostałe przedstawiają pompę, gotówkę, diamenty i prezent.
Makiety ekranów i regionów nie są dołączone do aplikacji.

Pliki SVG tarczy trasy, zębatki i strzałki ulepszenia są autorskimi zasobami projektu. Podglądy wiat w `assets/ui/business/wing_*.png` pochodzą z renderów własnych modeli w Godocie.
