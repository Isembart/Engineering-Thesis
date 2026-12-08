![](./.github/images/title.png)

System do monitorowania przybliżonej ilości ludzi w pomieszczeniach wykorzystujący pasywne skanowanie sieci WiFi oraz Bluetooth.

Skanowanie jest dokonywane przez mikrokontrolery wyposażone w układ ESP32 obsługujący łączność bezprzewodową. Dane są przesyłane do centralnego serwera, gdzie mogą zostać zagregowane i wyświetlone w wygodny sposób w aplikacji mobilnej lub na stronie.

<h1>Po co?</h1>

![](./.github/images/why.jpg)

Lubisz czekać w kolejce do sklepu? Ja też nie.

<h1>Jak to działa?</h1>

![](./.github/images/listen.jpg)

Mikrokontroler skanuje sieć przez określony czas:
- Skan WiFi:
  Płytka przeskakuje pomiędzy kanałami WiFi i w trybie monitorowania karty sieciowej odbiera ramki zarządzające. Z ramek probe request, które telefony same wysyłają szukając znanych sieci, odczytywany jest adres MAC nadawcy.
- Skan Bluetooth: 
  Mikrokontroler wykonuje skanowanie urządzeń i zlicza ich ilość na podstawie adresu MAC. 
  Ze względu na specyfikację płytki wykorzystuję technologię BLE zamiast klasycznego Bluetooth.

Z płytki wychodzi wyłącznie liczba wykrytych urządzeń, adresy MAC nie są nigdzie zapisywane. Szczegóły w sekcji [Prywatność](#prywatność).

Dane można wyświetlić w aplikacji mobilnej.

![](./.github/images/overview.png)

# Technologie
![](./.github/images/techstack.png)


# Setup

Projekt `./board` - oprogramowanie płytki dostosowane do mikrokontrolera Seeed Studio Xiao ESP32C6. 

### Serwer

- Stwórz plik `./server/.env` i uzupełnij go danymi według wzoru w `./server/.env.example`.

Migracje bazy danych zostaną wykonane automatycznie przy pierwszym uruchomieniu serwera.


### Mikrokontroler

- Kompilacja i flash płytki
    `pio run -t upload`

- Konfiguracja płytki (WiFi, adres serwera, antena) nie jest częścią oprogramowania. Stwórz plik `./board/provision/<miejsce>.json` według wzoru w `./board/provision/example.json` i wgraj go przez USB:
    `~/.platformio/penv/bin/python provision.py provision/<miejsce>.json`

    Wgranie konfiguracji zastępuje całą poprzednią. Konfigurację można zmienić wyłącznie przez USB - aktualizacja zdalna jej nie nadpisuje. Płytka bez konfiguracji czeka na nią i nie rozpoczyna skanowania.

- Aktualizacja zdalna (OTA): wersją oprogramowania jest liczba commitów w repozytorium. Aby opublikować nową wersję trzeba wgrać firmware do odpowiedniego folderu na serwerze, domyślnie (według schematu w .env.example) ./firmware. Plik MUSI mieć numer wersji jako nazwę (np. 103.bin).
    `./publish.sh <output dir>` - skrypt tworzący obraz płytki z nazwą równą ilości commitów z brancha main. 

    Każda płytka pobierze nową wersję przy najbliższym połączeniu z serwerem. Jeśli po aktualizacji płytka nie zdoła połączyć się z serwerem, automatycznie wróci do poprzedniej wersji.

**Włączenie zewnętrznej anteny bez jej wcześniejszego podłączenia może spowodować uszkodzenie płytki.** 

Połączenie PEAP jest wykorzystywane zamiast standardowego WPA2. Jest to funkcja pozwalająca łączyć się do sieci Eduroam na kampusie uczelni.

### Aplikacja mobilna

```
cd ./app
flutter run
```

Adres serwera ustawiany jest wewnątrz aplikacji.

# Prywatność

System nie zapisuje adresów MAC ani innych identyfikatorów urządzeń i nigdzie ich nie wysyła.

- Nasłuch jest pasywny: płytka nie łączy się z telefonami i niczego do nich nie wysyła. Skan BLE również jest pasywny, bez zapytań do urządzeń.
- Ramki z danymi użytkowników odrzuca filtr układu radiowego, więc treść komunikacji nie trafia do programu. Z odebranej ramki odczytywany jest tylko adres nadawcy i siła sygnału.
- Adres MAC jest od razu zamieniany na skrót FNV-1a, a oryginalny adres nadpisywany zerami. Skróty służą tylko do tego, żeby nie policzyć tego samego urządzenia dwa razy. Leżą wyłącznie w pamięci RAM przez jeden cykl pomiaru (domyślnie około minuty) i są kasowane po wysłaniu wyniku. Nic nie trafia do pamięci trwałej.
- Na serwer trafia tylko identyfikator płytki i liczba urządzeń, serwer dopisuje czas otrzymania. Baza nie zawiera żadnych danych o osobach.

FNV-1a nie jest funkcją kryptograficzną: znając skrót, da się odtworzyć adres, sprawdzając po kolei możliwe adresy MAC. Sam skrót nie zapewnia więc anonimowości. Chroni ją to, że skróty nie opuszczają pamięci RAM płytki i istnieją tylko do końca cyklu.