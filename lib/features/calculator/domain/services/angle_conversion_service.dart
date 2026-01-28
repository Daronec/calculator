/// {@template angle_conversion_service.class}
/// Сервис для конвертации углов между форматами DMS (Degrees, Minutes, Seconds) и DEG (Decimal Degrees).
/// {@endtemplate}
abstract interface class IAngleConversionService {
  /// Конвертировать десятичные градусы в формат DMS (градусы, минуты, секунды).
  /// 
  /// Возвращает Map с ключами: 'degrees', 'minutes', 'seconds'.
  Map<String, int> convertDegToDms(double decimalDegrees);

  /// Конвертировать DMS (градусы, минуты, секунды) в десятичные градусы.
  /// 
  /// [degrees] - градусы (целое число)
  /// [minutes] - минуты (целое число, 0-59)
  /// [seconds] - секунды (дробное число, 0-59.999...)
  double convertDmsToDeg({
    required int degrees,
    required int minutes,
    required double seconds,
  });

  /// Определить формат угла (DMS или DEG) по строке.
  /// 
  /// Возвращает 'dms' если строка содержит формат DMS (например, "45°30'15""),
  /// 'deg' если это десятичные градусы (например, "45.5042°"),
  /// или null если формат не распознан.
  String? detectAngleFormat(String angleString);

  /// Парсить строку в формате DMS и конвертировать в десятичные градусы.
  /// 
  /// Поддерживает форматы:
  /// - "45°30'15"" (с символами градусов, минут, секунд)
  /// - "45 30 15" (разделенные пробелами)
  /// - "45.30.15" (разделенные точками)
  double parseDmsString(String dmsString);

  /// Форматировать десятичные градусы в строку DMS.
  /// 
  /// Формат: "45°30'15.5""
  String formatDms({
    required int degrees,
    required int minutes,
    required double seconds,
  });
}

/// {@macro angle_conversion_service.class}
final class AngleConversionService implements IAngleConversionService {
  /// {@macro angle_conversion_service.class}
  AngleConversionService();

  @override
  Map<String, int> convertDegToDms(double decimalDegrees) {
    // Извлекаем знак
    final isNegative = decimalDegrees < 0;
    decimalDegrees = decimalDegrees.abs();

    // Градусы - целая часть
    final degrees = decimalDegrees.toInt();

    // Минуты - целая часть от (десятичная часть * 60)
    final minutesDecimal = (decimalDegrees - degrees) * 60;
    final minutes = minutesDecimal.toInt();

    // Секунды - остаток от минут * 60
    final secondsDecimal = (minutesDecimal - minutes) * 60;
    final seconds = secondsDecimal.round(); // Округляем до целого

    return {
      'degrees': isNegative ? -degrees : degrees,
      'minutes': minutes,
      'seconds': seconds,
    };
  }

  @override
  double convertDmsToDeg({
    required int degrees,
    required int minutes,
    required double seconds,
  }) {
    // Проверяем диапазоны
    if (minutes < 0 || minutes >= 60) {
      throw Exception('Минуты должны быть в диапазоне [0, 60)');
    }
    if (seconds < 0 || seconds >= 60) {
      throw Exception('Секунды должны быть в диапазоне [0, 60)');
    }

    // Определяем знак по градусам
    final isNegative = degrees < 0;
    final absDegrees = degrees.abs();

    // Конвертируем: градусы + минуты/60 + секунды/3600
    final decimalDegrees = absDegrees + (minutes / 60.0) + (seconds / 3600.0);

    return isNegative ? -decimalDegrees : decimalDegrees;
  }

  @override
  String? detectAngleFormat(String angleString) {
    // Убираем пробелы для проверки
    final trimmed = angleString.trim();

    // Проверяем формат DMS (содержит символы градусов, минут, секунд)
    if (trimmed.contains('°') || trimmed.contains("'") || trimmed.contains('"')) {
      return 'dms';
    }

    // Проверяем формат DEG (десятичные градусы с символом градуса)
    if (trimmed.contains('°') && trimmed.contains('.') && !trimmed.contains("'")) {
      return 'deg';
    }

    // Если содержит точку и не содержит символов градусов/минут/секунд - это DEG
    if (trimmed.contains('.') && !trimmed.contains("'") && !trimmed.contains('"')) {
      return 'deg';
    }

    // Если содержит символы градусов/минут/секунд - это DMS
    if (trimmed.contains("'") || trimmed.contains('"')) {
      return 'dms';
    }

    return null;
  }

  @override
  double parseDmsString(String dmsString) {
    // Убираем пробелы
    final trimmed = dmsString.trim();

    // Определяем знак
    final isNegative = trimmed.startsWith('-');
    final workingString = isNegative ? trimmed.substring(1) : trimmed;

    int degrees = 0;
    int minutes = 0;
    double seconds = 0.0;

    // Формат 1: "45°30'15"" (с символами градусов, минут, секунд)
    final dmsPattern1 = RegExp(r"(-?\d+)[°\s]+(\d+)[\s']+(\d+(?:\.\d+)?)[\s""]*");
    final match1 = dmsPattern1.firstMatch(workingString);
    if (match1 != null) {
      degrees = int.parse(match1.group(1)!);
      minutes = int.parse(match1.group(2)!);
      seconds = double.parse(match1.group(3)!);
      return convertDmsToDeg(
        degrees: isNegative ? -degrees : degrees,
        minutes: minutes,
        seconds: seconds,
      );
    }

    // Формат 2: "45 30 15" (разделенные пробелами)
    final parts = workingString.split(RegExp(r'\s+'));
    if (parts.length >= 3) {
      try {
        degrees = int.parse(parts[0]);
        minutes = int.parse(parts[1]);
        seconds = double.parse(parts[2]);
        return convertDmsToDeg(
          degrees: isNegative ? -degrees : degrees,
          minutes: minutes,
          seconds: seconds,
        );
      } catch (e) {
        // Продолжаем попытки парсинга
      }
    }

    // Формат 3: "45.30.15" (разделенные точками)
    final dotParts = workingString.split('.');
    if (dotParts.length >= 3) {
      try {
        degrees = int.parse(dotParts[0]);
        minutes = int.parse(dotParts[1]);
        seconds = double.parse(dotParts[2]);
        return convertDmsToDeg(
          degrees: isNegative ? -degrees : degrees,
          minutes: minutes,
          seconds: seconds,
        );
      } catch (e) {
        // Продолжаем попытки парсинга
      }
    }

    // Если не удалось распарсить, пробуем как десятичные градусы
    try {
      final degValue = double.parse(trimmed.replaceAll('°', ''));
      return isNegative ? -degValue : degValue;
    } catch (e) {
      throw Exception('Не удалось распарсить строку угла: $dmsString');
    }
  }

  @override
  String formatDms({
    required int degrees,
    required int minutes,
    required double seconds,
  }) {
    // Округляем секунды до 1 знака после запятой
    final roundedSeconds = (seconds * 10).round() / 10;

    return "${degrees.abs()}°${minutes}'${roundedSeconds.toStringAsFixed(roundedSeconds == roundedSeconds.toInt() ? 0 : 1)}\"";
  }
}

