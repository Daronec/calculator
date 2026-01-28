import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:calc/features/calculator/presentation/display/display_item_ui.dart';
import 'package:calc/features/calculator/presentation/display/pipe_context_ui.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_display_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_wm.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/widgets/key_value_row.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/widgets/main_result_card.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/widgets/pipe_context_card.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/widgets/section_card.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:calc/util/app_consts.dart';
import 'package:flutter/material.dart';

/// Виджет отображения калькулятора
///
/// Использует CalculatorDisplayController для получения данных,
/// не читает CalculatorState напрямую.
class CalculatorDisplayWidget extends StatelessWidget {
  /// Контроллер отображения
  final CalculatorDisplayController display;

  /// WidgetModel (для совместимости с legacy методами)
  final ICalculatorWM wm;

  /// Индикатор памяти
  final String memoryIndicator;

  /// Режим конвертации
  final bool isConversionMode;

  /// Левая единица измерения
  final String leftUnit;

  /// Правая единица измерения
  final String rightUnit;

  /// Дополнительный отступ
  final double additionalPadding;

  /// Текущая единица измерения (legacy, для совместимости)
  final String currentUnit;

  /// Материал трубы (для Pipe Context)
  ///
  /// null при инициализации, выбирается пользователем явно.
  final String? pipeMaterial;

  /// Номинальный размер трубы в дюймах (для Pipe Context)
  ///
  /// null при инициализации, выбирается пользователем явно.
  /// Используется для отображения Pipe Context Card между Main и Context зонами.
  final double? pipeNominalInch;

  /// Создать виджет отображения калькулятора (v2)
  ///
  /// Использует CalculatorDisplayController для получения данных,
  /// не читает CalculatorState напрямую.
  const CalculatorDisplayWidget({
    super.key,
    required this.display,
    required this.wm,
    required this.memoryIndicator,
    required this.isConversionMode,
    required this.leftUnit,
    required this.rightUnit,
    required this.additionalPadding,
    required this.currentUnit,
    this.pipeMaterial,
    this.pipeNominalInch,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.double8),
      child: ValueListenableBuilder<CalculatorDisplayViewState>(
        valueListenable: display.notifier,
        builder: (context, state, child) {
          // Разделение секций на Context и Derived
          final contextSections = <DerivedSection>[];
          final derivedSections = <DerivedSection>[];

          for (final section in state.derivedSections) {
            if (DisplaySectionClassifier.isDerivedSection(section)) {
              derivedSections.add(section);
            } else {
              contextSections.add(section);
            }
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Индикатор памяти и ошибка
              _buildTopIndicators(context, state),
              // ───────── MAIN ZONE ─────────
              MainResultCard(
                mainText: state.mainText,
                // ✅ Получаем DisplayResultKind из displayService для детерминированного форматирования
                resultKind: display.displayResultKind,
              ),

              // Единицы измерения и режим конвертации
              _buildUnitIndicator(context),

              const SizedBox(height: AppSizes.double12),

              // ───────── PIPE CONTEXT ZONE ─────────
              // Pipe Context отображается только после выбора Material И Size
              if (_isPipeSelected()) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.double8),
                  child: PipeContextCard(context: _buildPipeContext()),
                ),
                const SizedBox(height: AppSizes.double8),
              ],

              // ───────── CONTEXT ZONE ─────────
              // Context Zone скрыта до выбора трубы (Material + Size)
              if (_isPipeSelected() && contextSections.isNotEmpty) ...[
                ...contextSections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.double8),
                    child: SectionCard(
                      title: section.title,
                      type: SectionType.context,
                      children: DisplaySectionClassifier.toContextItems(section)
                          .map(
                            (item) => KeyValueRow(
                              label: item.label,
                              value: item.value,
                              isDerived: false,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.double8),
              ],

              // ───────── DERIVED ZONE ─────────
              if (derivedSections.isNotEmpty) ...[
                ...derivedSections.map(
                  (section) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.double8),
                    child: SectionCard(
                      title: section.title,
                      type: SectionType.derived,
                      children: DisplaySectionClassifier.toDerivedItems(section)
                          .map(
                            (item) => KeyValueRow(
                              label: item.label,
                              value: item.value,
                              isDerived: true,
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  /// Построение индикаторов сверху (память и ошибка)
  Widget _buildTopIndicators(
    BuildContext context,
    CalculatorDisplayViewState state,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.max,
      children: [
        memoryIndicator.isNotEmpty
            ? Text(
                memoryIndicator,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.t16Bold.value.copyWith(
                  color: AppColorScheme.of(context).orange,
                ),
              )
            : const SizedBox(height: AppSizes.double24),
        Expanded(
          child: state.errorText != null
              ? Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    state.errorText!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.t10.value.copyWith(
                      color: AppColorScheme.of(context).red,
                    ),
                  ),
                )
              : const SizedBox(height: AppSizes.double24),
        ),
      ],
    );
  }

  /// Построение индикатора единиц измерения
  Widget _buildUnitIndicator(BuildContext context) {
    final colorScheme = AppColorScheme.of(context);

    return SizedBox(
      height: AppSizes.double16,
      child: Row(
        mainAxisSize: MainAxisSize.max,
        children: [
          if (isConversionMode)
            Text(
              'CONV',
              style: AppTextStyle.t12.value.copyWith(
                color: Colors.orangeAccent,
                fontWeight: FontWeight.bold,
              ),
            ),
          const Spacer(),
          Align(
            alignment: Alignment.centerRight,
            child: currentUnit.isNotEmpty
                ? Text(
                    currentUnit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.t12.value.copyWith(
                      color: colorScheme.gray,
                      fontStyle: FontStyle.italic,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (leftUnit.isNotEmpty)
                        Flexible(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right:
                                  AppConsts.kCalculationMainTextRightPadding +
                                  18,
                            ),
                            child: Text(
                              leftUnit,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.t12.value.copyWith(
                                color: colorScheme.gray,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                      if (rightUnit.isNotEmpty)
                        Flexible(
                          child: Padding(
                            padding: const EdgeInsets.only(
                              right:
                                  AppConsts.kCalculationMainTextRightPadding +
                                  4,
                            ),
                            child: Text(
                              rightUnit,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyle.t12.value.copyWith(
                                color: colorScheme.gray,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  /// Проверка, выбрана ли труба (Material + Size)
  ///
  /// Context Zone отображается только после выбора Material И Size.
  /// Это снижает когнитивную нагрузку и убирает пустые поля.
  ///
  /// ❗ ПРАВИЛО: Труба считается выбранной только если оба значения не null.
  /// Дефолтные значения запрещены (UX Freeze v2).
  bool _isPipeSelected() {
    return pipeMaterial != null &&
        pipeMaterial!.isNotEmpty &&
        pipeNominalInch != null &&
        pipeNominalInch! > 0;
  }

  /// Построение PipeContextUi из данных трубы
  ///
  /// Возвращает пустой контекст, если труба не выбрана.
  PipeContextUi _buildPipeContext() {
    if (!_isPipeSelected()) {
      return PipeContextUi.empty;
    }

    // TODO: Получить OD/ID и Schedule из каталога при необходимости
    // Пока используем только Material и Size
    return PipeContextUi(
      material: pipeMaterial!,
      nominalInch: pipeNominalInch!,
    );
  }
}
