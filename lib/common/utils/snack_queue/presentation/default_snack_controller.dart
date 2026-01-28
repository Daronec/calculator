import 'package:calc/common/utils/snack_queue/presentation/snack_message_type.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_scheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_dialogs/flutter_easy_dialogs.dart';

const _snackId = 'snack';

/// Default controller for displaying messages.
class DefaultSnackController {
  /// Create an instance [DefaultSnackController].
  const DefaultSnackController();

  /// Show the message.
  Future<void> showSnack({
    required SnackMessageType messageType,
    required String message,
    required BuildContext context,
    required EasyDialogDecoration dialogDecoration,
    required EasyDialogAnimationConfiguration animationConfiguration,
    Duration? autoHideDuration,
  }) {
    final isDesktop = context.isDesktop;

    return FlutterEasyDialogs.show(
      EasyDialog.positioned(
        content:
            isDesktop
                ? _DesktopSnack(message: message, messageType: messageType)
                : _MobileSnack(message: message, messageType: messageType),
        id: _snackId,
        animationConfiguration: animationConfiguration,
        decoration: dialogDecoration,
        autoHideDuration: autoHideDuration,
      ).swipe(direction: DismissDirection.up, willDismiss: () => true),
    );
  }

  /// Hide Snack.
  Future<void> hideSnack() {
    return FlutterEasyDialogs.hide(id: _snackId, instantly: true);
  }
}

class _MobileSnack extends StatelessWidget {
  const _MobileSnack({required this.message, required this.messageType});

  final String message;
  final SnackMessageType messageType;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final textScheme = context.appTextScheme;
    final topPadding = MediaQuery.viewPaddingOf(context).top;

    final generalPaddingDimension16 = context.appSizesScheme.paddingGeneral;

    return SizedBox(
      width: double.infinity,
      child: ColoredBox(
        color: switch (messageType) {
          SnackMessageType.error => colorScheme.red,
          SnackMessageType.warning => colorScheme.red,
          SnackMessageType.success => colorScheme.green,
        },
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            generalPaddingDimension16,
            topPadding + context.appSizesScheme.paddingMedium,
            generalPaddingDimension16,
            generalPaddingDimension16,
          ),
          child: Text(
            message,
            style: textScheme.t14.copyWith(
              color: switch (messageType) {
                SnackMessageType.error ||
                SnackMessageType.warning => colorScheme.white,
                SnackMessageType.success => colorScheme.black,
              },
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

class _DesktopSnack extends StatelessWidget {
  const _DesktopSnack({required this.message, required this.messageType});

  final String message;
  final SnackMessageType messageType;

  @override
  Widget build(BuildContext context) {
    final colorScheme = context.appColorScheme;
    final textScheme = context.appTextScheme;
    final topPadding = MediaQuery.viewPaddingOf(context).top;

    return Padding(
      padding: EdgeInsets.only(top: topPadding + 38),
      child: SizedBox(
        width: 375,
        child: ColoredBox(
          color: switch (messageType) {
            SnackMessageType.error => colorScheme.red,
            SnackMessageType.warning => colorScheme.red,
            SnackMessageType.success => colorScheme.gray,
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              vertical: context.appSizesScheme.paddingGeneral,
              horizontal: context.appSizesScheme.paddingStandard,
            ),
            child: Text(
              message,
              style: textScheme.t14.copyWith(
                color: switch (messageType) {
                  SnackMessageType.error ||
                  SnackMessageType.warning => colorScheme.white,
                  SnackMessageType.success => colorScheme.black,
                },
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
