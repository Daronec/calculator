import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:flutter/material.dart';

/// {@template app_switch.dart}
/// App Switch.
/// {@endtemplate}
class AppSwitch extends StatelessWidget {
  /// {@macro app_switch.dart}
  const AppSwitch({required this.value, this.onSwitch, super.key});

  /// Switch state.
  final bool value;

  /// [ValueChanged] for switch.
  final ValueChanged<bool>? onSwitch;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;

    final activeTrackColor = colorScheme.red;
    final inactiveTrackColor = colorScheme.gray;

    return SizedBox(
      height: context.appSizesScheme.iconSizeMassive,
      child: FittedBox(
        fit: BoxFit.fitHeight,
        child: Switch(
          value: value,
          onChanged: onSwitch,
          activeTrackColor: activeTrackColor,
          inactiveTrackColor: inactiveTrackColor,
          thumbColor: WidgetStatePropertyAll(colorScheme.white),
          trackOutlineColor: WidgetStatePropertyAll(
            colorScheme.black.withValues(alpha: 0.08),
          ),
          trackOutlineWidth: WidgetStatePropertyAll(
            context.appSizesScheme.strokeGeneral,
          ),
          thumbIcon: WidgetStateProperty.resolveWith<Icon>(
            (_) => Icon(
              Icons.circle,
              size: context.appSizesScheme.iconSizeMassive,
              color: Colors.white,
            ),
          ),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ),
    );
  }
}
