import 'package:calc/uikit/buttons/app_base_button.dart';
import 'package:calc/uikit/buttons/app_button_configurations.dart';
import 'package:calc/uikit/buttons/app_button_scheme.dart';
import 'package:flutter/material.dart';

/// {@template app_icon_button}
/// Основная кнопка c иконкой.
/// {@endtemplate}
class AppIconButton extends StatelessWidget {
  /// {@macro app_icon_button}
  const AppIconButton({
    required this.child,
    this.onPressed,
    this.state = ButtonState.active,
    this.size = AppButtonSize.small,
    super.key,
  }) : _highlighted = false;

  /// {@macro app_icon_button}
  const AppIconButton.highlighted({
    required this.child,
    this.onPressed,
    this.state = ButtonState.active,
    this.size = AppButtonSize.small,
    super.key,
  }) : _highlighted = true;

  final bool _highlighted;

  /// Состояние кнопки.
  final ButtonState state;

  /// Колбек нажатия на кнопку.
  final VoidCallback? onPressed;

  /// Контент кнопки.
  final Widget child;

  /// Размер кнопки.
  final AppButtonSize size;

  @override
  Widget build(BuildContext context) {
    final buttonScheme = context.appButtonScheme;
    final buttonStyle = switch (size) {
      AppButtonSize.small =>
        _highlighted
            ? buttonScheme.highlightedIconSmall
            : buttonScheme.iconSmall,
      AppButtonSize.medium =>
        _highlighted
            ? buttonScheme.highlightedIconMedium
            : buttonScheme.iconMedium,
      AppButtonSize.large =>
        _highlighted
            ? buttonScheme.highlightedIconLarge
            : buttonScheme.iconLarge,
    };

    return AppBaseButton(
      state: state,
      onPressed: onPressed,
      style: buttonStyle,
      child: child,
    );
  }
}
