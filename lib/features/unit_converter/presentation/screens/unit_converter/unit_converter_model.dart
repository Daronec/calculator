import 'package:calc/core/domain/entities/unit.dart';
import 'package:calc/core/domain/entities/unit_category.dart';
import 'package:calc/features/unit_converter/di/unit_converter_scope.dart';
import 'package:elementary/elementary.dart';

/// {@template unit_converter_model.class}
/// [ElementaryModel] для [UnitConverterScreen].
/// {@endtemplate}
final class UnitConverterModel extends ElementaryModel {
  final IUnitConverterScope _scope;

  /// {@macro unit_converter_model.class}
  UnitConverterModel({
    required IUnitConverterScope scope,
    super.errorHandler,
  }) : _scope = scope;

  /// Получает список категорий единиц
  List<UnitCategory> getCategories() {
    return _scope.unitConverterService.getAllCategories();
  }

  /// Получает список единиц для категории
  List<Unit> getUnitsForCategory(UnitCategory category) {
    return _scope.unitConverterService.getUnitsForCategory(category);
  }

  /// Конвертирует значение между единицами
  double convert({
    required UnitCategory category,
    required String fromUnitId,
    required String toUnitId,
    required double value,
  }) {
    return _scope.unitConverterService.convert(
      category: category,
      fromUnitId: fromUnitId,
      toUnitId: toUnitId,
      value: value,
    );
  }
}
