import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/app/bootstrap.dart';
import 'package:hafiz/app/bootstrap_app.dart';

void main() {
  testWidgets('shows the recovery screen instead of crashing', (tester) async {
    var loads = 0;
    var erases = 0;

    await tester.pumpWidget(
      BootstrapApp(
        loader: () async {
          loads++;
          throw const DatabaseKeyMissingException();
        },
        eraser: () async {
          erases++;
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('We could not open your data'), findsOneWidget);
    expect(loads, 1);

    // "Try again" runs the loader again.
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(loads, 2);
    expect(find.text('We could not open your data'), findsOneWidget);

    // Erasing needs an explicit confirmation.
    await tester.tap(find.text('Erase local data'));
    await tester.pumpAndSettle();
    expect(find.text('Erase all local data?'), findsOneWidget);
    expect(erases, 0);

    await tester.tap(find.text('Erase'));
    await tester.pumpAndSettle();
    expect(erases, 1);
    expect(loads, 3); // boots again as a fresh install
  });

  testWidgets('cancelling the erase dialog erases nothing', (tester) async {
    var erases = 0;
    await tester.pumpWidget(
      BootstrapApp(
        loader: () async => throw Exception('boom'),
        eraser: () async {
          erases++;
        },
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Erase local data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(erases, 0);
    expect(find.text('We could not open your data'), findsOneWidget);
  });
}
