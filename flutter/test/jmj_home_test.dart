import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/jmj_home.dart';
import 'package:flutter_hbb/desktop/widgets/jmj_access.dart';

Widget home({double textScale = 1}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
        child: const Scaffold(
          body: JmjHome(
            receiving: Text('Numer i hasło klienta'),
            assisting: TextField(decoration: InputDecoration(labelText: 'ID klienta')),
            footer: Text('Gotowe'),
          ),
        ),
      ),
    );

void main() {
  testWidgets('Client and service branding at 150 percent', (tester) async {
    for (final receive in [true, false]) {
      await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
          child: Scaffold(body: SizedBox(width: 280,
              child: JmjHeading(receiveOnly: receive))),
        ),
      ));
      expect(find.text('JMJ Sp. z o.o.'), findsOneWidget);
      expect(find.text(receive ? 'Otrzymuję pomoc' : 'JMJ Serwis'), findsOneWidget);
      expect(find.text('Udzielam pomocy'), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Background access reports the window policy and opens security',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var requiresWindow = true;
    var opened = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: JmjAccessButton(
          installed: true,
          check: () async => JmjAccessCheck(
            service: true,
            requiresWindow: requiresWindow,
            acceptsPassword: true,
            hasPermanentPassword: true,
            control: true,
            online: true,
          ),
          openSettings: () => opened = true,
        ),
      ),
    ));
    await tester.tap(find.text('Sprawdź stały dostęp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Zezwól na połączenia'), findsOneWidget);
    expect(find.textContaining('pozwalają zamknąć'), findsNothing);
    expect(opened, isFalse);
    await tester.tap(find.text('Otwórz zabezpieczenia'));
    await tester.pumpAndSettle();
    expect(opened, isTrue);
    requiresWindow = false;
    await tester.tap(find.text('Sprawdź stały dostęp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('pozwalają zamknąć'), findsOneWidget);
    expect(find.textContaining('Zezwól na połączenia'), findsNothing);
    expect(find.textContaining('Stałe hasło jest ustawione'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Stopped service and manual approval never imply unattended access',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: JmjAccessCheck(
            service: false,
            requiresWindow: false,
            acceptsPassword: false,
            hasPermanentPassword: true,
            control: false,
            online: false,
          ),
        ),
      ),
    ));
    expect(find.textContaining('Nie potwierdzono działania usługi'), findsOneWidget);
    expect(find.textContaining('zmień sposób akceptacji'), findsOneWidget);
    expect(find.textContaining('Stałe hasło jest ustawione'), findsNothing);
    expect(find.textContaining('Brak potwierdzenia połączenia'), findsOneWidget);
  });

  testWidgets('Portable client explains installation without checking secrets',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: JmjAccessButton(
          installed: false,
          check: () => throw StateError('Unexpected service check'),
          openSettings: null,
        ),
      ),
    ));
    await tester.tap(find.text('Sprawdź stały dostęp'));
    await tester.pumpAndSettle();
    expect(find.textContaining('JMJ Dostęp Zdalny z pliku MSI'), findsOneWidget);
    expect(find.text('Otwórz zabezpieczenia'), findsNothing);
  });

  testWidgets('Client sees receiving help first; technician retains entered ID',
      (tester) async {
    await tester.pumpWidget(home());
    expect(find.text('Numer i hasło klienta'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Udzielam pomocy'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '123456789');
    await tester.tap(find.text('Otrzymuję pomoc'));
    await tester.pumpAndSettle();
    expect(find.text('Numer i hasło klienta'), findsOneWidget);
    await tester.tap(find.text('Udzielam pomocy'));
    await tester.pumpAndSettle();
    expect(find.text('123456789'), findsOneWidget);
    expect(find.text('Gotowe'), findsOneWidget);
  });

  for (final scale in [1.0, 1.25, 1.5]) {
    testWidgets('Role controls remain usable at text scale $scale', (tester) async {
      await tester.binding.setSurfaceSize(const Size(640, 480));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(home(textScale: scale));
      await tester.tap(find.text('Udzielam pomocy'));
      await tester.pumpAndSettle();
      expect(find.byType(TextField), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('File transfer is a visible action with clipboard guidance', (tester) async {
    var requested = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 280,
            child: MediaQuery(
              data: const MediaQueryData(textScaler: TextScaler.linear(1.5)),
              child: JmjTransferActions(onTransfer: () => requested = true),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Prześlij pliki'));
    expect(requested, isTrue);
    expect(find.textContaining('Ctrl+C'), findsOneWidget);
    expect(find.textContaining('Ctrl+V'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
