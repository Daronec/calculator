/// Persistent storage for application information.
abstract interface class IOnboardingStorage {
  /// Returns onboarding version.
  Future<String> getOnboardingVersion();

  /// Updated local onboarding version.
  Future<void> setOnboardingVersion({required String onboardingVersion});

  /// Clears the storage.
  Future<void> clearStorage();
}
