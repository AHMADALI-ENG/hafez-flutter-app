import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/app/tab_history.dart';

void main() {
  late ProviderContainer container;
  late TabHistory history;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
    history = container.read(tabHistoryProvider.notifier);
  });

  List<int> stack() => container.read(tabHistoryProvider);

  test('starts empty: nothing to go back to', () {
    expect(stack(), isEmpty);
    expect(history.back(), isNull);
  });

  test('walks back through the visited tabs in reverse order', () {
    history
      ..visit(from: 0, to: 1)
      ..visit(from: 1, to: 2)
      ..visit(from: 2, to: 4);
    expect(stack(), [0, 1, 2]);
    expect(history.back(), 2);
    expect(history.back(), 1);
    expect(history.back(), 0);
    expect(history.back(), isNull);
  });

  test('selecting the same tab does nothing', () {
    history.visit(from: 1, to: 1);
    expect(stack(), isEmpty);
  });

  test('going back to the previous tab by tapping it undoes instead of stacking',
      () {
    history.visit(from: 0, to: 1);
    history.visit(from: 1, to: 0);
    expect(stack(), isEmpty);
  });

  test('history is capped so it cannot grow forever', () {
    for (var i = 0; i < 100; i++) {
      history.visit(from: i.isEven ? 1 : 2, to: i.isEven ? 2 : 3);
    }
    expect(stack().length, lessThanOrEqualTo(TabHistory.maxDepth));
  });
}
