# Kierunek artystyczny

## Etap 12 · pierwsza rozbudowa Stacji Północ

Na pierwszym poziomie kremowa krawędź turkusowego dachu ma lekki pomarańczowy emblemat. Od poziomu 2 pośrodku znajduje się wypukły medalion z kompasem, po bokach po trzy złote lampy. W dzień oprawę podkreśla ciemny kontur, nocą jasne soczewki zachowują czytelność. Na zakup reaguje sam znak. Tryb oszczędny od razu pokazuje stan końcowy. Widok kolejnego progu w katalogu korzysta z tych samych modeli.

Na placu stacji trzy cienie kontaktowe tworzą jedną grupę. Świerki mają wspólną geometrię i materiał, a odcień igieł zależy od położenia. Lokalne nadwozia zachowują wymiary, osie, barwy i osobne węzły sygnałów świetlnych. Ruchem pistoletu kieruje położenie wlewu w danym modelu.

Po wygenerowaniu modeli poleceniem `blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- first_upgrade` zaimportuj je w Godocie. Podglądy tworzy `godot --path . --script tools/art/render_canopies.gd` z aktywnym ekranem graficznym. Po odświeżeniu PNG ponów import.

## Etap 11 · zbliżenie kierowcy

Kamera patrzy od przodu żółtego Sprinta, dzięki czemu widać drzwi i obie osie. Pod kremowym łukiem stoi pomarańczowa pompa. Klient w bluzie z kapturem korzysta z istniejącego szkieletu. Materiał szkła symuluje odbicie nieba, a materiał karoserii przyjmuje kolor z katalogu. Świerki, krzewy i kwiaty tworzą trzy grupy MultiMesh. Osobne grupy cieni poruszają się razem z kołami i postacią.

Blender 4.3.2 odtwarza zestaw poleceniem `blender -b -t 3 --python-exit-code 1 -P tools/art/generate.py -- first_customer`. Po imporcie w Godocie skrypt `tools/art/render_canopies.gd` zapisuje sześć podglądów wiat. [Ocena ujęcia i pomiary](screenshots/first-customer/README.md).

## Stacja Północ i regiony

Zbliżenie pokazuje miejsce obsługi, samochód, dystrybutor i łuk wiaty między górnymi licznikami a kartą. Poziomy 1–5 zmieniają profil dachu, emblemat, oświetlenie i panele. Drugi dystrybutor występuje dopiero po odblokowaniu dodatkowego miejsca na poziomie 15. Poziom ceny, możliwość zakupu i stan obsługi wynikają z ekonomii. Ręczne kadrowanie ma pierwszeństwo przed zmianą ujęcia podczas rozbudowy.

Granat łączy liczniki i pięć przycisków doku. Zieleń wyróżnia obsługę i odbiór, złoty kolor oznacza ulepszenie, a kremowa karta opisuje koszt i dostępność. Strzałka nad dachem pozostawia duże pole dotyku. W regionach wspólny znak skrzydeł otrzymuje lokalny materiał i profil. Świetlny pasek na szyldzie reaguje na pracę. Podglądy rozbudowy pochodzą z modeli w silniku. W aplikacji nie ma ilustracji referencyjnych.

Do odtworzenia modeli służą osobne cele `northpoint`, `forecourt_cast`, `regional_wings` generatora `tools/art/generate.py`. Po imporcie w Godocie skrypt `tools/art/render_canopies.gd` odświeża sześć podglądów. [Kadry, scenariusze i różnice względem makiet](screenshots/northpoint/README.md).

## Sklep i nagrody 0.7.0

Paleta sklepu używa głębokiego petrolu, kremowych wstęg i złotych akcentów. Warstwowe ilustracje to modele monet, kruszców, skrzyń i wyposażenia. BOOST ma wskaźnik w bocznym pasku i oddzielny kompaktowy panel. Helikopter i pojazdy z nagrodą mają czytelne kształty w istniejącej perspektywie. [Zrzuty Godota](screenshots/0.7.0/README.md)

## Regionalne dioramy 0.6.1

Riverbend wykorzystuje zielony, falujący płaskowyż, ciepłe dachówki, plantacje i dwa mosty nad rzeką. Alpine Pass tworzą zakręty, warstwy śniegu, drewniane hoteliki i stacja kolejki. Coral Key wprowadza pastelową architekturę nadmorską, palmy, turkusowe fale i latarnię. Metro City kontrastuje z nimi nocnym oświetleniem, pionowymi elewacjami, gęstą zabudową i dużymi rampami przeładunkowymi.

Blender wypala okluzję w palecie wierzchołków. Silnik składa osobne części modernizacji, używa geometrii instancjonowanej dla roślin i oznakowania, a oświetlenie kontaktowe utrzymuje w Compatibility z ograniczoną liczbą dynamicznych lamp. Każdy region dodaje dopasowane detale dotychczasowej floty. [Kadry z Godota](screenshots/0.6.1/README.md)

Stacja Północ przy Trasie 17 to stylizowana makieta drogowa. Dachy o zaokrąglonych narożnikach, turkusowa emalia, ciepłe kruszywo i przygaszona roślinność tworzą wspólny język materiałów. Bursztyn wyróżnia stację, a koral, szałwia i chłodny błękit rozróżniają obiekty w tle. Kamera ortograficzna utrzymuje czytelność przy małym ekranie.

## 0.6.0 · Copper Mile

Desert Highway ma oddzielne zjazdy i osobne ciągi obsługi aut i TIR. Rozpoznawalny profil stacji tworzą opływowa wiata, emalia w odcieniach turkusu i koralu, chrom, świetlny szyld i nostalgiczne dystrybutory. Motel ma zewnętrzne schody i balkon, kawiarnia taras z filiżanką na dachu, a serwis ciężarowy otwartą halę z rampami. Wyrzeźbione skalne grzbiety i saguaro łączą poszczególne plany obrazu. Oświetlenie nocne prowadzi do czynnych stanowisk. [Panorama i kadry biznesów](screenshots/0.6.0/README.md)

Po pierwszym przeglądzie kadrów puste fragmenty placów podzielono na pasy, wyspy z roślinnością, niskie bariery i strefy oświetlenia. Pojazdy okolic Copper Mile dostały regionalne malowanie i dodatkowe elementy bagażowe. Ambient occlusion wypalono w kolorach siatki, a powtarzane skały i rośliny rysują się w grupach instancji.

## 0.5.0 · Interfejs Trasy 17

Kremowe karty i turkusowe emaliowane przyciski nawiązują do oznakowania istniejącej stacji. Panele wykorzystują autorskie tekstury krawędzi, przyciski z renderowanymi ikonami oraz złote akcenty nagród. Pięć zakładek mieści się w dolnej strefie dotyku. Informacje o obsłudze i dostępności modernizacji pozostały przy świecie. Mniejszy panel pierwszego zatrudnienia pozostawia widok placu. Portrety menedżerów mają własne kadry i palety rzadkości. [Porównanie wersji](screenshots/0.5.0/porownanie-0.4.0.jpg)

## 0.3.2 · Od przydrożnego punktu do Przełęczy

Przegląd `7ea8bf9` pokazał, że duża nowoczesna wiata pierwszego poziomu i oszklony zamknięty sklep wyglądały jak ukończony kompleks. Płaskie powierzchnie maski i szyb zlewały się z góry w jedną plamę. Jednakowe czapy koron i pusty warsztat nadawały otoczeniu rytm regularnej zabudowy. Na telefonie nacisk przenosił się z obsługi na szeroki panel statystyk.

Trzy modele porównano w tej samej scenie na piątym etapie, z identyczną kamerą, otwartym sklepem i światłem dziennym. Warianty różnią się bryłą, sposobem podparcia i materiałami. Wybrano Przełęcz za rozpoznawalną sylwetkę i dobrą widoczność dystrybutora z przodu. [Zrzuty trzech modeli](screenshots/0.3.2/README.md#trzy-warianty)

| Wariant | Geometria i materiał | Ocena kadru |
| --- | --- | --- |
| Łuk | Niska wypukła powłoka z zaokrąglonymi czołami, turkusowa emalia i jasne profile. | Czytelna prostota. Symetryczny łuk daje małą różnicę między końcami wiaty. |
| Przełęcz | Asymetryczny płat z miedzianą krawędzią, pochylone nogi, rurowe wsporniki i osobny świetlik. | Wznosząca się prawa część wyróżnia stację, a cofnięte podpory pozostawiają widok na samochód. |
| Taras | Dwukondygnacyjna platforma z balustradą, świetlikiem, donicami i czterema podporami. | Najbogatsze wyposażenie dachu. Duża bryła konkuruje ze sklepem oraz zasłania część zaplecza. |

| Element | Przebudowa |
| --- | --- |
| Etapy stacji | Krótka wiata z blachy zmienia się kolejno w szerokie zadaszenie, konstrukcję ze świetlikiem, wspornikowy plac i asymetryczną Przełęcz. Zaplecze dostaje miejsce odpoczynku, skrzydło techniczne, ogród usługowy i kryty łącznik. Plamy oleju i pęknięcia słabną wraz z odnową placu. |
| Dystrybutory i sklep | Mechaniczny dystrybutor ma okrągłe zegary, odlewane czoło i gniazdo węża. Kolejne stanowisko ma obudowę z chromowanymi narożnikami i wyświetlaczem. Otwarty sklep zastępuje budkę z blachą i zabitymi witrynami. |
| Garaż i transport ciężki | Stalowe rampy, poprzeczka podnośnika, zwijacz powietrza i regał narzędziowy są odsłonięte po uruchomieniu warsztatu. Barwne profile fasady i kratownice pod wiatą TIR powtarzają metalowe wsporniki stacji. |
| Pojazdy | Dwadzieścia nadwozi ma wypukłą maskę, nową krzywiznę przedniej szyby, wycieraczki i obręcze nadkoli. Mały Sprint zyskuje duże okrągłe reflektory. Ciągniki mają daszki i dzielone szyby. Naczepa otrzymała zawiasy, reling dachowy i boczne odblaski. |
| Pracownicy i klienci | Większe twarze, plecaki, kieszenie narzędziowe i mankiety pozwalają rozróżnić role z kamery gry. Ciało przechyla się podczas chodu i sięgania po pistolet. Wizyty w sklepie uruchamiają przejście klienta od auta do wejścia. |
| Otoczenie | Wieża ciśnień, sprężarki przy placach oraz drzewa z korzeniami i oddzielnymi gałęziami nadają punktom charakter. Mapa asfaltu zawiera pęknięcia, łatki i zabrudzenia. Kontakty przy podłożu łączą się z ambient occlusion wypalonym do kolorów wierzchołków. Szyby witryn zmieniają intensywność odbicia przy zmianie kąta. |
| HUD | Cztery portfele z renderowanymi ikonami, własne cyfry liczników, krótsza karta obsługi oraz półekranowy panel etapów z miniaturami modeli. Animowana gotówka dociera do kasy lub przycisku odbioru zgodnie z przebiegiem rzeczywistej sprzedaży. |

W bardzo bliskim kadrze twarze i tkaniny wciąż opierają się na uproszczonych kształtach i kolorach wierzchołków. Odbicia szyb są stylizowane. Pomiar płynności na fizycznym Androidzie pozostaje otwarty. [Raport testów](TEST_REPORT.md)

## 0.3.1 · Modernizacja wizualna

W czterech dołączonych kadrach Roadside Empire budynki mają zwarte obrysy, zadaszenia są większe od ich podstaw, a pojazdy i postacie wyróżniają się na nawierzchni. Wyższa kamera pokazuje wejścia oraz to, co dzieje się za budynkami. Place z jasnego piasku przechodzą w zieleń. Wyposażenie jest skupione przy usługach, a kierunkowe słońce i ciemniejsze styki z podłożem dodają bryłom głębi. Jasne karty ulepszeń pokazują ikonę, opis i koszt w tym samym wierszu. Animacje oceniano podczas uruchomionej rozgrywki Highway Business Tycoon. Kolaż referencyjny zawiera nieruchome kadry.

Pierwsze zrzuty Stacji Północ pokazały rozległe płaskie pobocza, mało kontrastu między porami dnia oraz ciemny HUD zajmujący znaczną część widoku telefonu. Dla tego samego stanowiska w Godocie porównano kąt około 36°, 45° i 54°. Przy 36° dach bardziej zasłania witrynę, a przy 54° postać i szyld są mniej czytelne. Ustawienie około 45° z obrotem o około 26° mieści dystrybutor, sklep i pas ruchu w pionowym kadrze. [Porównania z silnika](screenshots/README.md)

| Element | Zmiana i ocena w grze |
| --- | --- |
| Stacja paliw i sklep | Zadaszenie ma warstwowe krawędzie, rąbki, kasetony ze znakiem Trasy 17 i pionowe listwy LED. Doświetlone regały są widoczne pod ciemniejszą ramą drzwi. Pylon ma dwie dodatkowe diody i delikatną zmianę jasności wieczorem. |
| Myjnia i warsztat | Pionowe LED-y rozpoznawalne przy ciemniejszym świetle, dodatkowe oświetlenie nad podnośnikiem i wyposażenie przy zapleczu. Piana i para startują wraz z obsługą klienta. |
| Restauracja, motel i parking | Restauracja zyskała lampy wiszące i gęstszy podział płóciennych parasoli. Okna motelu mają parapety i ciepłe światło po zmroku. Parking ma ławkę, usztywnienia pergoli i odblaski na kołoodbojach. |
| Plac ciężarowy i etapy usług | Osobne zadaszenie obejmuje trzy linie stanowisk TIR. W działających usługach na progach 1, 15, 35, 65 i 90 pojawiają się kolejno konsole, świetliki, panele, moduły mechaniczne i latarnie dachowe. Stanowiska paliwowe i ich dystrybutory odpowiadają pojemności usługi. |
| Flota 20 modeli | Szyby mają przejście od chłodnego dołu do jaśniejszej górnej krawędzi. Część rodzin zyskała listwy boczne. Koła skręcają, a przechył nadwozia reaguje na ruszanie i hamowanie. Po zmroku reflektory rzucają dwie smugi na asfalt. |
| Postacie i kierownicy | Nowe kształty fryzur, czapek i otwartych oprawek pozwalają odróżnić role. Chód i bieg mają płynniejsze przeniesienie ciężaru. Ciało i głowa poruszają się delikatnie podczas oczekiwania i tankowania. |
| Otoczenie | Nasypy przechodzą w trawiaste i piaszczyste pobocza. Zbiornik retencyjny, ławki, kaktusy i pasy trzcin urozmaicają obrzeża. Przy warsztacie i ciężarówkach stoją opony, beczki, palety i skrzynie. Nawierzchnia korzysta z mapy ziarna z mipmapami, pasów przetarć opon i cieni kontaktowych. |
| Światło i HUD | Cztery profile słońca, odbijające światło nieba materiały i cieplejsze oprawy wnętrz oddzielają dzień, złotą godzinę, wieczór i noc. Kremowe panele mają renderowane ikony 3D, przyciski z gradientem, animację otwarcia oraz liczenie wpływów w kasie. |

W zbliżeniu twarze i tkaniny nadal korzystają ze stylizowanych kształtów bez detali powierzchni. Obrzeża placu ciężarowego są oszczędniejsze od zabudowanej części kompleksu. Pomiar GPU, temperatury i stabilności 60 FPS wymaga telefonu. [Raport testów](TEST_REPORT.md)

## Architektura i otoczenie w 0.2.0

| Element | Ocena po przeglądzie w silniku |
| --- | --- |
| Stacja paliw | Fascia, filary z ukośnymi podporami, profile zadaszenia i wpuszczone listwy LED mają czytelną sylwetkę. Przy zbliżeniu widać ekran dystrybutora, trzy przyciski, uchwyty i wąż. Przesunięcie latarni odsłoniło obie ceny na pylonie. |
| Sklep | Z przodu widać podział witryny, drzwi, towary na półkach, kasę i kasjerkę. Odbicia ograniczono do subtelnego zabarwienia. Dach ma rąbki, dwa agregaty i poprowadzoną instalację. |
| Myjnia | Łukowa brama i jasnoturkusowa listwa odróżniają myjnię od warsztatu. Dodano na dachu cztery panele świetlika, żeby obiekt był czytelny również z góry. W bramie widać rolki, wodę, mgiełkę i pianę. |
| Restauracja | Koralowy daszek i pasiaste parasole są najmocniejszym akcentem poza stacją. Przygaszono jasną połać i dodano rąbki. Przeszklenie pokazuje ławy we wnętrzu. |
| Warsztat | Przesunięta nadbudowa i duże bramy tworzą osobny profil. Rozjaśniono profil świetlika. Z przodu widać słupki podnośnika i stanowisko mechanika. |
| Motel | Dwie kondygnacje, zewnętrzne schody, rytm drzwi i balustrada są wyraźne w szerokim kadrze. Drewniana nadbudowa przełamuje dużą płaszczyznę górnego dachu. |
| Parking | Pergola rzuca pasy cienia, kołoodboje i linie zachowują czytelność na telefonie. Znak P i nasadzenia prowadzą wzrok od drogi. |
| Teren | Przejścia, krawężniki i linie ustawiono zgodnie z wjazdami. Trzy profile koron drzew, rabaty, skały i tablice rozbijają powtarzalność. Przewody i roślinność powtarzają wspólne modele z użyciem MultiMesh. |

Na **poziomie 1** działa wiata i pojedyncza wyspa. **Poziom 2** dodaje wiatę odpoczynkową z ławką. **Poziom 3** dodaje panele i skrzydło techniczne. **Poziom 4** otwiera nową zadaszoną strefę serwisową. **Poziom 5** dodaje podniesioną latarnię dachową i zadaszony łącznik ze sklepem. Moduły mają osobną geometrię, która pozostaje widoczna po ponownym wczytaniu stanu.

## Flota

| Typ | Modele i elementy rozpoznawcze |
| --- | --- |
| Miejskie | Sprint ma okrągłe reflektory i łagodnie opadającą maskę. Loop ma krótszy rozstaw osi, wyższą budkę i jasny dach. |
| Sedany | Meridian ma czystą linię limuzyny i wąskie reflektory. Crest ma niską, cofniętą sylwetkę fastback. |
| Kombi | Trail wyróżniają relingi i wydłużona szyba. Coast ma wyższe nadwozie i drewnianą listwę boczną. |
| SUV | Pine ma widoczny bagażnik dachowy. Summit ma wyższy prześwit i zewnętrzne koło zapasowe. |
| Pickupy | Range ma głęboką otwartą skrzynię, a Mesa dłuższą kabinę i jasny dach. |
| Sportowe | Kestrel jest szeroki, niski i ma boczne wloty. Vela dodaje spojler i oddzielny profil tyłu. |
| Luksusowe | Regency ma wydłużoną maskę i jasne listwy. Orion ma wysoką kabinę i dwukolorowy dach. |
| Dostawcze | Parcel ma zamkniętą przestrzeń ładunkową i dekoracyjny pas. Post ma boczne okna i krótszą kabinę. |
| Ciągnik | Atlas ma wysoką kabinę, zewnętrzne stopnie, siodło i zespół trzech osi. |
| Z naczepą | Cargo ma osobną zabudowę z usztywnieniami, dwuskrzydłowe drzwi i własne pozycje osi. |
| Autokar | Horizon ma długi pas okien i wyraźny podział przęseł. |
| Elektryczny | Pulse ma gładki przód i ciągłą linię LED. |

Powtarzalne elementy obejmują felgi, ogumienie i rodziny materiałów. W podglądzie ruch bierze się z obrotu kół, lamp stopu i kierunkowskazów. Najłatwiej czytać różnice sedanów z kamery ustawionej niżej, dlatego galeria zawiera widok floty z góry oraz zbliżenie pod kątem.

## Postacie i animacja

| Rola | Czytelny detal |
| --- | --- |
| Klientka | Żółta kurtka, zaokrąglony kołnierz i odrębna sylwetka w chodzie. |
| Kierowca | Koralowa kurtka, czapka i pistolet tankowania podpięty do dłoni. |
| Kasjerka | Zielony fartuch z kieszenią i gest pracy przy terminalu. |
| Mechanik | Granatowy uniform z odblaskami, rękawice i klucz w dłoni. |
| Obsługa stacji | Miętowa kurtka z jasnymi pasami i gest powitania. |
| Obsługa myjni | Niebieski fartuch, ciepła czapka i mop. |
| Kelnerka | Koralowy fartuch oraz taca z kubkiem i kanapką. Skorygowano orientację tacy, żeby zawartość była widoczna w ruchu. |
| Menedżer | Fioletowa marynarka, okulary i podkładka do pisania. |

Wspólny szkielet odtwarza stanie, chodzenie, bieg, gest obsługi, tankowanie, sprzątanie, naprawę, pracę przy kasie oraz przenoszenie. Przy dużym zbliżeniu widać, że twarze i tkaniny są jeszcze stylizowane tym samym zestawem kształtów. Największe różnice służą czytelności postaci w docelowym kadrze telefonu.

## Światło i efekty

- Dzień utrzymuje ciepły klucz i chłodniejsze wypełnienie. Złota godzina ociepla światło i przedłuża cienie. Pod wieczór chłodnieje otoczenie i zapalają się światła pojazdów. W nocy lokalne źródła prowadzą wzrok do witryny, stanowiska i reklam.
- Po przeglądzie zwiększono dokładność i poprawiono bias cienia, usuwając widoczne prążki na płaskich powierzchniach. Cienie kontaktowe przy nawierzchni i miękkie plamy światła działają w Compatibility.
- Kurz jest emitowany za autem na placu, a myjnia i warsztat mają własne cykle cząsteczek. Monety odpowiadają naliczonej wypłacie. Konfetti i przejście konstrukcji są wywoływane przy zakupie kolejnego modułu.
- Krople i mgiełkę najlepiej widać przy niższym kadrze myjni. Limit 30 FPS zmniejsza skalę renderu 3D i upraszcza emitery oraz oświetlenie, dlatego nocne ujęcia dokumentują pełny tryb graficzny.

Zrzuty z Godota i zestawienia modeli znajdują się w [galerii](docs/art-gallery/README.md).

## 0.9.0 Release Candidate

Tytuł i ikona pokazują tę samą stację, charakterystyczne zadaszenie i autorski samochód Vela. Kamera marketingowa w Godot zapewnia światło i proporcje rzeczywistej gry. Znak studia i logotyp wpisują się w ciemny petrol i odcienie kremowe. Oryginalne sześć układów map pozostało podstawą rozgrywki. Zmieniono piasek i światło Ocean Coast oraz przejścia tonalne na śniegu Alpine Pass. Wyłączono animację tafli wody w niskim profilu. [Kadry przed i po](screenshots/0.9.0/porownanie.jpg) · [Wizualna ocena QA](docs/RELEASE_AUDIT.md)
