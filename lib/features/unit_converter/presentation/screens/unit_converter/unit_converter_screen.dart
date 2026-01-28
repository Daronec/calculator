import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/core/domain/entities/unit.dart';
import 'package:calc/core/domain/entities/unit_category.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:calc/uikit/layout_helpers/width.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'unit_converter_wm.dart';

/// {@template unit_converter_screen.class}
/// UnitConverterScreen - экран конвертера единиц измерения.
/// {@endtemplate}
@RoutePage()
class UnitConverterScreen extends BaseWidget<IUnitConverterWM> {
  /// {@macro unit_converter_screen.class}
  UnitConverterScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultUnitConverterWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(IUnitConverterWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(IUnitConverterWM wm) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context);
              return Text(
                l10n?.unitConverterTitle ?? 'Конвертер единиц',
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
              );
            },
          ),
          backgroundColor: Colors.deepPurple[800],
          elevation: 0,
          automaticallyImplyLeading: false,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: ListView(
            children: [
              // Выбор категории
              _buildCategorySelector(wm),
              const Height(20),

              // Конвертер
              Expanded(
                child: ValueListenableBuilder<UnitCategory?>(
                  valueListenable: wm.selectedCategory,
                  builder: (context, category, child) {
                    if (category == null) {
                      final l10n = AppLocalizations.of(context);
                      return Center(
                        child: Text(
                          l10n?.selectUnitCategory ?? 'Выберите категорию единиц измерения',
                          style: const TextStyle(fontSize: 18, color: Colors.grey),
                        ),
                      );
                    }

                    return _buildConverter(wm);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Строит селектор категорий
  Widget _buildCategorySelector(IUnitConverterWM wm) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Builder(
          builder: (context) {
            final l10n = AppLocalizations.of(context);
            return Text(
              l10n?.categoryLabel ?? 'Категория:',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            );
          },
        ),
        const Height(8),
        ValueListenableBuilder<UnitCategory?>(
          valueListenable: wm.selectedCategory,
          builder: (context, selectedCategory, child) {
            return DropdownButtonFormField<UnitCategory>(
              value: selectedCategory,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                filled: true,
                fillColor: Colors.white,
              ),
              hint: Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return Text(l10n?.selectCategory ?? 'Выберите категорию');
                },
              ),
              items: UnitCategory.values.map((category) {
                return DropdownMenuItem<UnitCategory>(
                  value: category,
                  child: Text('${category.emoji} ${category.name}'),
                );
              }).toList(),
              onChanged: (category) {
                if (category != null) {
                  wm.selectCategory(category);
                }
              },
            );
          },
        ),
      ],
    );
  }

  /// Строит конвертер
  Widget _buildConverter(IUnitConverterWM wm) {
    return Column(
      children: [
        // Поле ввода
        _buildInputField(wm),
        const Height(20),

        // Выбор единиц
        _buildUnitSelectors(wm),
        const Height(20),

        // Кнопка конвертации
        _buildConvertButton(wm),
        const Height(20),

        // Результат
        _buildResultField(wm),
      ],
    );
  }

  /// Строит поле ввода
  Widget _buildInputField(IUnitConverterWM wm) {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return TextField(
          onChanged: wm.updateInputValue,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: l10n?.enterValue ?? 'Введите значение',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            filled: true,
            fillColor: Colors.white,
          ),
        );
      },
    );
  }

  /// Строит селекторы единиц
  Widget _buildUnitSelectors(IUnitConverterWM wm) {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        return Column(
          children: [
            // Исходная единица
            _buildUnitSelector(wm, l10n?.fromLabel ?? 'Из', wm.fromUnit, wm.selectFromUnit),
            const Height(16),
            // Целевая единица
            _buildUnitSelector(wm, l10n?.toLabel ?? 'В', wm.toUnit, wm.selectToUnit),
          ],
        );
      },
    );
  }

  /// Строит селектор единицы
  Widget _buildUnitSelector(
    IUnitConverterWM wm,
    String label,
    ValueNotifier<Unit?> selectedUnit,
    Function(Unit) onUnitSelected,
  ) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const Width(8),
        Expanded(
          child: ValueListenableBuilder<List<Unit>>(
            valueListenable: wm.availableUnits,
            builder: (context, units, child) {
              return ValueListenableBuilder<Unit?>(
                valueListenable: selectedUnit,
                builder: (context, selected, child) {
                  return DropdownButtonFormField<Unit>(
                    value: selected,
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    hint: Builder(
                      builder: (context) {
                        final l10n = AppLocalizations.of(context);
                        return Text(l10n?.selectUnit ?? 'Выберите единицу');
                      },
                    ),
                    items: units.map((unit) {
                      return DropdownMenuItem<Unit>(
                        value: unit,
                        child: Text('${unit.symbol} - ${unit.name}'),
                      );
                    }).toList(),
                    onChanged: (unit) {
                      if (unit != null) {
                        onUnitSelected(unit);
                      }
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  /// Строит кнопку конвертации
  Widget _buildConvertButton(IUnitConverterWM wm) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: wm.convert,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.deepPurple[800],
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 2,
        ),
        child: const Text(
          'Convert',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// Строит поле результата
  Widget _buildResultField(IUnitConverterWM wm) {
    return ValueListenableBuilder<String>(
      valueListenable: wm.resultValue,
      builder: (context, result, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return Text(
                    l10n?.result ?? 'Результат:',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  );
                },
              ),
              const Height(8),
              Builder(
                builder: (context) {
                  final l10n = AppLocalizations.of(context);
                  return Text(
                    result.isEmpty ? (l10n?.enterValueAndSelectUnits ?? 'Введите значение и выберите единицы') : result,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: result.isEmpty ? Colors.grey : Colors.deepPurple[800],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
