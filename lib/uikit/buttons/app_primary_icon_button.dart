import 'package:calc/uikit/buttons/app_base_button.dart';
import 'package:calc/uikit/buttons/app_button_configurations.dart';
import 'package:calc/uikit/buttons/app_button_scheme.dart';
import 'package:flutter/material.dart';

/// {@template app_icon_button}
/// Основная кнопка c иконкой.
/// {@endtemplate}
class AppPrimaryIconButton extends StatelessWidget {
  /// {@macro app_icon_button}
  const AppPrimaryIconButton({
    required this.child,
    this.onPressed,
    this.state = ButtonState.active,
    super.key,
  });

  /// Состояние кнопки.
  final ButtonState state;

  /// Колбек нажатия на кнопку.
  final VoidCallback? onPressed;

  /// Контент кнопки.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final buttonScheme = context.appButtonScheme;
    final buttonStyle = buttonScheme.primaryIcon;

    return AppBaseButton(
      state: state,
      onPressed: onPressed,
      style: buttonStyle,
      child: child,
    );
  }
}
