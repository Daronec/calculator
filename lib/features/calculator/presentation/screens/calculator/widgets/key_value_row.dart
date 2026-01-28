import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Строка "ключ-значение" для отображения элементов секции
/// 
/// Используется в Context и Derived зонах.
class KeyValueRow extends StatelessWidget {
  /// Метка (ключ)
  final String label;

  /// Значение
  final String value;

  /// Тип элемента (для стилизации)
  final bool isDerived;

  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.isDerived = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = AppColorScheme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.double4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Метка
          Flexible(
            child: Text(
              label,
              style: AppTextStyle.t12.value.copyWith(
                color: isDerived
                    ? colorScheme.grayDark
                    : colorScheme.gray,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.double8),
          // Значение
          Flexible(
            child: Text(
              value,
              style: AppTextStyle.t12Medium.value.copyWith(
                color: isDerived
                    ? colorScheme.blue
                    : colorScheme.black,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

