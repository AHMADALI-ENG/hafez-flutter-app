import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/settings/settings_repository.dart';

/// Whether the first-run flow (onboarding, welcome, optional PIN) is finished.
/// The initial value is read before the first frame (see bootstrap).
class OnboardingController extends Notifier<bool> {
  OnboardingController([this._initial = false]);

  final bool _initial;

  @override
  bool build() => _initial;

  Future<void> complete() async {
    state = true;
    await ref
        .read(settingsRepositoryProvider)
        .set(SettingKeys.onboardingDone, 'true');
  }
}

final onboardingDoneProvider =
    NotifierProvider<OnboardingController, bool>(OnboardingController.new);
