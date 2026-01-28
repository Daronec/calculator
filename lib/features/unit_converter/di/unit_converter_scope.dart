import 'package:calc/common/utils/disposable_object/disposable_object.dart';
import 'package:calc/common/utils/disposable_object/i_disposable_object.dart';
import 'package:calc/core/domain/service/unit_converter_service.dart';

/// {@template unit_converter_scope.class}
/// Интерфейс области видимости конвертера единиц.
/// {@endtemplate}
abstract interface class IUnitConverterScope implements IDisposableObject {
  /// Сервис конвертации единиц
  UnitConverterService get unitConverterService;
}

/// {@template unit_converter_scope.class}
/// Реализация области видимости конвертера единиц.
/// {@endtemplate}
final class UnitConverterScope extends DisposableObject
    implements IUnitConverterScope {
  @override
  late final UnitConverterService unitConverterService;

  /// {@macro unit_converter_scope.class}
  UnitConverterScope() {
    unitConverterService = UnitConverterService();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
