import 'package:flutter/material.dart';

const jmjRequireOpenWindow = 'allow-only-conn-window-open';
const jmjBackgroundLabel = 'Zezwalaj na połączenia, nawet gdy okno programu '
    'JMJ Dostęp Zdalny jest zamknięte';

class JmjAccessCheck extends StatelessWidget {
  const JmjAccessCheck({
    super.key,
    required this.service,
    required this.requiresWindow,
    required this.acceptsPassword,
    required this.hasPermanentPassword,
    required this.control,
    required this.online,
  });

  final bool service;
  final bool requiresWindow;
  final bool acceptsPassword;
  final bool hasPermanentPassword;
  final bool control;
  final bool online;

  @override
  Widget build(BuildContext context) {
    Widget item(bool ok, String success, String action) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                ok ? Icons.check_circle_outline : Icons.error_outline,
                size: 20,
                color: ok
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).colorScheme.error,
                semanticLabel: ok ? 'Potwierdzono' : 'Sprawdź',
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(ok ? success : action)),
            ],
          ),
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        item(service, 'Usługa JMJ działa w tle.',
            'Nie potwierdzono działania usługi JMJ. Sprawdź ją w ustawieniach ogólnych.'),
        item(!requiresWindow, 'Ustawienia pozwalają zamknąć okno JMJ.',
            'Zezwól na połączenia przy zamkniętym oknie JMJ.'),
        item(acceptsPassword, 'Dozwolone jest łączenie za pomocą hasła.',
            'W sekcji „Hasło” zmień sposób akceptacji połączeń na „Hasło”.'),
        if (service && acceptsPassword)
          item(hasPermanentPassword, 'Stałe hasło jest ustawione i włączone.',
              'Wybierz „Użyj stałego hasła” i sprawdź, czy hasło jest ustawione.'),
        item(control, 'Zezwolono na obsługę klawiatury i myszy.',
            'W uprawnieniach zezwól na obsługę klawiatury i myszy.'),
        item(online, 'JMJ ma połączenie z serwerem.',
            'Brak potwierdzenia połączenia z serwerem. Sprawdź sieć i stan JMJ.'),
        const Divider(height: 24),
        const Text('To kontrola ustawień na tym komputerze. '
            'Przed wyjściem zablokuj ekran (Win+L) i sprawdź połączenie '
            'z drugiego urządzenia. Komputer musi pozostać włączony i nie może zasnąć.'),
      ],
    );
  }
}

class JmjAccessButton extends StatelessWidget {
  const JmjAccessButton({
    super.key,
    required this.installed,
    required this.check,
    required this.openSettings,
  });

  final bool installed;
  final Future<JmjAccessCheck> Function() check;
  final VoidCallback? openSettings;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      icon: const Icon(Icons.desktop_windows_outlined, size: 19),
      label: const Text('Sprawdź stały dostęp'),
      onPressed: () async {
        final result = installed ? check() : null;
        final configure = await showDialog<bool>(
          context: context,
          builder: (dialog) => AlertDialog(
            scrollable: true,
            title: const Text('Stały dostęp do tego komputera'),
            content: SizedBox(
              width: 440,
              child: result == null
                  ? const Text('Korzystasz z wersji przenośnej. Aby połączyć się '
                      'po zamknięciu okna lub po restarcie, zainstaluj '
                      'JMJ Dostęp Zdalny z pliku MSI jako administrator.')
                  : FutureBuilder<JmjAccessCheck>(
                      future: result,
                      builder: (_, snapshot) {
                        if (snapshot.hasError) {
                          return const Text('Nie udało się sprawdzić ustawień. '
                              'Zamknij to okno i spróbuj ponownie.');
                        }
                        return snapshot.data ?? const LinearProgressIndicator();
                      },
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialog),
                child: const Text('Zamknij'),
              ),
              if (installed && openSettings != null)
                ElevatedButton(
                  onPressed: () => Navigator.pop(dialog, true),
                  child: const Text('Otwórz zabezpieczenia'),
                ),
            ],
          ),
        );
        if (configure == true && context.mounted) openSettings?.call();
      },
    );
  }
}
