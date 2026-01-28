import 'package:calc/features/calculator/presentation/screens/calculator/engine/display_state.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/engine/display_context.dart';

/// ❗ LEGACY CLASS - ФАТАЛЬНО ОТКЛЮЧЕН
/// 
/// Этот класс больше НЕ используется для принятия решений об отображении.
/// Все решения теперь принимаются через DisplayResultKind в CalculatorDisplayService.
/// 
/// ⚠️ Если этот класс вызывается - приложение УПАДЁТ с assert.
/// 
/// {@template display_policy.class}
/// Единое место принятия решений об отображении дисплея.
///
/// Это чистый decision-layer без побочных эффектов.
/// Все решения о том, КАК отображать значение, принимаются здесь.
///
/// 🔒 ЗОЛОТОЕ ПРАВИЛО:
/// Дробь показывается ТОЛЬКО если пользователь ЯВНО находится
/// в режиме ввода дроби (InputMode.fraction).
/// Никаких проверок "если в строке есть /" - ТОЛЬКО InputMode.
/// {@endtemplate}
@Deprecated('Используйте DisplayResultKind в CalculatorDisplayService для принятия решений об отображении')
class DisplayPolicy {
  /// ❌ ФАТАЛЬНЫЙ КОНСТРУКТОР
  /// 
  /// Если этот конструктор вызывается - это архитектурная ошибка.
  /// Приложение упадёт с assert, чтобы показать ТОЧНОЕ место вызова.
  DisplayPolicy() {
    assert(
      false,
      '❌ DisplayPolicy instantiated — this is forbidden. '
      'Use DisplayResultKind + CalculatorDisplayService only. '
      'Check stacktrace to find the caller.',
    );
  }

  /// ❌ ФАТАЛЬНЫЙ МЕТОД
  /// 
  /// Если этот метод вызывается - это архитектурная ошибка.
  /// Приложение упадёт с throw, чтобы показать ТОЧНОЕ место вызова.
  DisplayState resolve(DisplayContext ctx) {
    throw StateError(
      '❌ DisplayPolicy.resolve() must never be called. '
      'Use DisplayResultKind in CalculatorDisplayService instead. '
      'Context: inputMode=${ctx.inputMode}, isResultShown=${ctx.isResultShown}',
    );
  }
}
