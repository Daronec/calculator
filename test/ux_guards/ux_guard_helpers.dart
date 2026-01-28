import 'package:calc/features/calculator/presentation/display/derived_models.dart' as models;
import 'package:calc/features/calculator/presentation/display/display_item_ui.dart' as ui;
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_display_controller.dart';

/// Хелперы для UX-Guard тестов
/// 
/// Используются для извлечения семантических данных из DisplayState
/// без привязки к конкретной реализации UI.

/// Извлечь главный результат из состояния
class MainDisplayExtractor {
  final CalculatorDisplayViewState state;

  const MainDisplayExtractor(this.state);

  /// Главный текст результата
  String get mainText => state.mainText;

  /// Проверка, что main содержит только числовое значение
  /// 
  /// Возвращает true, если mainText содержит только число (и единицы измерения),
  /// без контекста (Material, Size) и без derived (Re, f, Regime).
  bool get isNumericOnly {
    final text = mainText.toLowerCase();
    
    // Запрещённые слова (контекст)
    final contextKeywords = [
      'steel', 'pvc', 'copper', // материалы
      'material', 'size', 'schedule', // метаданные
      'pipe', 'inch', '"', // единицы контекста
    ];
    
    // Запрещённые слова (derived)
    final derivedKeywords = [
      're:', 'reynolds',
      'regime', 'turbulent', 'laminar',
      'f:', 'friction',
      'loss', 'pressure',
    ];
    
    // Проверяем, что нет контекста
    for (final keyword in contextKeywords) {
      if (text.contains(keyword)) {
        return false;
      }
    }
    
    // Проверяем, что нет derived
    for (final keyword in derivedKeywords) {
      if (text.contains(keyword)) {
        return false;
      }
    }
    
    return true;
  }

  /// Проверка, что main содержит указанный текст (для негативных тестов)
  bool containsText(String text) {
    return mainText.toLowerCase().contains(text.toLowerCase());
  }

  /// Проверка, что main содержит контекст (материал, размер)
  bool containsContext() {
    final text = mainText.toLowerCase();
    return text.contains('steel') ||
        text.contains('pvc') ||
        text.contains('copper') ||
        text.contains('material') ||
        text.contains('size') ||
        text.contains('"');
  }

  /// Проверка, что main содержит derived значения
  bool containsDerived() {
    final text = mainText.toLowerCase();
    return text.contains('re:') ||
        text.contains('reynolds') ||
        text.contains('regime') ||
        text.contains('f:') ||
        text.contains('friction');
  }
}

/// Извлечь контекст из состояния
class ContextExtractor {
  final CalculatorDisplayViewState state;

  const ContextExtractor(this.state);

  /// Получить все контекстные секции
  List<models.DerivedSection> get contextSections {
    return state.derivedSections
        .where((section) => !ui.DisplaySectionClassifier.isDerivedSection(section))
        .toList();
  }

  /// Получить все контекстные элементы
  List<ui.ContextItem> get contextItems {
    final items = <ui.ContextItem>[];
    for (final section in contextSections) {
      items.addAll(ui.DisplaySectionClassifier.toContextItems(section));
    }
    return items;
  }

  /// Проверка, содержит ли контекст указанный материал
  bool containsMaterial(String material) {
    for (final item in contextItems) {
      if (item.label.toLowerCase().contains('material') &&
          item.value.toLowerCase().contains(material.toLowerCase())) {
        return true;
      }
    }
    return false;
  }

  /// Проверка, содержит ли контекст указанный размер
  bool containsSize(String size) {
    for (final item in contextItems) {
      if (item.label.toLowerCase().contains('size') &&
          item.value.contains(size)) {
        return true;
      }
    }
    return false;
  }
}

/// Извлечь derived значения из состояния
class DerivedExtractor {
  final CalculatorDisplayViewState state;

  const DerivedExtractor(this.state);

  /// Получить все derived секции
  List<models.DerivedSection> get derivedSections {
    return state.derivedSections
        .where((section) => ui.DisplaySectionClassifier.isDerivedSection(section))
        .toList();
  }

  /// Получить все derived элементы
  List<ui.DerivedItem> get derivedItems {
    final items = <ui.DerivedItem>[];
    for (final section in derivedSections) {
      items.addAll(ui.DisplaySectionClassifier.toDerivedItems(section));
    }
    return items;
  }

  /// Проверка, содержит ли derived указанное значение
  bool contains(String label) {
    for (final item in derivedItems) {
      if (item.label.toLowerCase().contains(label.toLowerCase())) {
        return true;
      }
    }
    return false;
  }

  /// Проверка, что derived изолированы (read-only, не в main)
  /// 
  /// Возвращает true, если derived значения не попадают в main.
  bool isIsolatedFromMain(String mainText) {
    final mainLower = mainText.toLowerCase();
    for (final item in derivedItems) {
      if (mainLower.contains(item.label.toLowerCase()) ||
          mainLower.contains(item.value.toLowerCase())) {
        return false;
      }
    }
    return true;
  }
}

/// Фейковое состояние для тестирования
class FakeDisplayState {
  final String mainValue;
  final List<String> context;
  final List<String> derived;
  final String? pipeMaterial;
  final double? pipeNominalInch;

  const FakeDisplayState({
    required this.mainValue,
    this.context = const [],
    this.derived = const [],
    this.pipeMaterial,
    this.pipeNominalInch,
  });

  /// Преобразовать в CalculatorDisplayViewState
  CalculatorDisplayViewState toViewState() {
    final derivedSections = <models.DerivedSection>[];

    // Создаём секции из context
    if (context.isNotEmpty) {
      derivedSections.add(
        models.DerivedSection(
          title: 'Context',
          items: context
              .map((item) {
                final parts = item.split(':');
                if (parts.length == 2) {
                  return models.DerivedItem(
                    label: parts[0].trim(),
                    value: parts[1].trim(),
                  );
                }
                return null;
              })
              .whereType<models.DerivedItem>()
              .toList(),
        ),
      );
    }

    // Создаём секции из derived
    if (derived.isNotEmpty) {
      derivedSections.add(
        models.DerivedSection(
          title: 'Hydraulics',
          items: derived
              .map((item) {
                final parts = item.split(':');
                if (parts.length == 2) {
                  return models.DerivedItem(
                    label: parts[0].trim(),
                    value: parts[1].trim(),
                  );
                }
                return null;
              })
              .whereType<models.DerivedItem>()
              .toList(),
        ),
      );
    }

    return CalculatorDisplayViewState(
      mainText: mainValue,
      derivedSections: derivedSections,
    );
  }
}

/// Проверка видимости Context Zone
/// 
/// Context Zone видна только если выбраны Material И Size.
bool isContextVisible(FakeDisplayState state) {
  return state.pipeMaterial != null &&
      state.pipeMaterial!.isNotEmpty &&
      state.pipeNominalInch != null &&
      state.pipeNominalInch! > 0;
}

