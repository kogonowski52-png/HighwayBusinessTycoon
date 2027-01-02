# Stan projektu

## Android 1.0.0-beta.3 · kandydat do testów po etapie 18

Baza `08a1f32`, kod 10003, pakiet `pl.krystiandevelopment.highwaytycoon`. Wariant `play-unsigned` zachowuje tryb `closed` z reklamami testowymi i wyłączonymi płatnościami. Wymaga podpisu dotychczasowym kluczem przesyłania przed przekazaniem do testu wewnętrznego. Historyczny workflow `android-play-closed.yml` pobiera starszy pakiet beta.2. Dla tej kompilacji użyj lokalnego podpisu i sprawdź odcisk certyfikatu przesyłania. Nie publikowano wydania ani nie testowano na urządzeniu.

## Etap 18 · warsztat i wulkanizacja w Stacji Północ

Gałąź `feature/northpoint-garage-tires` wywodzi się z `feature/northpoint-diner-motel` na `3de389e7924ac83538ed6a4fb1788caa0ee4f4fc`. [Galeria, filmy, pomiary i polecenia](screenshots/repair/README.md) obejmują 48 par ujęć i dwie pełne wizyty.

`HbtDispatch` steruje usługą i płatnością. `world_crew.gd` przypisuje do numeru wizyty istniejącego wykonawcę i obiekty robocze z `repair_visit.gd`. Wyłącznie geometria pojazdu zmienia wysokość. Usunięcie koła dotyczy jednej instancji MultiMesh danego auta. Po wydaniu rachunku lub anulowaniu postać i rekwizyty kończą pracę. Nie zmieniono tras, wartości ekonomicznych, zapisu, reklam ani pozostałych regionów.

Pomiary dotyczą pulpitu Linux z renderowaniem programowym. Brakuje pomiarów sprzętowych na Androidzie. Etap pozostaje na osobnej gałęzi bez APK, wydania i scalania.

## Etap 17 · JUNIPER i motel nad stawem

Gałąź `feature/northpoint-diner-motel` bazuje na `feature/northpoint-parking-wash` z commitu `2437e31`. [Galeria, filmy, pomiary i polecenia](screenshots/hospitality/README.md) obejmują 34 pary ujęć oraz dwa ciągłe przejazdy przez plac.

`HbtDispatch` nadal przydziela stanowiska, rezerwuje przejazdy i rozlicza usługę. Warstwa prezentacji wiąże gościa, obsługę i przedmioty z numerem wizyty. Końcowe podejście jest rozdzielone graficznie na dwa miejsca przy restauracji i trzy przy recepcji. Zapis nadal pomija tymczasowe wizyty.

Na telefonie pozostaje sprawdzić płynność, wielkość dłoni i czytelność klucza. W pomiarze programowym czas p95 wzrósł m.in. dla panoramy i motelu. Szczegóły zawiera [raport](TEST_REPORT.md). W tym etapie nie przygotowano wydania Android.

## Etap 16 · ruch na parkingu i w myjni

Gałąź `feature/northpoint-parking-wash` wychodzi z `feature/northpoint-overview` na `c65fd16`. Zmiany dotyczą parkingu osobowego i myjni w Stacji Północ. [Porównania i filmy](screenshots/services/README.md) pokazują kadry gracza oraz zbliżenia kontrolne.

Stanowiska odczytują rezerwacje z `HbtDispatch`. Kierowca korzysta z istniejącego dojścia i wraca do auta po sprzedaży. Dwa cykle myjni mogą pracować równolegle. Każdy zależy od czasu własnej wizyty po przygotowaniu. Wspólny dojazd wciąż kontroluje `wash_drive`. Zachowano ekonomię, trasy, format zapisu, HUD, sterowanie, pozostałe regiony i monetyzację. Do weryfikacji na urządzeniu pozostają wydajność i koszt efektów w zbliżeniu. Nie przygotowano APK ani wydania.

## Etap 15 · panorama i kolejny biznes

Na gałęzi `feature/northpoint-overview` od etapu 14 (`2ff3869`) można po otwarciu sklepu oddalić kamerę i rozpoznać pięć najbliższych miejsc. Również po przesunięciu mapy działają tabliczki kolejnych placówek. Wiersze wymagań i ceny pochodzą z dotychczasowego panelu. Obowiązują te same zasady budowy, progi rozwoju oraz format zapisów. Zmiany wyglądu i zachowania kamery dotyczą Stacji Północ. Bez zmian w pozostałych regionach, monetyzacji i wydaniu.

[Galeria, film i odtwarzanie testów](screenshots/overview/README.md) obejmują działającą scenę 3D i oddzielny profil testowy parkingu. Pomiar na urządzeniu mobilnym pozostaje otwarty. Etap bez APK i scalania z `main`.

## Etap 14 · sklep nad stawem

Gałąź `feature/northpoint-lakeside` rozwija etap 13 z `57778b8`. W dotychczasowym kadrze widać wejście do sklepu, pracownika i brzeg stawu. Zmienione modele i materiały działają podczas gry, również po wczytaniu. Plan placu, drogi, sterowanie, kamera gry, zapis, ekonomia, samouczek, monetyzacja i inne regiony pozostały bez zmian. Gałąź jest oddzielna od `main`. Bez APK i publikacji wydania.

[Zrzuty z Godota, film i próby wydajności](screenshots/lakeside/README.md) obejmują chmurowe środowisko z programowym rendererem. Weryfikacja na telefonie pozostaje otwarta.

## Etap 13 · pierwsza zmiana na Stacji Północ

Na gałęzi `feature/northpoint-first-shift` można przejść od „Graj” do otwarcia sklepu. W Misjach gracz odbiera po kolei nagrody za pierwszego klienta i drugi poziom stacji. W Ekipie zatrudnia pracownika, który sam obsługuje samochody. Utarg pozostaje w kasie do odbioru. Ostatni krok prowadzi przez Buduj do sklepu na placu. Można nadal wybrać ręczne tankowanie albo pominąć samouczek.

[Zrzuty z Godota, nagrania obu ścieżek i pomiary](screenshots/first-shift/README.md) dotyczą gałęzi wyprowadzonej z `c5bd579`. Bez zmian gospodarki, zapisów, pozostałych regionów, zakupów i konfiguracji wydania. Nie przygotowano APK ani wydania. Pomiary wykonano na programowym rendererze, weryfikacja na telefonie pozostaje otwarta.

## Etap 12 · wypłata i pierwsze ulepszenie

Gałąź `feature/northpoint-first-upgrade` rozwija Stację Północ z `8b35dc9`. Po pierwszej sprzedaży gracz widzi całe 155 zł razem z aktywnym zakupem. Po wydaniu pieniędzy saldo spada do zera. Od poziomu 2 na wiacie świeci znak z sześcioma lampami. Poziom 15 pozostaje progiem drugiego stanowiska.

[Zrzuty, nagrania obu wersji i pomiary](screenshots/first-upgrade/README.md) dokumentują przejście od ekranu tytułowego do drugiego klienta. Zmiany dotyczą prezentacji i testów. Wersja aplikacji, ceny, czas usług, format zapisu, monetyzacja i pozostałe regiony pozostały bez zmian. Gałąź do przeglądu, bez wydania. Pomiar na fizycznym Androidzie pozostaje otwarty.

## Etap 11 · pierwszy klient Stacji Północ

Na gałęzi `feature/northpoint-first-customer` przebudowano w Blenderze żółtego Sprinta, kierowcę, pompę, wiaty oraz roślinność pierwszego planu. Ujęcie zmienia się z rozbudową i respektuje ręczne kadrowanie. Testy obejmują pierwszą sprzedaż, gesty, widok nocny i odczyt starszego zapisu. [Porównanie obu profili, film i ograniczenia pomiarów](screenshots/first-customer/README.md).

Numer wydania, mechaniki, zapisy i pozostałe regiony pozostają bez zmian. Gałąź służy do przeglądu. Do sprawdzenia na urządzeniach pozostają koszty renderowania na mobilnych GPU.

## Przegląd grafiki 3D · feature/northpoint-premium

Zmiany etapów 1–10 są przeznaczone do przeglądu, na bazie `5a5108e`. [Porównania i pomiary](screenshots/northpoint/README.md) obejmują pierwszą sprzedaż, rozwój, noc, ekrany oraz 12 regionów. Sprawdzono 84 usługi i ponowne wczytanie kopii zapisu z aktywnym Northern Wilderness. Nie ma zmiany wersji, scalenia z main ani publikacji.

Kolejny krok to pomiar na średnim i mocnym urządzeniu z Androidem oraz instalacja aktualizacji na kopii danych. Do dalszej pracy graficznej pozostają szczegóły otoczenia dróg, postacie i rozbudowa indywidualnych fasad. Obecna wersja zachowuje geometrię tras i część istniejących modeli.

## 1.0.0-beta.2 · Pakiet Google Play

Eksport ARM64 `10002` zachowuje certyfikat testowego APK z beta.1. AAB release ma API 36 i wyrównanie 16 KiB. Oczekuje na klucz upload. Materiały obejmują 32 odrębne kadry z Godota, trzy warianty ikony, grafikę promocyjną, zwiastun oraz instrukcje deklaracji i testów zamkniętych. Ustawienia gry pokazują zaktualizowaną treść prywatności w obu językach. Polityka HTML czeka na potwierdzenie danych administratora i umieszczenie na witrynie. [Pakiet Google Play](release/GOOGLE_PLAY_READY/00_START/START_TUTAJ_GOOGLE_PLAY.md) · [Blokery](release/GOOGLE_PLAY_READY/00_START/BLOKERY_PUBLIKACJI.md)

## 1.0.0-beta.1 · Monetyzacja 2.0

Centrum darmowych nagród, polecane oferty, skróty w HUD i przeprojektowany BOOST są zintegrowane z potwierdzaniem reklam oraz istniejącym zapisem. Android ARM64 `10001` ma podpisane APK do bezpośredniej aktualizacji. Zweryfikowany AAB do zamkniętych testów oczekuje na podpis upload. Płatności w tej konfiguracji są wyłączone. [Mechaniki](docs/MONETIZATION_2.md) · [Weryfikacja plików](docs/BETA_VERIFICATION.md) · [Materiały Play](release/play-beta/README.md)

## 0.9.5 RC · Advanced Gameplay

Flota, dostawy i rozliczenia działają w dwunastu regionach. Centrum imperium prowadzi do infrastruktury, marketingu, personalizacji i inspekcji. Ukończono mini-gry tankowania, mycia i załadunku oraz dziewięć wnętrz. Eksport 9005 przeszedł sprawdzenie podpisu i manifestu w porównaniu z 9004. [Przewodnik i ograniczenia](docs/ADVANCED_GAMEPLAY.md) · [Zapis](docs/MIGRATION_095.md) · [Wydajność](docs/PERFORMANCE_095.md)

## 0.9.4 RC · World Expansion

W grze jest dwanaście niezależnych lokalizacji. Sześć nowych ma sceny, personel, aktywne trasy klientów, rozbudowę, kontrakty, kolekcje i dochody offline. Zachowano kampanię z 9003, a zapisywanie rozszerzono o terminy zwrotów wypożyczonych pojazdów. [Raport migracji](docs/MIGRATION_094.md)

Do odbioru na fizycznym Androidzie pozostają płynność i temperatura, instalacja w miejscu oraz natywne SDK. Modele części wnętrz są uproszczone i korzystają ze wspólnych detali. APK 9004 ma podpis 9003. [Spis biznesów](docs/WORLD_EXPANSION.md) · [Pomiary](docs/PERFORMANCE_094.md) · [Testy](TEST_REPORT.md)

## 0.9.3 · Premium Graphics 2.0

Stacja Północ ma pięć konstrukcji zadaszenia, osobne zaplecza rozbudowy sklepu, warsztatu, myjni i restauracji oraz cztery widoczne częściowe wnętrza. Szczotki myjni reagują na wizytę, a warsztat ma wyposażenie i efekty naprawy. Po ocenie Północy poprawiono architekturę 41 usług i otoczenie sześciu regionów. Flota ma 30 modeli, a 41 ilustracji w Rozbudowie pochodzi z aktualnych scen 3D. [Zakres zmian i ograniczenia](docs/PREMIUM_GRAPHICS_2.md) · [Porównania i nagranie](screenshots/0.9.3/README.md)

Ultra skaluje render 3D do 110% i zachowuje MSAA 4×. Sprawdzono odczyt autentycznego zapisu 0.9.2 oraz podstawowe mechanizmy i podróże między wszystkimi mapami. APK 9003 ma dotychczasowy podpis testowy. Wydajność i działanie natywnego SDK na telefonie wymagają odbioru na Androidzie. [Testy](TEST_REPORT.md) · [Pomiary i koszt detali](docs/PERFORMANCE_093.md)

## 0.9.2 · Reklamy od pierwszego dotknięcia i sklep

AdMob ładuje jednostki w tle po UMP. Pierwsze dotknięcie wyświetla gotową reklamę albo podejmuje jedną próbę oczekiwania do 12 s. Anulowanie i zamknięcie panelu kończą oczekiwanie. Nagroda pozostaje przypisana do jednego potwierdzenia SDK, a BOOST rozlicza te same przedziały co wcześniej.

Sklep ma dziewięć sekcji, autorskie ilustracje, statusy katalogu Google Play, ponowienie żądania i blokadę zakupu bez weryfikacji HTTPS. Podpisany APK ARM64 ma kod 9002 i korzysta z testowych jednostek Google. Właściciel może sprawdzić reklamy na telefonie, a transakcje wymagają odpowiednio skonfigurowanej ścieżki Google Play. [Przyczyny i próby odbiorcze](docs/ANDROID_COMMERCE_092.md) · [Galeria](screenshots/0.9.2/README.md)

## 0.9.1 · Dotyk i rozbudowa

Wspólny panel przewija całą powierzchnią, utrzymuje bezwładność po puszczeniu palca i rozróżnia ruch pionowy od regulacji suwaka. Rozbudowa sortuje gotowe inwestycje, ma cztery zakładki i umożliwia budowę z listy. Dotknięcie budynku albo znacznika otwiera jego własny panel. Pierwsza zmiana prowadzi do zakupu sklepu. Górny HUD zajmuje mniej miejsca, a dolny panel można zwinąć.

Porównano światło w tym samym ujęciu zwykłej rozgrywki. Kod 9001 zachowuje Application ID i certyfikat testowy 0.9.0. Rzeczywiste sprawdzenie ergonomii i wydajności na telefonie pozostaje zadaniem odbiorczym. [Galeria](screenshots/0.9.1/README.md) · [Raport testów](TEST_REPORT.md)

## 0.9.0 · Release Candidate

Kandydat z kodem 9000 i stałym testowym podpisem Androida. Zmieniono tytuł, ekran wczytywania i ikonę aplikacji. Rozbudowa pokazuje następną inwestycję. Dopracowano oświetlenie Alpine Pass i Ocean Coast. Poprawiono granice przyznawania zakupów, ponawianie weryfikacji i komunikaty BOOST.

Przejście renderowane obejmuje sześć map i 41 usług zweryfikowanych również w symulacji testowej. Przeszła migracja zapisów 0.7.0 i 0.8.0. Produkcyjne AAB, prawdziwe testy AdMob i Billing, publiczna polityka i pomiary na telefonach wymagają infrastruktury i urządzeń właściciela. [Audyt i blokery](docs/RELEASE_AUDIT.md) · [Dowody i raporty](TEST_REPORT.md)

## 0.8.0 · Optymalizacja i zgodność Androida

Wersja zawiera cztery profile grafiki, automatyczny wybór, ograniczanie pracy poza kadrem, pulę aut, asynchroniczne podróże i zachowane dane wszystkich lokalizacji. Testowe APK wykorzystuje ten sam certyfikat oraz mniejszy wariant ARM64. Próby płynności, cyklu życia i zakupów na fizycznym Androidzie pozostają otwarte. Weryfikator HTTPS ma gotową instalację bez uruchamiania zewnętrznej usługi. [Status wszystkich wymagań](docs/STAGE7_STATUS.md) · [Weryfikacja urządzeń](docs/ANDROID_QA.md)

## 0.7.0 · BOOST i monetyzacja testowa

- BOOST ×2 jest wspólny dla sześciu regionów, ma 5 minut za film i 30 minut maksymalnej kolejki. Dochód offline korzysta z rzeczywistego przecięcia czasu. Zachowano kupowanie kuponów za walutę gry i zwykłe wypłaty.
- Podpisane APK testowe zawiera natywne AdMob, UMP i Play Billing. Produkcyjne identyfikatory, zweryfikowane konto Play, zaplecze HTTPS i klucz upload AAB pozostają do skonfigurowania przez właściciela. Żadnej produkcyjnej usługi nie uruchomiono. [Reklamy i eksport](docs/MONETIZATION.md) · [Weryfikator zakupów](docs/PLAY_BILLING.md)
- Sklep zawiera rzeczywiste ścieżki płatności z ceną zwracaną przez Play, nagrody darmowe i sześcioterminową przepustkę z 30 progami. Przetestowano logikę i migrację starego zapisu. [Stan etapu 6](docs/STAGE6_STATUS.md)
- Galeria i klip pochodzą z renderowanego silnika. Film oznacza kontrolowane zdarzenie adaptera. Android z aktywnym Google Play jest potrzebny do prób natywnego odtwarzania, zgód, zakupów i zwrotów. [Galeria](screenshots/0.7.0/README.md) · [Raport testów](TEST_REPORT.md)

## 0.6.1 · Sześć działających regionów

- Do Stacji Północ i Copper Mile dołączyły Green Valley, Alpine Pass, Ocean Coast oraz Metro City. Kampania obejmuje 41 usług, 590 zadań rozdziałowych, 22 menedżerów i niezależne zarobki każdego regionu. [Audyt etapu 5](docs/STAGE5_STATUS.md) · [Galeria](screenshots/0.6.1/README.md)
- Meridian Freight, Junction Warehouse, Apex Motors i Crossline przeszły próby tras, wynagrodzeń z obsługi, rozbudowy i zapisu. Dostawy, sprzedaż i odwiedziny mają widoczne skutki w scenie. [Raport testów](TEST_REPORT.md)
- Trzy przebiegi 30-dniowe potwierdziły możliwość otwarcia wszystkich usług bez płatności. Zachowano lokalne zapisy, kalendarz, wydarzenia, kontrakty, kolekcje i prestiż. [Balans](docs/balance-0.6.1.md)
- APK testowe ma kod 6001 i podpis zgodny z lokalnymi wydaniami 0.5.0 oraz 0.6.0. Status publikacji i sposób dodania sekretów opisuje instrukcja. [Instrukcja wydania](docs/ANDROID_SIGNING.md)
- Pomiary wydajności pochodzą z Godota na Linuksie. Próba instalacji i pomiary na fizycznym Androidzie pozostają otwarte. [Wydajność](docs/performance-0.6.1.md)

## 0.6.0 · Ekspansja Copper Mile

- Atlas prowadzi do dwóch grywalnych lokalizacji. Desert Highway ma własny układ i scenerię 3D, dziesięć czynnych usług, niezależną gospodarkę i 160 nowych misji rozdziałowych. Razem ze Stacją Północ jest ich 270. [Zrzuty i nagranie](screenshots/0.6.0/README.md)
- Działa sześć rotacyjnych wydarzeń, siedem rodzajów kontraktów, sześć kolekcji, prestiż z potwierdzeniem i pogoda. Kampania zapisuje oba biznesy atomowo. Odczyt autentycznego zapisu 0.5.0 przeszedł weryfikację. [Zasady gry](docs/EXPANSION.md) · [Testy](TEST_REPORT.md)
- Przygotowano APK z kodem 6000 i stałym certyfikatem, zgodnym z lokalnym 0.5.0. Przebieg publikacji zatrzymał się na brakujących sekretach. [Podpisywanie i migracja APK](docs/ANDROID_SIGNING.md) · [GitHub Actions](https://github.com/kogonowski52-png/HighwayBusinessTycoon/actions/runs/45664015493)
- Green Valley, Alpine Pass, Ocean Coast oraz Metro City są oznaczone w atlasie jako w przygotowaniu. Centrum logistyczne, magazyn, salon i centrum handlowe są w planie. Interfejs przyszłej synchronizacji ma kontrakt danych. [Zakres ekspansji](docs/EXPANSION.md)
- Wydajność oceniono w oknie Godota z rendererem Compatibility. Instalacja, płynność i pamięć na sprzęcie Android wymagają pomiaru. [Raport wydajności](docs/performance-0.6.0.md)

## 0.5.0 · Interfejs i rytm Trasy 17

- Dostępne są ekran startowy, zwięzły HUD, panele obsługi, kolekcja 15 menedżerów, nagrody awansu, finanse i offline, pomoc, licencje, prywatność oraz sklep za środki z gry. Kalendarz ma 30 nagród, a osiągnięcia 50 odznak z zapisem. [Galeria](screenshots/0.5.0/README.md)
- Kamera obsługuje dotyk i mysz oraz podąża za modernizacją. Animacje świata wynikają z wizyt i zakupów. Oryginalne utwory i efekty działają na trzech regulowanych kanałach.
- Sprawdzono zapis utworzony przez wersję 0.4.0 oraz regresję jej 11 usług. Koszty, stawki i trasy zweryfikowano tym samym symulatorem balansu. [Raport testów](TEST_REPORT.md)
- Podpisany APK z tagu `v0.5.0` opublikowano w GitHub Releases i zweryfikowano po pobraniu. [APK Android](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/download/v0.5.0/HighwayBusinessTycoon-0.5.0-debug.apk)
- Instalacja, płynność po rozgrzaniu, wibracje i rzeczywiste wycięcia wymagają sprawdzenia na Androidzie. Diagnostyka ekranu i liczniki renderera pochodzą z okna Godota na Linuxie. [Raport wydajności](docs/performance-0.5.0.md)

## 0.4.0 · Rozwój Trasy 17

- Pierwotna lokalizacja ma 11 działających usług i 26 stanowisk. Wulkanizacja, parking TIR i ładowarki EV mają własne modele, pracowników, cenniki, kolejki i wyposażenie widoczne przy rozbudowie. [Zrzuty z gry](screenshots/0.4.0/README.md)
- Poziomy gracza, 110 nowych misji, 15 kart menedżerów i rozbudowa zarobków offline działają za waluty zdobywane w grze. Samouczek prowadzi przez rzeczywiste tankowanie, zakup i zatrudnienie. [Projekt gry](GAME_DESIGN.md)
- Migracja zachowuje dotychczasowych pracowników, karty, ustawienia i niewypłacone wpływy. Symulator przechodzi sześć horyzontów na trzech ziarnach. [Raport testów](TEST_REPORT.md) · [Balans](docs/balance-0.4.0.md)
- Podpisany testowy APK z tagu `v0.4.0` został opublikowany i zweryfikowany po pobraniu. [APK Android](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/download/v0.4.0/HighwayBusinessTycoon-0.4.0-debug.apk)
- Test instalacji, dźwięku, wibracji i płynności na fizycznym Androidzie pozostaje otwarty. Charakterystyka zarobków offline opiera się na lokalnym zegarze i limicie naliczania.

## 0.3.2 · Przebudowa geometrii Trasy 17

- Główna stacja ma pięć różniących się konstrukcji. Przełęcz została wybrana po porównaniu z Łukiem i Tarasem w oknie Godota. Otwarty sklep i czynny warsztat mają własne modele wyposażenia. [Galeria i porównanie](screenshots/0.3.2/README.md)
- Ruch i układ stanowisk przeszły testy rozgrywki. Profil utworzony w `7ea8bf9` otwiera się z portfelem, rozbudową, pracownikiem, językiem i trybem oszczędnym. [Raport testów](TEST_REPORT.md)
- GitHub Actions zbudował i opublikował testowy APK Android z tagu `v0.3.2`. Pobrany plik przeszedł weryfikację podpisu, manifestu i sumy kontrolnej. [Pobierz APK](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/download/v0.3.2/HighwayBusinessTycoon-0.3.2-debug.apk)

## 0.3.1 · Modernizacja wizualna

- Stacja, Trasa 17 i osiem działających usług mają nową oprawę. Pięć progów dachów, wydzielona wiata TIR i animowane elementy oświetlenia są dostępne w uruchomionej grze.
- Kremowy HUD i widok ortograficzny zachowują obsługę w pionie, języki PL i EN oraz tryby 60 i 30 FPS. Zmiany przeszły próby pętli rozgrywki, zapisu i działania paneli. [Raport testów](TEST_REPORT.md)
- Porównanie zrzutów i galeria powstały w Godocie z istniejącej sceny Trasy 17. [Galeria](screenshots/README.md)

## 0.3.0 · Ekonomia i działający kompleks

- Działają stacja paliw, sklep, parking, myjnia, warsztat, restauracja, motel i osobny plac obsługi TIR. Kierowcy wybierają usługi według profilu, wjeżdżają na plac, czekają, zajmują przydzielone stanowisko i wyjeżdżają.
- Osiem usług obsługuje poziomy 1–100, progi pojemności, cztery tryby zakupu i oddzielne stawki. Fizyka ruchu korzysta z rezerwacji, odstępów i odzyskiwania po blokadzie.
- Pracownicy widoczni w świecie wykonują zadania, zyskują doświadczenie i awansują. Pięć kart menedżerów daje osobne efekty. Cele, osiągnięcia i rotujące wydarzenia pozwalają rozwijać kompleks za waluty zdobywane w grze.
- Dochód offline, atomowy zapis i odzyskiwanie obsługują istniejące profile. Opcjonalny moduł reklamowy działa w wariancie eksportu Android z odpowiednią konfiguracją. Podstawowy APK debug nadal działa offline.
- APK debug 0.3.0 został zbudowany z tagu `v0.3.0` przez GitHub Actions i udostępniony jako wydanie testowe. [Pobierz APK](https://github.com/kogonowski52-png/HighwayBusinessTycoon/releases/download/v0.3.0/HighwayBusinessTycoon-0.3.0-debug.apk)

Fizyczne testy Androida, pomiary wydajności i wyświetlenie reklamy z docelową konfiguracją wymagają urządzenia. Projekt rozgrywa się w kompleksie Trasy 17. Kolejne lokalizacje i publikacja sklepowa są w planie.

[Raport testów](TEST_REPORT.md) · [Symulacja ekonomii](docs/balance-0.3.0.md)

## 0.2.0 · Przebudowa oprawy Stacji Północ

- Ta sama grywalna lokalizacja z nową architekturą, autorskim otoczeniem, czterema porami dnia i kamerą mapy.
- Siedem dopracowanych obiektów w świecie gry. Stacja paliw zachowała obsługę klienta, ekonomię, zapis i pięć poziomów. Każdy zakup dodaje osobny moduł 3D i animację budowy.
- Flota 20 osobnych nadwozi GLB przejeżdża przez teren, z animacją kół i świateł oraz dwoma wariantami lakieru na model.
- Osiem ról używa własnych mundurów, akcesoriów i wspólnego szkieletu z dziewięcioma animacjami. Czynności personelu widać w otoczeniu gry.
- Grywalny dystrybutor ma widoczny wąż i pistolet tankowania, a wypłata uruchamia monety. Myjnia, warsztat i krajobraz mają własne cząsteczki.
- Tryb 30 FPS korzysta z mniejszej skali 3D i lżejszych efektów. Projekt nadal używa Godot Compatibility i działa lokalnie.

### Ówczesny zakres

Przychód i rozwój obejmują stację paliw. Sklep, myjnia, restauracja, warsztat, motel i parking mają modele oraz czynności w świecie, a ich własne transakcje i ulepszenia są w planie rozwoju. Pracownicy widoczni na mapie są postaciami otoczenia. System zatrudniania, automatyzacja i kolejki wielostanowiskowe pozostają oddzielnym etapem.

Zapis z 0.1.0 zachowuje poziom, ustawienia i środki. Materiały sprawdzono w renderze Compatibility i przygotowano APK debug. Pomiar 30 i 60 FPS na fizycznych urządzeniach, test wycięć ekranu i eksport iOS wymagają sprzętu docelowego. Szczegóły są w [raporcie testów](TEST_REPORT.md).
