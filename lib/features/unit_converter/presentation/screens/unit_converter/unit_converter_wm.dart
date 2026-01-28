import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/core/domain/entities/unit.dart';
import 'package:calc/core/domain/entities/unit_category.dart';
import 'package:calc/features/unit_converter/di/unit_converter_scope.dart';
import 'package:calc/features/unit_converter/presentation/screens/unit_converter/unit_converter_model.dart';
import 'package:calc/features/unit_converter/presentation/screens/unit_converter/unit_converter_screen.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DI factory for [UnitConverterWM].
UnitConverterWM defaultUnitConverterWMFactory(BuildContext context) {
  final scope = context.read<IUnitConverterScope>();
  final snackController = SnackQueueProvider.of(context);
  return UnitConverterWM(
    UnitConverterModel(scope: scope),
    snackController: snackController,
  );
}

/// Interface for [UnitConverterWM].
abstract interface class IUnitConverterWM implements IBaseWidgetModel {
  /// Выбранная категория единиц
  ValueNotifier<UnitCategory?> get selectedCategory;

  /// Список единиц для выбранной категории
  ValueNotifier<List<Unit>> get availableUnits;

  /// Выбранная исходная единица
  ValueNotifier<Unit?> get fromUnit;

  /// Выбранная целевая единица
  ValueNotifier<Unit?> get toUnit;

  /// Введенное значение
  ValueNotifier<String> get inputValue;

  /// Результат конвертации
  ValueNotifier<String> get resultValue;

  /// Выбрать категорию
  void selectCategory(UnitCategory category);

  /// Выбрать исходную единицу
  void selectFromUnit(Unit unit);

  /// Выбрать целевую единицу
  void selectToUnit(Unit unit);

  /// Обновить введенное значение
  void updateInputValue(String value);

  /// Поменять местами единицы
  void swapUnits();

  /// Выполнить конвертацию
  void convert();

}

/// {@template unit_converter_wm.class}
/// [WidgetModel] для [UnitConverterScreen].
/// {@endtemplate}
final class UnitConverterWM
    extends BaseWidgetModel<UnitConverterScreen, UnitConverterModel>
    implements IUnitConverterWM {

  @override
  late final ValueNotifier<UnitCategory?> selectedCategory = ValueNotifier<UnitCategory?>(null);

  @override
  late final ValueNotifier<List<Unit>> availableUnits = ValueNotifier<List<Unit>>([]);

  @override
  late final ValueNotifier<Unit?> fromUnit = ValueNotifier<Unit?>(null);

  @override
  late final ValueNotifier<Unit?> toUnit = ValueNotifier<Unit?>(null);

  @override
  late final ValueNotifier<String> inputValue = ValueNotifier<String>('');

  @override
  late final ValueNotifier<String> resultValue = ValueNotifier<String>('');

  /// {@macro unit_converter_wm.class}
  UnitConverterWM(super._model, {required super.snackController});

  @override
  void selectCategory(UnitCategory category) {
    selectedCategory.value = category;
    availableUnits.value = model.getUnitsForCategory(category);
    
    // Сбрасываем выбранные единицы
    fromUnit.value = null;
    toUnit.value = null;
    inputValue.value = '';
    resultValue.value = '';
    
    debugPrint('Выбрана категория: ${category.name}');
  }

  @override
  void selectFromUnit(Unit unit) {
    fromUnit.value = unit;
    _performConversion();
    debugPrint('Выбрана исходная единица: ${unit.name}');
  }

  @override
  void selectToUnit(Unit unit) {
    toUnit.value = unit;
    _performConversion();
    debugPrint('Выбрана целевая единица: ${unit.name}');
  }

  @override
  void updateInputValue(String value) {
    inputValue.value = value;
    // Не выполняем конвертацию автоматически
  }

  @override
  void swapUnits() {
    final temp = fromUnit.value;
    fromUnit.value = toUnit.value;
    toUnit.value = temp;
    _performConversion();
    debugPrint('Единицы поменяны местами');
  }

  @override
  void convert() {
    _performConversion();
    debugPrint('Выполнена конвертация');
  }


  /// Выполняет конвертацию
  void _performConversion() {
    if (selectedCategory.value == null || 
        fromUnit.value == null || 
        toUnit.value == null || 
        inputValue.value.isEmpty) {
      resultValue.value = '';
      return;
    }

    try {
      final input = double.parse(inputValue.value);
      final result = model.convert(
        category: selectedCategory.value!,
        fromUnitId: fromUnit.value!.id,
        toUnitId: toUnit.value!.id,
        value: input,
      );

      // Форматируем результат
      if (result == result.toInt().toDouble()) {
        resultValue.value = result.toInt().toString();
      } else {
        resultValue.value = result.toStringAsFixed(6).replaceAll(RegExp(r'\.?0+$'), '');
      }
    } catch (e) {
      resultValue.value = 'Ошибка';
      debugPrint('Ошибка конвертации: $e');
    }
  }

  @override
  void dispose() {
    selectedCategory.dispose();
    availableUnits.dispose();
    fromUnit.dispose();
    toUnit.dispose();
    inputValue.dispose();
    resultValue.dispose();
    super.dispose();
  }
}
