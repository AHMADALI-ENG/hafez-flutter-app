# Hafiz - Batch 2: theme, navigation, components, CI

## Apply (PowerShell, from the project folder)

```powershell
cd D:\projects\hafiz\hafiz
Expand-Archive -Path "$HOME\Downloads\hafiz_batch2.zip" -DestinationPath . -Force
```
This overwrites exactly three files you already have (`lib/main.dart`,
`lib/app/app.dart`, `lib/l10n/app_en.arb`) and adds new ones. It does NOT touch
`pubspec.yaml`, `tables.dart`, `l10n.yaml` or your Android files.

### 1. Edit pubspec.yaml: replace the whole `flutter:` section with
```yaml
flutter:
  uses-material-design: true
  generate: true
  assets:
    - assets/templates/
  fonts:
    - family: RedHatDisplay
      fonts:
        - asset: assets/fonts/RedHatDisplay-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/RedHatDisplay-Bold.ttf
          weight: 700
    - family: InstrumentSans
      fonts:
        - asset: assets/fonts/InstrumentSans-Regular.ttf
          weight: 400
        - asset: assets/fonts/InstrumentSans-Medium.ttf
          weight: 500
        - asset: assets/fonts/InstrumentSans-SemiBold.ttf
          weight: 600
    - family: SourceCodePro
      fonts:
        - asset: assets/fonts/SourceCodePro-Regular.ttf
          weight: 400
        - asset: assets/fonts/SourceCodePro-Medium.ttf
          weight: 500
```
(No new packages are needed in this batch.)

### 2. Ignore local-only files
```powershell
Add-Content .gitignore "`ncoverage/`nsqlite3.dll"
```

### 3. Generate, check, run
```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d <your-device-id>
```

### 4. Commit
```powershell
git add .
git commit -m "Batch 2: theme, navigation, components, CI"
```

## What is in this batch
- `core/theme`: Emerald Ledger colors (light + dark), type scale, spacing/radii/motion tokens, `ThemeData`.
- `core/widgets`: HafizButton, HafizCard, HafizTextField (sensitive mode), StatusChip, EmptyState / Loading / Error views, confirm dialog, ScreenHeader.
- `app`: go_router with five tabs (Home, Subs, Calendar, Budget, Reports) that keep their own state; placeholder screens.
- `core/settings`: settings repository and persisted theme mode (read before first frame).
- Fonts bundled as static instances (SIL OFL licenses in `assets/fonts`). No runtime downloads.
- Tests: contrast (WCAG AA) for every color pair, widget tests, navigation tests, in-memory database tests.
- CI: GitHub Actions (analyze + tests) and Dependabot.

## Decisions to review
- Dark-mode success / warning / accent colors are derived by us (the design doc defines them for light only). They pass the same contrast gate.
- Theme default is light (as seeded). A theme switch UI comes with the Settings screen.
- The app stays English-only for now; every user-facing string already goes through ARB.

## Known limits
- Not compiled by the author (no Flutter SDK in the authoring environment): the first `flutter analyze` / `flutter test` on your machine is the real check. Send any output that is not clean.
- Database tests need a native SQLite library. On Windows without `sqlite3.dll` they are skipped (with a reason). CI runs them. To run locally, put `sqlite3.dll` (x64, from sqlite.org) in the project root; it is git-ignored.
- `sqlcipher_flutter_libs` is deprecated upstream; the migration to `sqlite3` 3.x is scheduled for the hardening batch.
