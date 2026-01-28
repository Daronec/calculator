import 'package:calc/core/units/quantity.dart';
import 'package:calc/core/units/unit.dart';

/// {@template converter_config.class}
/// Конфигурация конвертера единиц измерения.
/// 
/// Декларативное описание конвертера:
/// - физическая величина
/// - единицы измерения по умолчанию (от/к)
/// - метаданные для UI
/// {@endtemplate}
class ConverterConfig {
  /// Уникальный идентификатор конвертера
  final String id;

  /// Ключ локализации для названия конвертера
  final String titleKey;

  /// Физическая величина
  final Quantity quantity;

  /// Единица измерения по умолчанию (от)
  final Unit defaultFrom;

  /// Единица измерения по умолчанию (к)
  final Unit defaultTo;

  /// {@macro converter_config.class}
  const ConverterConfig({
    required this.id,
    required this.titleKey,
    required this.quantity,
    required this.defaultFrom,
    required this.defaultTo,
  });
}
