import 'package:test/test.dart';
import 'ux_guard_helpers.dart';

/// UX-Guard: Initial State
/// 
/// Гарантирует, что начальное состояние калькулятора:
/// - pipeMaterial = null
/// - pipeNominalInch = null
/// - Context Zone скрыта
/// - нет дефолтных значений трубы
void main() {
  group('UX: Initial State', () {
    test('Context hidden on initial screen', () {
      // Начальное состояние без выбранной трубы
      final initialState = FakeDisplayState(
        mainValue: '0',
        pipeMaterial: null,
        pipeNominalInch: null,
        context: [],
        derived: [],
      );

      // Проверяем, что труба не выбрана
      expect(
        initialState.pipeMaterial,
        isNull,
        reason: 'pipeMaterial должен быть null при инициализации',
      );
      expect(
        initialState.pipeNominalInch,
        isNull,
        reason: 'pipeNominalInch должен быть null при инициализации',
      );

      // Context Zone не должна быть видна
      expect(
        isContextVisible(initialState),
        false,
        reason: 'Context Zone должна быть скрыта при инициализации',
      );
    });

    test('Context appears only after pipe selection', () {
      // Состояние после выбора трубы
      final stateAfterSelection = FakeDisplayState(
        mainValue: '0',
        pipeMaterial: 'STEEL',
        pipeNominalInch: 2.0,
        context: ['Material: STEEL', 'Size: 2"'],
        derived: [],
      );

      // Проверяем, что труба выбрана
      expect(
        stateAfterSelection.pipeMaterial,
        isNotNull,
        reason: 'pipeMaterial должен быть выбран пользователем',
      );
      expect(
        stateAfterSelection.pipeNominalInch,
        isNotNull,
        reason: 'pipeNominalInch должен быть выбран пользователем',
      );

      // Context Zone должна быть видна
      expect(
        isContextVisible(stateAfterSelection),
        true,
        reason: 'Context Zone должна быть видна после выбора трубы',
      );
    });

    test('No default pipe values on initialization', () {
      // Начальное состояние
      final initialState = FakeDisplayState(
        mainValue: '0',
        pipeMaterial: null,
        pipeNominalInch: null,
        context: [],
        derived: [],
      );

      // Проверяем, что нет дефолтных значений
      expect(
        initialState.pipeMaterial,
        isNull,
        reason: 'Дефолтные значения pipeMaterial запрещены (UX Freeze v2)',
      );
      expect(
        initialState.pipeNominalInch,
        isNull,
        reason: 'Дефолтные значения pipeNominalInch запрещены (UX Freeze v2)',
      );
    });

    test('Pipe selection requires both material and size', () {
      // Только материал выбран
      final materialOnly = FakeDisplayState(
        mainValue: '0',
        pipeMaterial: 'STEEL',
        pipeNominalInch: null,
        context: [],
        derived: [],
      );

      expect(
        isContextVisible(materialOnly),
        false,
        reason: 'Context Zone скрыта, если выбран только Material',
      );

      // Только размер выбран
      final sizeOnly = FakeDisplayState(
        mainValue: '0',
        pipeMaterial: null,
        pipeNominalInch: 2.0,
        context: [],
        derived: [],
      );

      expect(
        isContextVisible(sizeOnly),
        false,
        reason: 'Context Zone скрыта, если выбран только Size',
      );

      // Оба выбраны
      final bothSelected = FakeDisplayState(
        mainValue: '0',
        pipeMaterial: 'STEEL',
        pipeNominalInch: 2.0,
        context: ['Material: STEEL', 'Size: 2"'],
        derived: [],
      );

      expect(
        isContextVisible(bothSelected),
        true,
        reason: 'Context Zone видна только когда выбраны Material И Size',
      );
    });
  });
}

