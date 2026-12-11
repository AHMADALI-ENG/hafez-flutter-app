# Hafiz - Batch 3: first-run flow, app lock, recovery

## Apply (PowerShell, from the project folder)

```powershell
cd D:\projects\hafiz\hafiz
Expand-Archive -Path "$HOME\Downloads\hafiz_batch3.zip" -DestinationPath . -Force
flutter pub add crypto
```

Overwrites (all ours, unchanged by you): `lib/main.dart`, `lib/app/app.dart`,
`lib/app/bootstrap.dart`, `lib/app/router.dart`, `lib/app/placeholder_screen.dart`,
`lib/core/security/db_key_manager.dart`, `lib/l10n/app_en.arb`,
`android/.../MainActivity.kt`, `android/.../res/values*/styles.xml`.

### Patch AndroidManifest.xml (biometric permission + no cloud backup)

```powershell
$m = "android\app\src\main\AndroidManifest.xml"
$t = Get-Content $m -Raw
if ($t -notmatch 'USE_BIOMETRIC') {
  $t = $t -replace '(<manifest[^>]*>)', "`$1`n    <uses-permission android:name=`"android.permission.USE_BIOMETRIC`"/>"
}
if ($t -notmatch 'allowBackup') {
  $t = $t -replace '<application', '<application android:allowBackup="false"'
}
[System.IO.File]::WriteAllText((Resolve-Path $m), $t)
Select-String -Path $m -Pattern "USE_BIOMETRIC|allowBackup"
```
Both lines must be printed. Safe to run twice.

### Generate, check, run
```powershell
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d <device-id>
```
A full rebuild is needed (MainActivity and themes changed): the first run is slow.

## Manual checklist on the phone (10 minutes)
1. Fresh start (uninstall the app first): Splash -> Get Started -> 3 onboarding pages -> Welcome.
2. "Continue as Guest" -> "Set up PIN": weak PIN (111111) is refused; mismatch restarts; matching PIN works; biometric offer appears if a fingerprint/face is enrolled.
3. Home -> Security: toggles, Change PIN, auto-lock buttons.
4. Lock: set auto-lock "Now", press Home, reopen: lock screen shows, biometric prompt opens, PIN works.
5. Enter 5 wrong PINs: a 0:30 countdown blocks the keypad. Force-close and reopen: the lockout persists.
6. Turn app lock off (needs the PIN).
7. Forgot PIN: dialog warns that data is erased; confirming restarts the app as a fresh install.
8. Release build only: `flutter run --release` then check that screenshots and the recent-apps card are blank (FLAG_SECURE).

## Security design (and its honest limits)
- PIN: 6 digits, PBKDF2-HMAC-SHA256, 100,000 iterations, 16-byte random salt, computed in a background isolate, constant-time compare. Stored in Android Keystore-backed secure storage, never in the database.
- Brute force: 5 free tries, then 30s, 1m, 2m ... capped at 30 min. The attempt is counted BEFORE it is checked, so killing the app cannot buy free guesses.
- Limit 1: a 6-digit PIN has only 1,000,000 combinations. If an attacker could copy the secure-storage hash off a rooted device, they could crack it offline. The PIN is therefore an app-level gate, not the encryption key. The database key is separate and Keystore-protected.
- Limit 2: lockout timing uses the device clock. Moving the clock forward shortens a lockout. Mitigated only partially (backwards jumps lock the app).
- Biometrics are a convenience on top of the PIN, never a replacement; the prompt never falls back to the phone's own PIN.
- A new database key is created ONLY when no database file exists. If a database exists but its key is missing, the app shows the recovery screen instead of silently creating a new key (which would destroy the data).
- "Forgot PIN" has no recovery path yet (no account/backup). It erases local data after an explicit warning. Backup/restore comes in batch 9, accounts in the backend stage.

## Decisions to review
- Home shows a temporary "Security" button; it moves into Settings in batch 9.
- Sign in / Create account are deliberately disabled previews (no fake login).
- Onboarding illustrations contain sample (non-localized) text, hidden from screen readers.
- `app_lock_enabled` in the settings table is unused: the PIN's existence is the single source of truth.
- Biometrics use `local_auth` 2.x; its 3.x API differs and will be migrated in the hardening batch.
