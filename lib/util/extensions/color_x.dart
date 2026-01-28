// ignore_for_file: avoid-duplicate-collection-elements, prefer-match-file-name

import 'dart:ui';

/// Extension on color filter.
extension ColorFilterX on ColorFilter {
  /// Matrix for opacity.
  ///
  /// Multiplies every individual pixel on screen by alpha channel on 0.5.
  static ColorFilter opacity(double opacity) => ColorFilter.matrix([
    1, 0, 0, 0, 0, // Red channel remains unchanged
    0, 1, 0, 0, 0, // Green channel remains unchanged
    0, 0, 1, 0, 0, // Blue channel remains unchanged
    0, 0, 0, opacity, 0, // Multiply the alpha channel by 0.5
  ]);
}
