import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hafiz/app/router.dart';
import 'package:hafiz/core/database/tables.dart';
import 'package:hafiz/core/widgets/widgets.dart';

import '../../helpers/data_fakes.dart';
import '../../helpers/pump_routed.dart';

Finder inDialog(String text) =>
    find.descendant(of: find.byType(Dialog), matching: find.text(text));

Finder headerWithTitle(String title) => find.descendant(
      of: find.byType(ScreenHeader),
      matching: find.text(title),
    );

void main() {
  group('Subscriptions tab', () {
    testWidgets('empty state offers to add the first subscription',
        (tester) async {
      await pumpRouted(
        tester,
        overrides: dataOverrides(),
        initialLocation: AppRoutes.subscriptions,
      );
      expect(find.text('No subscriptions yet'), findsOneWidget);
      expect(find.byType(ChoiceChip), findsNothing); // no filters when empty

      await tester.tap(find.widgetWithText(FilledButton, 'Add Subscription'));
      await tester.pumpAndSettle();
      expect(find.text('Custom subscription'), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
    });

    testWidgets('lists subscriptions and filters by status and search',
        (tester) async {
      final repo = FakeSubscriptionRepository([
        makeSubscription(id: 'a', name: 'Netflix', next: '2026-03-05'),
        makeSubscription(id: 'b', name: 'Spotify', next: '2026-03-20'),
        makeSubscription(
          id: 'c',
          name: 'Gym',
          status: SubscriptionStatus.paused,
        ),
      ]);
      await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      expect(find.text('Netflix'), findsOneWidget);
      expect(find.text('Spotify'), findsOneWidget);
      expect(find.text('Gym'), findsOneWidget);
      expect(find.text(r'$15.99'), findsNWidgets(3));

      await tester.tap(find.widgetWithText(ChoiceChip, 'Paused'));
      await tester.pumpAndSettle();
      expect(find.text('Gym'), findsOneWidget);
      expect(find.text('Netflix'), findsNothing);

      await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'spot');
      await tester.pumpAndSettle();
      expect(find.text('Spotify'), findsOneWidget);
      expect(find.text('Netflix'), findsNothing);

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();
      expect(find.text('No results'), findsOneWidget);
    });
  });

  group('Add / edit form', () {
    testWidgets('a template pre-fills the form and saving creates it',
        (tester) async {
      final repo = FakeSubscriptionRepository();
      final router = await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      unawaited(router.push<void>(AppRoutes.addSubscription));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      expect(find.text('New subscription'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Netflix'), findsOneWidget);

      // Fields in order: name, amount, payment method, last 4, notes.
      await tester.enterText(find.byType(TextFormField).at(1), '15,99');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(repo.created, hasLength(1));
      final input = repo.created.single;
      expect(input.serviceName, 'Netflix');
      expect(input.amountMinor, 1599);
      expect(input.currencyCode, 'USD');
      expect(input.billingCycle, BillingCycle.monthly);
      expect(input.categoryId, 'cat_entertainment');
      expect(input.reminderLeadDays, 3); // default lead time
      // Back on the list, which now shows the new subscription.
      expect(find.text('New subscription'), findsNothing);
      expect(find.text('Netflix'), findsOneWidget);
    });

    testWidgets('empty required fields show errors and nothing is saved',
        (tester) async {
      final repo = FakeSubscriptionRepository();
      final router = await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      unawaited(router.push<void>(AppRoutes.subscriptionForm()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('This field is required'), findsNWidgets(2));
      expect(repo.created, isEmpty);
    });

    testWidgets('rejects bad amounts and long card numbers', (tester) async {
      final repo = FakeSubscriptionRepository();
      final router = await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      unawaited(router.push<void>(AppRoutes.subscriptionForm()));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), 'Test');
      await tester.enterText(find.byType(TextFormField).at(1), 'abc');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid amount'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(1), '1.999');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Too many decimal places for this currency'),
        findsOneWidget,
      );

      // The last-4 field only accepts digits and at most four of them.
      await tester.enterText(
        find.byType(TextFormField).at(3),
        '4111 1111 1111 1111',
      );
      await tester.pump();
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byType(TextFormField).at(3),
          matching: find.byType(TextField),
        ),
      );
      expect(field.controller!.text, '4111');
      expect(repo.created, isEmpty);
    });

    testWidgets('Syrian pound shows the new-pound hint', (tester) async {
      final router = await pumpRouted(
        tester,
        overrides: dataOverrides(),
        initialLocation: AppRoutes.subscriptions,
      );
      unawaited(router.push<void>(AppRoutes.subscriptionForm()));
      await tester.pumpAndSettle();

      expect(find.textContaining('new Syrian pounds'), findsNothing);
      await tester.tap(find.text('USD'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('SYP').last);
      await tester.pumpAndSettle();
      expect(find.textContaining('new Syrian pounds'), findsOneWidget);
    });

    testWidgets('editing loads the saved values and updates', (tester) async {
      final repo = FakeSubscriptionRepository([
        makeSubscription(id: 'a', name: 'Netflix', amountMinor: 1599),
      ]);
      final router = await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      unawaited(router.push<void>(AppRoutes.subscriptionForm(editId: 'a')));
      await tester.pumpAndSettle();

      expect(find.text('Edit subscription'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, 'Netflix'), findsOneWidget);
      expect(find.widgetWithText(TextFormField, '15.99'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).at(0), 'Netflix 4K');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.calls, contains('update:a'));
    });

    testWidgets('editing a missing subscription shows a not-found state',
        (tester) async {
      final router = await pumpRouted(
        tester,
        overrides: dataOverrides(),
        initialLocation: AppRoutes.subscriptions,
      );
      unawaited(router.push<void>(AppRoutes.subscriptionForm(editId: 'ghost')));
      await tester.pumpAndSettle();
      expect(find.text('Subscription not found'), findsOneWidget);
    });
  });

  group('Details', () {
    FakeSubscriptionRepository seeded() => FakeSubscriptionRepository([
          makeSubscription(id: 'a', name: 'Netflix'),
        ]);

    testWidgets('pausing needs a confirmation and then updates the screen',
        (tester) async {
      final repo = seeded();
      await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      expect(find.text('Subscription details'), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, 'Pause'));
      await tester.pumpAndSettle();
      expect(find.text('Pause Netflix?'), findsOneWidget);
      expect(repo.calls, isEmpty); // nothing happens before confirming

      await tester.tap(inDialog('Pause'));
      await tester.pumpAndSettle();
      expect(repo.calls, ['pause:a']);
      expect(find.widgetWithText(FilledButton, 'Resume'), findsOneWidget);
    });

    testWidgets('cancelling the dialog changes nothing', (tester) async {
      final repo = seeded();
      await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel subscription'));
      await tester.pumpAndSettle();
      await tester.tap(inDialog('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.calls, isEmpty);
    });

    testWidgets('deleting asks first, removes it and returns to the list',
        (tester) async {
      final repo = seeded();
      await pumpRouted(
        tester,
        overrides: dataOverrides(repository: repo),
        initialLocation: AppRoutes.subscriptions,
      );
      await tester.tap(find.text('Netflix'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Netflix?'), findsOneWidget);

      await tester.tap(inDialog('Delete'));
      await tester.pumpAndSettle();
      expect(repo.calls, ['delete:a']);
      expect(find.text('Subscription details'), findsNothing);
      expect(find.text('No subscriptions yet'), findsOneWidget);
    });
  });

  group('Home', () {
    testWidgets('shows the monthly total and upcoming renewals',
        (tester) async {
      final repo = FakeSubscriptionRepository([
        makeSubscription(id: 'a', name: 'Netflix', amountMinor: 1599),
        makeSubscription(
          id: 'b',
          name: 'Cloud',
          amountMinor: 12000,
          cycle: BillingCycle.yearly,
          next: '2026-06-01',
        ),
      ]);
      await pumpRouted(tester, overrides: dataOverrides(repository: repo));

      expect(find.text('Monthly total'), findsOneWidget);
      expect(find.text(r'$25.99'), findsOneWidget); // 15.99 + 120 / 12
      expect(find.text('2 active subscriptions'), findsOneWidget);
      expect(find.text('Upcoming renewals'), findsOneWidget);
      expect(find.text('Netflix'), findsOneWidget);
    });

    testWidgets('says so when a currency has no exchange rate', (tester) async {
      final repo = FakeSubscriptionRepository([
        makeSubscription(id: 'a', amountMinor: 1000),
        makeSubscription(id: 'b', name: 'EU thing', currency: 'EUR'),
      ]);
      await pumpRouted(tester, overrides: dataOverrides(repository: repo));
      expect(find.text(r'$10.00'), findsWidgets);
      expect(
        find.textContaining('1 subscription is not counted'),
        findsOneWidget,
      );
    });

    testWidgets('no subscriptions: total is zero and adding is offered',
        (tester) async {
      await pumpRouted(tester, overrides: dataOverrides());
      expect(find.text(r'$0.00'), findsOneWidget);
      expect(find.text('No active subscriptions'), findsOneWidget);
      expect(find.text('No subscriptions yet'), findsOneWidget);
      expect(headerWithTitle('Home'), findsOneWidget);
    });
  });
}
