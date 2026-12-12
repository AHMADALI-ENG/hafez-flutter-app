# Hafiz - Batch 4: subscriptions

## Apply (PowerShell, from the project folder)

```powershell
cd D:\projects\hafiz\hafiz
Expand-Archive -Path "$HOME\Downloads\hafiz_batch4.zip" -DestinationPath . -Force
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d <device-id>
```
No new packages, no Android changes. Overwrites files from earlier batches that
this batch had to extend: `lib/app/{router,routes,bootstrap}.dart`,
`lib/core/utils/money.dart`, `lib/core/widgets/widgets.dart`,
`lib/l10n/app_en.arb`, and two tests (`app_shell_test`, `first_run_flow_test`,
now fed with in-memory data).

## What is in this batch
- Data: `SubscriptionRepository` (interface + Drift implementation). Every write bumps `updatedAt` and `version`; delete is soft; every read hides deleted rows.
- `RenewalCalculator`: weekly / monthly / quarterly / yearly, always computed from the ORIGINAL start date (Jan 31 -> Feb 28 -> Mar 31, Feb 29 handling). Verified against a brute-force search over thousands of start dates.
- Screens: Subs tab (search + status filters), add (42 ready-made services + custom), form (create/edit), details (pause / resume / cancel / reactivate / delete, each confirmed), Home (monthly total + upcoming renewals).
- Currencies: USD, EUR, GBP, SAR, AED, SYP (new Syrian pound). Manual rates, USD is the pivot. Defaults: SAR 3.75 and AED 3.6725 (official pegs), SYP 135 per USD (given by the project owner, Dec 2026). EUR and GBP have no default: subscriptions in them are listed on Home as "not counted" until a rate exists (rate editor arrives with Budget, batch 6).
- Amount input accepts Arabic-Indic digits and decimal commas. SYP is shown without ".00".
- No card numbers: payment method is free text; "last 4" accepts exactly 4 digits.

## Manual checklist on the phone
1. Subs tab empty state -> Add -> pick Netflix -> enter an amount -> Save. It appears in the list and on Home.
2. Add a custom subscription in SYP (e.g. 25000): the hint says "new Syrian pounds", the list shows `SYP 25,000`, Home converts it with the 135 rate.
3. Add one in EUR: Home says it is not counted.
4. Start date on the 31st, monthly: next renewal clamps to the end of short months.
5. Details: Pause (confirm), Resume, Cancel (confirm), Reactivate, Delete (confirm). Paused/cancelled ones leave the Home total.
6. Search and each filter chip. Edit a subscription and check the values are kept.
7. Close and reopen the app (with PIN): data persists.

## Known limits
- "Expired" exists as a filter but nothing sets it yet (needs end dates / trials).
- Renewal dates of active subscriptions roll forward on app start; payment history ("mark as paid") comes in batch 5.
- Reminders are only stored (lead days); notifications arrive in batch 8.
- The SYP rate moves; check it. A rate editor and a "rate is old" warning come in batch 6.
