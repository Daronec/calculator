/// Extension for [double] class.
extension DoubleX on double {
  /// Converts [double] to pretty size.
  ///
  /// 12Kb, 1Mb, 30MB.
  String toPrettySize() {
    if (this < 1) {
      return '${toStringAsFixed(3).split('.').lastOrNull?.replaceAll(RegExp('^0+'), '') ?? 1}Kb';
    }

    return '${toStringAsFixed(3).split('.').firstOrNull?.replaceAll(RegExp('^0+'), '') ?? 1}Mb';
  }

  /// Форматирует число, убирая лишние нули после запятой.
  ///
  /// Примеры:
  /// - 0.100000 -> 0.1
  /// - 1.0 -> 1
  /// - 1.234567 -> 1.234567
  String toFormattedString({int maxDecimals = 6}) {
    if (this == toInt().toDouble()) {
      return toInt().toString();
    }
    
    final formatted = toStringAsFixed(maxDecimals);
    // Убираем лишние нули в конце
    return formatted.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
  }
}
