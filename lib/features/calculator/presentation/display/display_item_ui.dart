import 'derived_models.dart';

/// UI-модели для отображения элементов калькулятора
/// 
/// Используются ТОЛЬКО в UI-слое для разделения на зоны:
/// - Main: главный результат
/// - Context: входные данные, выбранные параметры
/// - Derived: вычисленные коэффициенты (Re, f, режим и т.д.)
/// 
/// ❗ ПРАВИЛО: Это UI-only модели, не доменные.
/// Разделение Context/Derived происходит на уровне UI,
/// не влияя на контракты DisplayService.

/// Базовый класс элемента отображения
sealed class DisplayItem {
  /// Метка элемента
  final String label;

  /// Значение элемента
  final String value;

  const DisplayItem({
    required this.label,
    required this.value,
  });
}

/// Элемент контекста (входные данные, выбранные параметры)
/// 
/// Примеры:
/// - "Material: STEEL"
/// - "Size: 2\""
/// - "Length: 10 m"
class ContextItem extends DisplayItem {
  const ContextItem({
    required super.label,
    required super.value,
  });
}

/// Элемент производного значения (вычисленные коэффициенты)
/// 
/// Примеры:
/// - "Re: 145 000"
/// - "Regime: Turbulent"
/// - "f: 0.018"
class DerivedItem extends DisplayItem {
  const DerivedItem({
    required super.label,
    required super.value,
  });
}

/// Утилита для классификации секций на Context/Derived
class DisplaySectionClassifier {
  /// Проверяет, является ли секция Derived (вычисленные значения)
  /// 
  /// Правила классификации:
  /// - Derived: Re, Regime, f, loss, velocity (вычисленные)
  /// - Context: Material, Size, Length, Input (входные данные)
  static bool isDerivedSection(DerivedSection section) {
    final titleLower = section.title.toLowerCase();
    
    // Derived секции (вычисленные значения)
    if (titleLower.contains('hydraulics') ||
        titleLower.contains('flow') ||
        titleLower.contains('loss') ||
        titleLower.contains('reynolds') ||
        titleLower.contains('friction')) {
      return true;
    }
    
    // Проверка по элементам секции
    for (final item in section.items) {
      final labelLower = item.label.toLowerCase();
      if (labelLower.startsWith('re') ||
          labelLower.contains('regime') ||
          labelLower.startsWith('f:') ||
          labelLower.contains('loss') ||
          labelLower.contains('velocity') ||
          labelLower.contains('pressure')) {
        return true;
      }
    }
    
    // Context секции (входные данные)
    return false;
  }

  /// Преобразует DerivedSection в список ContextItem
  static List<ContextItem> toContextItems(DerivedSection section) {
    return section.items
        .map((item) => ContextItem(
              label: item.label,
              value: item.value,
            ))
        .toList();
  }

  /// Преобразует DerivedSection в список DerivedItem
  static List<DerivedItem> toDerivedItems(DerivedSection section) {
    return section.items
        .map((item) => DerivedItem(
              label: item.label,
              value: item.value,
            ))
        .toList();
  }
}

