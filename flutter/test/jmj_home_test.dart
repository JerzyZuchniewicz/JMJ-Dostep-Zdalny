import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_hbb/desktop/widgets/jmj_home.dart';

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
