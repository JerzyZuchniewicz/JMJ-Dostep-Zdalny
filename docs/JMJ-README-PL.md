# JMJ Dostęp Zdalny — pierwsze wydanie

Zmodyfikowany RustDesk 1.5.4 dla Windows x64, pod nazwą JMJ. Pierwszy etap
korzysta z domyślnych publicznych serwerów projektu RustDesk. Nie wymaga
serwera ALPLAST ani wpisywania jego adresu. Uruchomienie ALPLAST i przełącznik
profilów należą do kolejnego etapu.

## Uruchomienie u klienta

1. Do pomocy jednorazowej uruchom plik `JMJ-Dostep-Zdalny-1.0.0-x86_64-portable.exe`.
2. Poczekaj na gotowość połączenia. Przekaż serwisantowi JMJ swój identyfikator
   i jednorazowe hasło albo zaakceptuj jego prośbę o dostęp w programie.
3. Na drugim komputerze serwisant wpisuje ten identyfikator i łączy się.
4. Po pomocy rozłącz połączenie. Program zachowuje mechanizmy zgody,
   uwierzytelniania i szyfrowania RustDesk.

Do instalacji stałej służy plik `.msi` lub plik kończący się na `-install.exe`.
Instalator wymaga uprawnień administratora. Instalacja sama nie ustawia
stałego hasła ani nie udziela zdalnego dostępu bez uwierzytelnienia.

Wersja JMJ używa własnej nazwy usługi, katalogu i ustawień. Nie przejmuje
zapisanych połączeń ani haseł istniejącej instalacji RustDesk.

## Co publikujemy

Przy wydaniu dla klientów publikujemy pliki instalacyjne wraz z:

- `SHA256SUMS.txt` — sumy kontrolne plików;
- `JMJ-Dostep-Zdalny-1.0.0-source.tar.gz` — kompletny pakiet źródeł,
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
4. Pobierz artefakt `JMJ-Dostep-Zdalny-1.0.0-windows-x64` z udanego uruchomienia.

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
