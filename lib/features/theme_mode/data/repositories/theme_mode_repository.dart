import 'package:calc/features/theme_mode/domain/repositories/i_theme_mode_repository.dart';
import 'package:calc/persistence/storage/theme_storage/i_theme_mode_storage.dart';
import 'package:flutter/material.dart';

/// {@template theme_repository.class}
/// Implementation of [IThemeModeRepository].
/// {@endtemplate}
final class ThemeModeRepository implements IThemeModeRepository {
  final IThemeModeStorage _themeModeStorage;

  /// {@macro theme_repository.class}
  const ThemeModeRepository({required IThemeModeStorage themeModeStorage})
    : _themeModeStorage = themeModeStorage;

  @override
  Future<void> setThemeMode(ThemeMode newThemeMode) async {
    await _themeModeStorage.saveThemeMode(mode: newThemeMode);
  }

  @override
  ThemeMode? getThemeMode() {
    return _themeModeStorage.getThemeMode();
  }
}
