import 'package:calc/l10n/app_localizations.dart';

/// {@template converter_unit.class}
/// Единица измерения для конвертеров.
/// {@endtemplate}
class ConverterUnit {
  /// Уникальный идентификатор единицы
  final String id;

  /// Название единицы
  final String name;

  /// Сокращение единицы
  final String symbol;

  /// Коэффициент для конвертации в базовую единицу
  final double factor;

  /// Смещение для температурных единиц (для °C, °F, K)
  final double offset;

  /// {@macro converter_unit.class}
  const ConverterUnit({
    required this.id,
    required this.name,
    required this.symbol,
    required this.factor,
    this.offset = 0.0,
  });

  /// Конвертирует значение в базовую единицу
  double toBase(double value) {
    return value * factor + offset;
  }

  /// Конвертирует значение из базовой единицы
  double fromBase(double value) {
    return (value - offset) / factor;
  }

  /// Получить локализованное название единицы измерения
  String getLocalizedName(AppLocalizations? l10n) {
    if (l10n == null) return name;
    
    // Используем id для получения локализованного названия
    switch (id) {
      // Длина
      case 'mm':
        return l10n.unitNameMm;
      case 'cm':
        return l10n.unitNameCm;
      case 'm':
        return l10n.unitNameM;
      case 'km':
        return l10n.unitNameKm;
      case 'in':
        return l10n.unitNameIn;
      case 'ft':
        return l10n.unitNameFt;
      case 'yd':
        return l10n.unitNameYd;
      case 'mi':
        return l10n.unitNameMi;
      
      // Площадь
      case 'mm2':
        return l10n.unitNameMm2;
      case 'cm2':
        return l10n.unitNameCm2;
      case 'm2':
        return l10n.unitNameM2;
      case 'km2':
        return l10n.unitNameKm2;
      case 'in2':
        return l10n.unitNameIn2;
      case 'ft2':
        return l10n.unitNameFt2;
      case 'yd2':
        return l10n.unitNameYd2;
      
      // Объем
      case 'mm3':
        return l10n.unitNameMm3;
      case 'cm3':
        return l10n.unitNameCm3;
      case 'm3':
        return l10n.unitNameM3;
      case 'l':
        return l10n.unitNameL;
      case 'in3':
        return l10n.unitNameIn3;
      case 'ft3':
        return l10n.unitNameFt3;
      case 'yd3':
        return l10n.unitNameYd3;
      case 'gal':
      case 'gal_us':
        return l10n.unitNameGalUs;
      case 'gal_uk':
        return l10n.unitNameGalUk;
      case 'cu_ft':
        return l10n.unitNameCuFt;
      case 'pint':
        return l10n.unitNamePint;
      case 'quart':
        return l10n.unitNameQuart;
      
      // Вес
      case 'kg':
        return l10n.unitNameKg;
      case 'g':
        return l10n.unitNameG;
      case 't':
        return l10n.unitNameT;
      case 'lb':
        return l10n.unitNameLb;
      case 'oz':
        return l10n.unitNameOz;
      case 'st':
        return l10n.unitNameSt;
      
      // Температура
      case 'celsius':
        return l10n.unitNameCelsius;
      case 'fahrenheit':
        return l10n.unitNameFahrenheit;
      case 'kelvin':
        return l10n.unitNameKelvin;
      
      // Давление
      case 'pa':
        return l10n.unitNamePa;
      case 'kpa':
        return l10n.unitNameKpa;
      case 'bar':
        return l10n.unitNameBar;
      case 'atm':
        return l10n.unitNameAtm;
      case 'psi':
        return l10n.unitNamePsi;
      case 'mmhg':
        return l10n.unitNameMmhg;
      case 'inhg':
        return l10n.unitNameInhg;
      
      // Крутящий момент и момент
      case 'nm':
        return l10n.unitNameNm;
      case 'kgfm':
        return l10n.unitNameKgfm;
      case 'ftlb':
        return l10n.unitNameFtlb;
      case 'inlb':
        return l10n.unitNameInlb;
      
      // Электрический ток
      case 'a':
        return l10n.unitNameA;
      case 'ma':
        return l10n.unitNameMa;
      case 'ka':
        return l10n.unitNameKa;
      
      // Электрическое напряжение
      case 'v':
        return l10n.unitNameV;
      case 'mv':
        return l10n.unitNameMv;
      case 'kv':
        return l10n.unitNameKv;
      
      // Электрическая и механическая мощность
      case 'w':
        return l10n.unitNameW;
      case 'kw':
        return l10n.unitNameKw;
      case 'mw':
        return l10n.unitNameMw;
      case 'hp':
        return l10n.unitNameHp;
      case 'hp_metric':
        return l10n.unitNameHpMetric;
      case 'btuh':
        return l10n.unitNameBtuh;
      case 'ft_lb_s':
        return l10n.unitNameFtLbS;
      
      // Плотность
      case 'kg_m3':
        return l10n.unitNameKgM3;
      case 'g_cm3':
        return l10n.unitNameGCm3;
      case 'lb_ft3':
        return l10n.unitNameLbFt3;
      case 'g_ml':
        return l10n.unitNameGMl;
      
      // Скорость потока
      case 'lps':
        return l10n.unitNameLps;
      case 'm3h':
        return l10n.unitNameM3h;
      case 'gpm':
        return l10n.unitNameGpm;
      case 'cfm':
        return l10n.unitNameCfm;
      case 'cfs':
        return l10n.unitNameCfs;
      
      // Вес жидкостей
      case 'kg_l':
        return l10n.unitNameKgL;
      case 'lb_gal':
        return l10n.unitNameLbGal;
      case 'oz_gal':
        return l10n.unitNameOzGal;
      
      default:
        return name;
    }
  }
}
