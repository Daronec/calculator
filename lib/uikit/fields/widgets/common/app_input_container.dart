import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:flutter/widgets.dart';

/// App input container.
///
/// Container for containing widgets in input-like wrapper.
class AppInputContainer extends StatelessWidget {
  /// Meeting container constructor.
  const AppInputContainer({required this.child, super.key});

  /// Child widget.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.appColorScheme.gray,
        borderRadius: context.appSizesScheme.borderRadiusGeneral,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: context.appSizesScheme.generalTileHeight,
        ),
        child: child,
      ),
    );
  }
}
