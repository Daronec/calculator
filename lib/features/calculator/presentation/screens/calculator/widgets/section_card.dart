import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Карточка секции (Context или Derived)
/// 
/// Отображает группу связанных элементов с заголовком.
class SectionCard extends StatelessWidget {
  /// Заголовок секции
  final String title;

  /// Элементы секции
  final List<Widget> children;

  /// Тип секции (для стилизации)
  final SectionType type;

  const SectionCard({
    super.key,
    required this.title,
    required this.children,
    this.type = SectionType.context,
  });

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    final colorScheme = AppColorScheme.of(context);
    final isDerived = type == SectionType.derived;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.double12),
      decoration: BoxDecoration(
        color: isDerived
            ? colorScheme.blueUltraLight
            : colorScheme.grayLight.withOpacity(0.3),
        borderRadius: AppSizes.borderRadius8,
        border: Border.all(
          color: isDerived
              ? colorScheme.blueLight
              : colorScheme.grayLight,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Заголовок
          Text(
            title,
            style: AppTextStyle.t14Medium.value.copyWith(
              color: isDerived
                  ? colorScheme.blue
                  : colorScheme.grayDark,
            ),
          ),
          const SizedBox(height: AppSizes.double8),
          // Элементы
          ...children,
        ],
      ),
    );
  }
}

/// Тип секции для стилизации
enum SectionType {
  /// Контекст (входные данные)
  context,

  /// Производные значения (вычисленные)
  derived,
}

