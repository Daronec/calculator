import 'package:shared_preferences/shared_preferences.dart';

import 'i_onboarding_storage.dart';

/// {@template first_launch_storage}
/// First launch storage.
/// {@endtemplate}
class OnboardingStorage implements IOnboardingStorage {
  final SharedPreferences _sharedPreferences;

  /// {@macro first_launch_storage}
  const OnboardingStorage({required SharedPreferences sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  @override
  Future<void> clearStorage() async {
    await Future.wait(
      _OnboardingStorageKeys.values.map(
        (key) => _sharedPreferences.remove(key.key),
      ),
    );
  }

  @override
  Future<String> getOnboardingVersion() => Future.value(
    _sharedPreferences.getString(
          _OnboardingStorageKeys.onboardingVersion.key,
        ) ??
        '',
  );

  @override
  Future<void> setOnboardingVersion({required String onboardingVersion}) =>
      _sharedPreferences.setString(
        _OnboardingStorageKeys.onboardingVersion.key,
        onboardingVersion,
      );
}

enum _OnboardingStorageKeys {
  /// Is first onboarding launch.
  onboardingVersion('onboarding_version');

  final String key;

  const _OnboardingStorageKeys(this.key);
}
