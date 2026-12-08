import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/core/theme/app_theme.dart';
import 'package:hafiz/core/widgets/widgets.dart';

import '../../helpers/test_app.dart';

void main() {
  group('EmptyStateView', () {
    testWidgets('shows content and fires the action', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapForTest(
          EmptyStateView(
            icon: Icons.inbox,
            title: 'No items',
            message: 'Add your first one',
            actionLabel: 'Add',
            onAction: () => taps++,
          ),
        ),
      );
      expect(find.text('No items'), findsOneWidget);
      expect(find.text('Add your first one'), findsOneWidget);
      await tester.tap(find.text('Add'));
      expect(taps, 1);
    });

    testWidgets('hides the button when no action is given', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          const EmptyStateView(icon: Icons.inbox, title: 'T', message: 'M'),
        ),
      );
      expect(find.byType(FilledButton), findsNothing);
    });
  });

  group('ErrorStateView', () {
    testWidgets('shows default texts and retries', (tester) async {
      var retries = 0;
      await tester.pumpWidget(
        wrapForTest(ErrorStateView(onRetry: () => retries++)),
      );
      expect(find.text('Something went wrong'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      expect(retries, 1);
    });
  });

  group('LoadingView', () {
    testWidgets('shows a spinner and the default message', (tester) async {
      await tester.pumpWidget(wrapForTest(const LoadingView()));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Loading…'), findsOneWidget);
    });
  });

  group('HafizButton', () {
    testWidgets('calls onPressed when enabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapForTest(HafizButton(label: 'Save', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    });

    testWidgets('ignores taps while loading (no double submit)',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        wrapForTest(
          HafizButton(label: 'Save', isLoading: true, onPressed: () => taps++),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      await tester.pump();
      expect(taps, 0);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(
        wrapForTest(const HafizButton(label: 'Save', onPressed: null)),
      );
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
    });
  });

  group('HafizTextField', () {
    testWidgets('sensitive fields obscure text and disable suggestions',
        (tester) async {
      await tester.pumpWidget(
        wrapForTest(const HafizTextField(label: 'PIN', sensitive: true)),
      );
      final field = tester.widget<TextField>(find.byType(TextField));
      expect(field.obscureText, isTrue);
      expect(field.enableSuggestions, isFalse);
      expect(field.autocorrect, isFalse);
    });

    testWidgets('shows validation errors', (tester) async {
      final formKey = GlobalKey<FormState>();
      await tester.pumpWidget(
        wrapForTest(
          Form(
            key: formKey,
            child: HafizTextField(
              label: 'Name',
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
          ),
        ),
      );
      expect(formKey.currentState!.validate(), isFalse);
      await tester.pump();
      expect(find.text('Required'), findsOneWidget);
    });
  });

  group('StatusChip', () {
    testWidgets('renders its label in light and dark themes', (tester) async {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        await tester.pumpWidget(
          wrapForTest(
            const StatusChip(label: 'Active', tone: ChipTone.success),
            theme: theme,
          ),
        );
        expect(find.text('Active'), findsOneWidget);
      }
    });
  });

  group('showHafizConfirmDialog', () {
    Future<void> openDialog(WidgetTester tester, void Function(bool) onResult) {
      return tester.pumpWidget(
        wrapForTest(
          Builder(
            builder: (context) => HafizButton(
              label: 'Open',
              onPressed: () async {
                final result = await showHafizConfirmDialog(
                  context,
                  title: 'Delete?',
                  message: 'This cannot be undone.',
                  confirmLabel: 'Delete',
                  cancelLabel: 'Cancel',
                  destructive: true,
                );
                onResult(result);
              },
            ),
          ),
        ),
      );
    }

    testWidgets('returns true on confirm', (tester) async {
      bool? result;
      await openDialog(tester, (r) => result = r);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete?'), findsOneWidget);
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);
    });

    testWidgets('returns false on cancel', (tester) async {
      bool? result;
      await openDialog(tester, (r) => result = r);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });
  });
}
