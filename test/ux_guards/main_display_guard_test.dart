import 'package:test/test.dart';
import 'ux_guard_helpers.dart';

/// UX-1: Main Display Invariant
/// 
/// Гарантирует, что главный результат:
/// - содержит ровно одно числовое значение
/// - не содержит контекст (Material, Size)
/// - не содержит derived (Re, f, Regime)
void main() {
  group('UX-1: Main Display Invariant', () {
    test('Main contains only numeric result', () {
      final state = FakeDisplayState(
        mainValue: '12.37 bar',
        context: ['Material: STEEL', 'Size: 2"'],
        derived: ['Re: 145000', 'Regime: Turbulent'],
      ).toViewState();

      final main = MainDisplayExtractor(state);

      expect(main.isNumericOnly, true,
          reason: 'Main должен содержать только числовое значение');
      expect(main.containsText('STEEL'), false,
          reason: 'Main не должен содержать материал');
      expect(main.containsText('Re'), false,
          reason: 'Main не должен содержать derived значения');
    });

    test('Main does not contain pipe material', () {
      final state = FakeDisplayState(
        mainValue: '8.2',
        context: ['Material: PVC', 'Size: 3"'],
        derived: [],
      ).toViewState();

      final main = MainDisplayExtractor(state);

      expect(main.containsContext(), false,
          reason: 'Main не должен содержать контекст трубы');
      expect(main.containsText('PVC'), false,
          reason: 'Main не должен содержать материал');
      expect(main.containsText('"'), false,
          reason: 'Main не должен содержать размер в дюймах');
    });

    test('Main does not contain derived values', () {
      final state = FakeDisplayState(
        mainValue: '0.018',
        context: [],
        derived: ['f: 0.018', 'Re: 145000'],
      ).toViewState();

      final main = MainDisplayExtractor(state);

      expect(main.containsDerived(), false,
          reason: 'Main не должен содержать derived значения');
      expect(main.containsText('f:'), false,
          reason: 'Main не должен содержать коэффициент трения');
      expect(main.containsText('Re:'), false,
          reason: 'Main не должен содержать число Рейнольдса');
    });

    test('Main can contain numeric value with unit', () {
      final testCases = [
        '12.37 bar',
        '145000',
        '0.018',
        '3.14159',
        '100 m/s',
      ];

      for (final mainValue in testCases) {
        final state = FakeDisplayState(
          mainValue: mainValue,
          context: [],
          derived: [],
        ).toViewState();

        final main = MainDisplayExtractor(state);

        expect(main.isNumericOnly, true,
            reason: 'Main "$mainValue" должен быть валидным числовым значением');
      }
    });

    test('Main rejects context keywords', () {
      final invalidCases = [
        'STEEL 2"',
        'Material: PVC',
        'Size: 3"',
        'PVC pipe',
      ];

      for (final mainValue in invalidCases) {
        final state = FakeDisplayState(
          mainValue: mainValue,
          context: [],
          derived: [],
        ).toViewState();

        final main = MainDisplayExtractor(state);

        expect(main.isNumericOnly, false,
            reason: 'Main "$mainValue" не должен содержать контекст');
      }
    });

    test('Main rejects derived keywords', () {
      final invalidCases = [
        'Re: 145000',
        'Regime: Turbulent',
        'f: 0.018',
        'Pressure loss: 100 Pa',
      ];

      for (final mainValue in invalidCases) {
        final state = FakeDisplayState(
          mainValue: mainValue,
          context: [],
          derived: [],
        ).toViewState();

        final main = MainDisplayExtractor(state);

        expect(main.isNumericOnly, false,
            reason: 'Main "$mainValue" не должен содержать derived значения');
      }
    });
  });
}

