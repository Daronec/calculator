import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';
import 'package:calc/features/calculator/presentation/widgets/composite_unit_display.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Карточка главного результата
/// 
/// Отображает основной результат расчета крупным шрифтом.
/// Физически отделена от Context и Derived зон.
class MainResultCard extends StatelessWidget {
  /// Текст главного результата
  final String mainText;

  /// Тип результата для определения формата отображения
  final DisplayResultKind? resultKind;

  const MainResultCard({
    super.key,
    required this.mainText,
    this.resultKind,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = AppColorScheme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.double16,
        vertical: AppSizes.double24,
      ),
      decoration: BoxDecoration(
        color: colorScheme.white,
        borderRadius: AppSizes.borderRadius12,
        border: Border.all(
          color: colorScheme.grayLight,
          width: 1,
        ),
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: _buildMainText(context),
      ),
    );
  }

  Widget _buildMainText(BuildContext context) {
    // ❗ НОВАЯ АРХИТЕКТУРА: Используем DisplayResultKind для определения формата
    // НЕ угадываем по строке - это источник багов
    if (resultKind == DisplayResultKind.composite) {
      return CompositeUnitDisplay.fromString(
        mainText,
        fontSize: 48,
      );
    }

    return Text(
      mainText,
      style: AppTextStyle.t40Bold.value.copyWith(
        fontSize: 48,
        color: AppColorScheme.of(context).black,
        fontFeatures: const [
          FontFeature.tabularFigures(),
        ],
      ),
      textAlign: TextAlign.right,
    );
  }
}

