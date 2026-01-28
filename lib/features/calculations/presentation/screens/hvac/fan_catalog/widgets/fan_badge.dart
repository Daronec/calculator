import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template fan_badge.class}
/// Бейдж статуса вентилятора.
/// 
/// Визуально показывает, подходит ли вентилятор.
/// {@endtemplate}
class FanBadge extends StatelessWidget {
  /// Подходит ли вентилятор
  final bool fits;

  /// {@macro fan_badge.class}
  const FanBadge({
    super.key,
    required this.fits,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    return Chip(
      label: Text(fits ? l10n.suitable : l10n.notSuitable),
      backgroundColor: fits
          ? Colors.green.shade100
          : Colors.red.shade100,
    );
  }
}

