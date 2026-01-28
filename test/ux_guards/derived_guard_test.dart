import 'package:calc/features/calculator/presentation/display/display_item_ui.dart' as ui;
import 'package:test/test.dart';
import 'ux_guard_helpers.dart';

/// UX-3: Derived Isolation
/// 
/// Гарантирует, что derived значения (Re, f, Regime):
/// - отображаются только в Derived зоне
/// - read-only (не редактируются)
/// - не попадают в Main
void main() {
  group('UX-3: Derived Isolation', () {
    test('Derived values are isolated from main', () {
      final state = FakeDisplayState(
        mainValue: '12.37 bar',
        context: ['Material: STEEL'],
        derived: ['Re: 145000', 'Regime: Turbulent', 'f: 0.018'],
      ).toViewState();

      final main = MainDisplayExtractor(state);
      final derived = DerivedExtractor(state);

      // Main не содержит derived
      expect(main.containsText('Re'), false,
          reason: 'Main не должен содержать число Рейнольдса');
      expect(main.containsText('Regime'), false,
          reason: 'Main не должен содержать режим течения');
      expect(main.containsText('f:'), false,
          reason: 'Main не должен содержать коэффициент трения');

      // Derived содержит derived значения
      expect(derived.contains('Re'), true,
          reason: 'Derived должен содержать число Рейнольдса');
      expect(derived.contains('Regime'), true,
          reason: 'Derived должен содержать режим течения');
      expect(derived.contains('f'), true,
          reason: 'Derived должен содержать коэффициент трения');
    });

    test('Derived values never leak into main', () {
      final testCases = [
        FakeDisplayState(
          mainValue: '12.37 bar',
          context: [],
          derived: ['Re: 145000'],
        ),
        FakeDisplayState(
          mainValue: '100 m/s',
          context: [],
          derived: ['f: 0.018'],
        ),
        FakeDisplayState(
          mainValue: '50 Pa',
          context: [],
          derived: ['Regime: Turbulent'],
        ),
      ];

      for (final fakeState in testCases) {
        final state = fakeState.toViewState();
        final main = MainDisplayExtractor(state);

        // Проверяем изоляцию: main не должен содержать метки derived
        expect(main.containsText('Re:'), false,
            reason: 'Main не должен содержать метку "Re:"');
        expect(main.containsText('f:'), false,
            reason: 'Main не должен содержать метку "f:"');
        expect(main.containsText('Regime:'), false,
            reason: 'Main не должен содержать метку "Regime:"');
      }
    });

    test('Derived sections are properly classified', () {
      final state = FakeDisplayState(
        mainValue: '12.37',
        context: ['Material: STEEL'],
        derived: ['Re: 145000', 'f: 0.018', 'Regime: Turbulent'],
      ).toViewState();

      final derived = DerivedExtractor(state);

      expect(derived.derivedSections.length, greaterThan(0),
          reason: 'Должны быть derived секции');
      expect(derived.derivedSections.any((s) => s.title == 'Hydraulics'), true,
          reason: 'Derived секции должны иметь соответствующий title');
    });

    test('Derived contains only computed values', () {
      final state = FakeDisplayState(
        mainValue: '100 m/s',
        context: ['Length: 10 m', 'Diameter: 0.1 m'],
        derived: ['Re: 145000', 'f: 0.018', 'Pressure loss: 100 Pa'],
      ).toViewState();

      final derived = DerivedExtractor(state);

      // Derived содержит только вычисленные значения
      expect(derived.contains('Re'), true,
          reason: 'Derived должен содержать число Рейнольдса');
      expect(derived.contains('f'), true,
          reason: 'Derived должен содержать коэффициент трения');
      expect(derived.contains('Pressure'), true,
          reason: 'Derived должен содержать потери давления');

      // Входные параметры должны быть в Context, а не в Derived
      final derivedLabels = derived.derivedItems.map((item) => item.label.toLowerCase()).toList();
      
      // Проверяем классификацию: входные параметры не должны быть в derived
      expect(derivedLabels.contains('length'), false,
          reason: 'Length (входной параметр) не должен быть в Derived');
      expect(derivedLabels.contains('diameter'), false,
          reason: 'Diameter (входной параметр) не должен быть в Derived');
      
      // Проверяем, что computed values (Re, f, Pressure) есть в derived
      expect(derivedLabels.any((label) => label.startsWith('re')), true,
          reason: 'Re должен быть в Derived');
      expect(derivedLabels.any((label) => label.startsWith('f')), true,
          reason: 'f должен быть в Derived');
    });

    test('Derived is read-only (semantic check)', () {
      final state = FakeDisplayState(
        mainValue: '12.37',
        context: [],
        derived: ['Re: 145000', 'f: 0.018'],
      ).toViewState();

      final derived = DerivedExtractor(state);

      // Derived значения не должны быть редактируемыми
      // Это семантическая проверка: derived всегда read-only
      expect(derived.derivedItems.length, greaterThan(0),
          reason: 'Derived должен содержать элементы');
      
      // Все derived элементы должны быть ui.DerivedItem (read-only по семантике)
      for (final item in derived.derivedItems) {
        expect(item, isA<ui.DerivedItem>(),
            reason: 'Все derived элементы должны быть DerivedItem (read-only)');
      }
    });
  });
}

