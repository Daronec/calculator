import 'package:calc/features/calculator/domain/entities/calc_button_kind.dart';
import 'package:calc/core/units/unit.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/conversion_state.dart';

/// {@template conversion_context.class}
/// Контекст для принятия решений о конвертации единиц измерения.
///
/// Это read-only snapshot фактов о текущем состоянии конвертации и нажатой кнопке.
/// {@endtemplate}
class ConversionContext {
  /// Текущее состояние конвертации
  final ConversionState state;

  /// Тип нажатой кнопки
  final CalcButtonKind buttonKind;

  /// Используется ли вторичная функция
  final bool isSecondary;

  /// Основной текст кнопки
  final String mainText;

  /// Вторичный текст кнопки
  final String secondText;

  /// Единица измерения (если кнопка - unit)
  final Unit? unit;

  const ConversionContext({
    required this.state,
    required this.buttonKind,
    required this.isSecondary,
    required this.mainText,
    required this.secondText,
    required this.unit,
  });
}
