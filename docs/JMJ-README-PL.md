# JMJ Dostęp Zdalny 1.0.1 — wydanie do testów

Zmodyfikowany RustDesk 1.5.4 dla Windows x64, pod nazwą JMJ. Pierwszy etap
korzysta z domyślnych publicznych serwerów projektu RustDesk. Nie wymaga
serwera ALPLAST ani wpisywania jego adresu. Uruchomienie ALPLAST i przełącznik
profilów należą do kolejnego etapu.

## Uruchomienie u klienta

1. Do pomocy jednorazowej uruchom plik `JMJ-Dostep-Zdalny-1.0.1-x86_64-portable.exe`.
2. Na otwartym widoku „Otrzymuję pomoc” poczekaj na gotowość połączenia. Przekaż serwisantowi JMJ swój identyfikator
   i jednorazowe hasło albo zaakceptuj jego prośbę o dostęp w programie.
3. Na drugim komputerze serwisant wybiera „Udzielam pomocy”, wpisuje ten identyfikator i naciska „Połącz”.
4. Po pomocy rozłącz połączenie. Program zachowuje mechanizmy zgody,
   uwierzytelniania i szyfrowania RustDesk.

Do instalacji stałej służy plik `.msi` lub plik kończący się na `-install.exe`.
Instalator wymaga uprawnień administratora. Instalacja sama nie ustawia
stałego hasła ani nie udziela zdalnego dostępu bez uwierzytelnienia.

Wersja JMJ używa własnej nazwy usługi, katalogu i ustawień. Nie przejmuje
zapisanych połączeń ani haseł istniejącej instalacji RustDesk.

## Przesyłanie plików i schowek: serwisant → klient

- W widoku „Udzielam pomocy” wpisz numer klienta i wybierz „Prześlij pliki”.
  Otworzy się istniejący menedżer plików RustDesk, po uwierzytelnieniu lub zgodzie klienta.
  Wskaż plik po stronie lokalnej, katalog po stronie klienta i wyślij plik.
- W aktywnej sesji pulpitu skopiuj tekst na komputerze serwisanta (Ctrl+C),
  kliknij miejsce docelowe na pulpicie klienta i wklej (Ctrl+V).
- Na Windows można też skopiować plik w Eksploratorze serwisanta i wkleić go
  do otwartego katalogu w Eksploratorze klienta. Duże pliki wygodniej przesyłać
  menedżerem plików, który pokazuje postęp.

Wykorzystano mechanizmy RustDesk bez zmian protokołu. Schowek tekstowy,
uprawnienie transferu plików i kopiowanie plików przez schowek są domyślnie
dostępne w czystej konfiguracji; zapisane ograniczenia użytkownika i cofnięcie
uprawnień przez klienta pozostają skuteczne. Nie wymuszamy dostępu po jego odmowie.
Wymagany kierunek serwisant → klient nie oznacza nowej blokady kierunku odwrotnego.

Test odbiorczy na dwóch komputerach w różnych sieciach jest nadal wymagany:

1. Połącz się przez publiczne serwery, potwierdzając zgodę/hasło oraz sterowanie myszą i klawiaturą.
2. Skopiuj u serwisanta tekst „JMJ — próba schowka: zażółć gęślą jaźń 123”
   i wklej go w Notatniku klienta; porównaj cały tekst.
3. Prześlij mały plik przez „Prześlij pliki”, a drugi przez Ctrl+C/Ctrl+V
   pomiędzy Eksploratorami. Porównaj SHA256 oryginału i kopii
   (PowerShell: Get-FileHash -Algorithm SHA256 <ścieżka>).
4. Cofnij u klienta uprawnienia schowka/plików i sprawdź, czy operacje zostają
   zablokowane; przywróć je za zgodą klienta i sprawdź ponownie.
5. Zakończ sesję i potwierdź utratę sterowania oraz brak dalszej synchronizacji schowka.

Sama kompilacja ani testy jednostkowe nie potwierdzają wykonania tych pięciu kroków.

## Zmiany 1.0.1

Domyślny widok „Otrzymuję pomoc” pokazuje dane klienta; „Udzielam pomocy”
udostępnia łączenie, przycisk przesyłania plików i historię. Powiększono numer
i hasło, dodano przyciski ich kopiowania. Odnośnik źródeł i AGPL przeniesiono
do stopki. Z ekranu Windows usunięto zachętę do własnego serwera, a pustą
historię opisuje „Brak ostatnich połączeń”. W małym oknie widoki można przewijać.
Zmiany dotyczą interfejsu Windows; mechanizmy zgody, uwierzytelniania,
schowka i przesyłania plików pozostają upstream. MSI ma wersję 1.5.4.2,
wersja produktu JMJ to 1.0.1, a baza RustDesk pozostaje 1.5.4.

## Co publikujemy

Przy wydaniu dla klientów publikujemy pliki instalacyjne wraz z:

- `SHA256SUMS.txt` — sumy kontrolne plików;
- `JMJ-Dostep-Zdalny-1.0.1-source.tar.gz` — kompletny pakiet źródeł,
  obejmujący również przypięty podmoduł `hbb_common`;
- `SOURCE-INFO.json`, `ZRODLA-I-LICENCJA.txt` i `LICENCE`.

Publiczny fork musi pozostać dostępny. Link w oknie programu prowadzi do
konkretnego commita, z którego zbudowano tę wersję. Zachowano autorstwo
RustDesk i licencję AGPL-3.0. Zmiany JMJ, wykonane 7.12.2026, obejmują branding,
identyfikator systemowy, informacje o źródłach i pakowanie Windows.

Ta droga budowy nie korzysta z certyfikatu podpisującego producenta RustDesk.
Bez własnego podpisu Authenticode Windows może pokazać nieznanego wydawcę.
Nie należy polecać wyłączania zabezpieczeń Windows. Certyfikat i podpis JMJ
można dodać do procesu wydawania osobno.

## Budowa na GitHub Actions

1. Utwórz publiczny fork `rustdesk/rustdesk`, np. `JMJ-Dostep-Zdalny`.
2. Wgraj gałąź `jmj-v1`, bazującą na tagu RustDesk `1.5.4`, commit
   `244a2dc3e66453747902824b618f5a73dfd17d80`.
3. Włącz GitHub Actions w forku i uruchom workflow `JMJ Windows v1 — public servers`
   na gałęzi `jmj-v1`. Dodanie gałęzi również uruchamia ten workflow.
4. Pobierz artefakt `JMJ-Dostep-Zdalny-1.0.1-windows-x64` z udanego uruchomienia.

Workflow `.github/workflows/jmj-windows.yml` adaptuje oficjalny job Windows z
`flutter-build.yml`: zachowuje przypięte wersje Rust/Flutter/vcpkg, kontrolę
sum pobieranego silnika i sterowników, generowanie mostu oraz pakowanie EXE/MSI.
Korzysta z oficjalnych `bridge.yml` i `third-party-RustDeskTempTopMostWindow.yml`.
Nie wymaga sekretów producenta, nie publikuje samoczynnie wydania ani nie
umieszcza w kodzie danych prywatnego serwera. Nie buduje lokalnie Rust + Flutter.

GitHub może wymagać, aby workflow z `workflow_dispatch` znajdował się również
na domyślnej gałęzi forka. Pierwszy push gałęzi `jmj-v1` jest niezależnym wyzwalaczem;
jeżeli potrzebne będzie ręczne ponowienie, ustaw ją jako domyślną gałąź forka
albo użyj „Re-run jobs” dla istniejącego uruchomienia.

## Warunki uznania za gotowe

Sam kod lub przygotowany workflow nie oznacza gotowego programu. Wymagane są:

- udana kompilacja Windows i testy Rust;
- zgodna nazwa i ikona, odczyt wersji pliku;
- instalacja MSI, uruchomiona usługa JMJ i poprawna deinstalacja;
- uruchomienie pliku przenośnego i instalatora EXE na Windows;
- rzeczywiste połączenie dwóch komputerów przez publiczne serwery:
  poprawna zgoda/hasło, obraz, klawiatura i mysz, zakończenie sesji;
- sprawdzenie polskich znaków i skali ekranu 100%, 125%, 150% oraz działającego
  odnośnika do źródeł.

Pierwsze trzy grupy kontroluje workflow; test dwóch komputerów i ocena ekranu
wymagają osobnego potwierdzenia. Dopiero wtedy pliki przekazujemy Darkowi do
publikacji na stronie JMJ.

## Zakres zmian w istniejącym kodzie

`core_main.rs` inicjuje nazwę przed wczytaniem konfiguracji Windows; `common.rs`
i pięć miejsc w `platform/windows.rs` używają poprawnego identyfikatora URI
i rejestru. Ten sam identyfikator stosują skróty ostatnich połączeń w
`ui_session_interface.rs`, odczyt skrótu w `core_main.rs` i odczyt opcji instalacji
w `windows/verified_update.rs`. Pozostałe mechanizmy serwerów, połączeń, haseł i zgód zachowują kod
upstream. Widoki główny i „O programie” dodają nazwę i ofertę źródeł.
Metadane i zasoby Windows zawierają branding JMJ. Preprocesor MSI uruchamia
EXE bez powłoki, aby obsłużyć spacje w ścieżce; MSI używa strony kodowej 1250.
Tekst AGPL w instalatorze pochodzi z oryginalnego `LICENCE` i zawiera informację
o zmianach JMJ. Brak zmian w podmodule `hbb_common`.
