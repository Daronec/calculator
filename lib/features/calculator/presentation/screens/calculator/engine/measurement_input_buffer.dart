import 'package:calc/core/units/unit.dart';
import 'fraction_parser.dart';
import 'fraction_formatter.dart';
import 'feet_inch_formatter.dart';

/// {@template measurement_state.class}
/// Состояние FSM ввода измерения.
///
/// FSM активируется, когда ввод идёт как измерение, а не как часть математического выражения.
/// {@endtemplate}
enum MeasurementState {
  /// Нет ввода измерений
  idle,

  /// Ввод целой части (feet, inches, mm)
  integer,

  /// Десятичное число (2.54)
  decimal,

  /// Ввод числителя дроби (1 в 1/2)
  fractionNum,

  /// Ввод знаменателя дроби (2 в 1/2)
  fractionDen,
}

/// {@template measurement_input_buffer.class}
/// Буфер ввода измерения с FSM.
///
/// Единый буфер для ввода всех типов измерений:
/// - Десятичные числа (2.54)
/// - Строительные дроби (1/2, 3/8, 1/64)
/// - Фут-дюйм (5'-3 1/2")
///
/// ❗ ПРАВИЛО: Пока активен MeasurementInput → цифры НЕ пишутся в expression.
///
/// FSM активируется триггерами:
/// - `/` (дробная черта)
/// - `•` (десятичная точка)
/// - кнопки единиц (`Feet`, `Inch`, `mm`, `m`)
/// - pipe-кнопки (`OFST`, `RUN`, `TRAV`, `GAP`, `TO`)
/// {@endtemplate}
class MeasurementInputBuffer {
  /// Текущее состояние FSM
  MeasurementState state = MeasurementState.idle;

  // Данные ввода (сырые строки для промежуточных состояний)
  /// Целая часть (например, "5")
  String whole = '';

  /// Десятичное число (например, "2.54")
  String decimal = '';

  /// Числитель дроби (например, "1")
  String numerator = '';

  /// Знаменатель дроби (например, "2")
  String denominator = '';

  /// Флаг десятичного режима
  bool isDecimal = false;

  /// Единица измерения (для конвертации)
  Unit? unit;

  /// Разрешение дроби (минимальный знаменатель)
  FractionResolution resolution = FractionResolution.r1_16;

  /// FSM активен (не в idle)
  bool get isActive => state != MeasurementState.idle;

  /// Измерение полностью введено и готово к парсингу
  bool get isComplete {
    switch (state) {
      case MeasurementState.idle:
        return false;
      case MeasurementState.integer:
        return whole.isNotEmpty;
      case MeasurementState.decimal:
        return decimal.isNotEmpty;
      case MeasurementState.fractionNum:
        // Может быть завершено через unit (автозаполнение знаменателя)
        return numerator.isNotEmpty;
      case MeasurementState.fractionDen:
        return numerator.isNotEmpty && denominator.isNotEmpty;
    }
  }

  /// Есть ли хотя бы частичный ввод
  bool get hasInput {
    return whole.isNotEmpty ||
        numerator.isNotEmpty ||
        denominator.isNotEmpty ||
        decimal.isNotEmpty;
  }

  // ===== FSM EVENTS =====

  /// Обработка ввода цифры
  ///
  /// Возвращает true, если цифра была обработана.
  void onDigit(String d) {
    switch (state) {
      case MeasurementState.idle:
        whole = d;
        state = MeasurementState.integer;
        break;

      case MeasurementState.integer:
        whole += d;
        break;

      case MeasurementState.decimal:
        decimal += d;
        break;

      case MeasurementState.fractionNum:
        numerator += d;
        break;

      case MeasurementState.fractionDen:
        denominator += d;
        break;
    }
  }

  /// Обработка символа "/" (дробная черта)
  ///
  /// ❗ ПРАВИЛО: "/" всегда дробь, не деление.
  /// Десятичное и дробное не смешиваются.
  void onSlash() {
    // Десятичное и дроби не смешиваем
    if (state == MeasurementState.decimal) {
      return;
    }

    if (state == MeasurementState.idle) {
      numerator = '0';
      state = MeasurementState.fractionNum;
      return;
    }

    if (state == MeasurementState.integer) {
      numerator = whole;
      whole = '';
      state = MeasurementState.fractionNum;
      return;
    }

    if (state == MeasurementState.fractionNum) {
      state = MeasurementState.fractionDen;
      return;
    }

    // В fractionDen второй "/" игнорируем
  }

  /// Обработка десятичной точки "•"
  ///
  /// ❗ ПРАВИЛО: Десятичные и дроби не смешиваются.
  void onDot() {
    // Десятичные и дроби не смешиваем
    if (state == MeasurementState.fractionNum ||
        state == MeasurementState.fractionDen) {
      return;
    }

    if (state == MeasurementState.idle) {
      decimal = '0.';
      isDecimal = true;
      state = MeasurementState.decimal;
      return;
    }

    if (state == MeasurementState.integer && !isDecimal) {
      decimal = whole + '.';
      whole = '';
      isDecimal = true;
      state = MeasurementState.decimal;
    }

    // В decimal второй "." игнорируем (проверка в onDigit)
  }

  /// Обработка единицы измерения
  ///
  /// ❗ ПРАВИЛО: unit может завершить ввод.
  /// Если знаменатель не введён → автозаполнение по resolution.
  void onUnit(Unit u) {
    unit = u;

    // unit завершает ввод
    // если знаменатель не введён — автозаполнение
    if (state == MeasurementState.fractionNum && denominator.isEmpty) {
      denominator = resolution.denom.toString();
    }

    // Остаёмся в текущем состоянии до finalize()
  }

  // ===== FINALIZE =====

  /// Финализация ввода и парсинг в double
  ///
  /// Возвращает значение в базовых единицах.
  /// После вызова буфер сбрасывается в idle.
  double finalize() {
    double value;

    if (isDecimal) {
      value = double.tryParse(decimal) ?? 0.0;
    } else {
      value = FractionParser.parse(
        whole: whole,
        numerator: numerator,
        denominator: denominator,
        resolution: resolution,
      );
    }

    // Конвертируем в базовую единицу, если unit установлен
    if (unit != null) {
      value = unit!.convertToBase(value);
    }

    reset();
    return value;
  }

  // ===== DISPLAY =====

  /// Форматирование для отображения
  ///
  /// Возвращает строку в формате измерения:
  /// - Фут-дюйм: `5′-3 1/2″`
  /// - Дробь: `1/2`
  /// - Десятичное: `2.54`
  /// - Целое: `5`
  String display() {
    // Промежуточный ввод (без unit) - показываем сырые данные
    if (unit == null) {
      if (isDecimal) {
        return decimal;
      }

      if (state == MeasurementState.fractionDen) {
        if (whole.isNotEmpty) {
          return '$whole $numerator/$denominator';
        }
        return '$numerator/$denominator';
      }

      if (state == MeasurementState.fractionNum) {
        if (whole.isNotEmpty) {
          return '$whole $numerator/';
        }
        return '$numerator/';
      }

      if (state == MeasurementState.integer) {
        return whole;
      }

      if (state == MeasurementState.decimal) {
        return decimal;
      }

      return '0';
    }

    // Если unit установлен, форматируем финальное значение
    final value = _getCurrentValue();
    if (value == null) {
      return '0';
    }

    // Проверяем, является ли unit футами или дюймами
    // Используем id для надежной проверки
    final unitId = unit!.id.toLowerCase();
    final isFeet = unitId == 'ft' || unitId == 'feet';
    final isInch = unitId == 'in' || unitId == 'inch';

    if (isFeet || isInch) {
      // Конвертируем в дюймы для форматирования
      double inches;
      if (isFeet) {
        // Футы → дюймы (1 фут = 12 дюймов)
        inches = value * 12.0;
      } else {
        // Дюймы (значение уже в дюймах)
        inches = value;
      }

      return FeetInchFormatter.format(
        inches,
        resolution: resolution,
        useUnicodeFractions: false, // Как в оригинале Pipe Trades Pro
      );
    }

    // Для метрических и других единиц - обычный формат
    if (isDecimal) {
      return decimal;
    }

    // Для дробей используем FractionFormatter
    return FractionFormatter.format(
      value,
      resolution: resolution,
    );
  }

  /// Получить текущее значение в единицах unit (если установлен)
  ///
  /// Возвращает значение в единицах unit (не в базовых единицах).
  /// Возвращает null, если значение не может быть вычислено.
  double? _getCurrentValue() {
    if (!hasInput) {
      return null;
    }

    double value;

    if (isDecimal) {
      value = double.tryParse(decimal) ?? 0.0;
    } else {
      value = FractionParser.parse(
        whole: whole,
        numerator: numerator,
        denominator: denominator,
        resolution: resolution,
      );
    }

    // Значение уже в единицах unit (пользователь вводил в этих единицах)
    // Не конвертируем в базовую единицу для display()
    return value;
  }

  /// Очистка буфера
  void reset() {
    state = MeasurementState.idle;
    whole = '';
    decimal = '';
    numerator = '';
    denominator = '';
    isDecimal = false;
    unit = null;
  }

  /// Создать копию
  MeasurementInputBuffer copy() {
    final copy = MeasurementInputBuffer();
    copy.state = state;
    copy.whole = whole;
    copy.decimal = decimal;
    copy.numerator = numerator;
    copy.denominator = denominator;
    copy.isDecimal = isDecimal;
    copy.unit = unit;
    copy.resolution = resolution;
    return copy;
  }

  @override
  String toString() {
    return 'MeasurementInputBuffer('
        'state=$state, '
        'whole="$whole", '
        'decimal="$decimal", '
        'numerator="$numerator", '
        'denominator="$denominator", '
        'isDecimal=$isDecimal, '
        'unit=${unit?.symbol}, '
        'hasInput=$hasInput, '
        'isComplete=$isComplete)';
  }
}
