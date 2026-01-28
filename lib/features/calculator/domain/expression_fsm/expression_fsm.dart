import 'package:calc/features/calculator/domain/expression_fsm/expression_state.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_event.dart';
import 'package:calc/features/calculator/domain/expression_fsm/expression_action.dart';

/// {@template expression_fsm.class}
/// Конечный автомат (FSM) для управления жизненным циклом выражения.
///
/// FSM определяет, что делать с expression при каждом событии:
/// - очищать ли выражение
/// - продолжать ли от результата
/// - начинать ли новое выражение
///
/// FSM НЕ форматирует, НЕ считает, НЕ знает про UI.
/// Она возвращает инструкции (ExpressionAction), а не делает побочные эффекты.
/// {@endtemplate}
class ExpressionFSM {
  ExpressionState _state = ExpressionState.empty;

  /// Текущее состояние FSM
  ExpressionState get state => _state;

  /// Проверить, можно ли вычислять выражение для данного события
  ///
  /// 🔥 КРИТИЧЕСКИ ВАЖНО: Вычисление должно происходить при ПЕРВОМ `=`,
  /// а не при втором. Этот метод проверяет, можно ли вычислять ДО того,
  /// как FSM изменит состояние.
  bool canCompute(ExpressionEvent event) {
    return event is EqualsEvent && _state == ExpressionState.building;
  }

  /// Обработать событие и вернуть список действий
  ///
  /// [lastResult] - последний вычисленный результат (используется для продолжения после `=`)
  List<ExpressionAction> onEvent(
    ExpressionEvent event, {
    double? lastResult,
  }) {
    switch (_state) {
      case ExpressionState.empty:
        return _fromEmpty(event, lastResult);

      case ExpressionState.building:
        return _fromBuilding(event);

      case ExpressionState.afterEquals:
        return _fromAfterEquals(event, lastResult);

      case ExpressionState.error:
        return _fromError(event);
    }
  }

  /// Обработка событий из состояния EMPTY
  List<ExpressionAction> _fromEmpty(
    ExpressionEvent event,
    double? lastResult,
  ) {
    if (event is DigitEvent) {
      _state = ExpressionState.building;
      return [AppendDigit(event.digit)];
    }

    if (event is OperatorEvent) {
      // 🔥 КРИТИЧЕСКИ ВАЖНО: Открывающая скобка `(` разрешена из пустого состояния
      // Это начало нового выражения, не требующее предыдущего результата
      if (event.operator == '(') {
        _state = ExpressionState.building;
        return [AppendOperator(event.operator)];
      }
      
      // Для остальных операторов требуется lastResult (продолжение от результата)
      if (lastResult != null) {
        _state = ExpressionState.building;
        return [
          SetExpressionValue(lastResult),
          AppendOperator(event.operator),
        ];
      }
    }

    if (event is ClearAllEvent) {
      return [const ClearExpression()];
    }

    if (event is ErrorEvent) {
      _state = ExpressionState.error;
      return [const ClearExpression()];
    }

    return [const NoOp()];
  }

  /// Обработка событий из состояния BUILDING
  List<ExpressionAction> _fromBuilding(ExpressionEvent event) {
    if (event is DigitEvent) {
      return [AppendDigit(event.digit)];
    }

    if (event is OperatorEvent) {
      return [AppendOperator(event.operator)];
    }

    if (event is EqualsEvent) {
      _state = ExpressionState.afterEquals;
      // Вычисление выполняется снаружи, FSM только меняет состояние
      return [];
    }

    if (event is ClearEvent || event is ClearAllEvent) {
      _state = ExpressionState.empty;
      return [const ClearExpression()];
    }

    return [const NoOp()];
  }

  /// Обработка событий из состояния AFTER_EQUALS
  ///
  /// 🔥 КРИТИЧЕСКИ ВАЖНО: Здесь гарантируется, что старое выражение не протечёт
  List<ExpressionAction> _fromAfterEquals(
    ExpressionEvent event,
    double? lastResult,
  ) {
    if (event is DigitEvent) {
      // Ввод цифры после `=` начинает новое выражение
      _state = ExpressionState.building;
      return [
        const ClearExpression(),
        AppendDigit(event.digit),
      ];
    }

    if (event is OperatorEvent && lastResult != null) {
      // Оператор после `=` продолжает от результата
      _state = ExpressionState.building;
      return [
        const ClearExpression(),
        SetExpressionValue(lastResult),
        AppendOperator(event.operator),
      ];
    }

    if (event is EqualsEvent && lastResult != null) {
      // Повторное нажатие `=` - повторяем последнюю операцию (опционально)
      // Пока просто остаёмся в состоянии afterEquals
      return [const NoOp()];
    }

    if (event is ClearEvent || event is ClearAllEvent) {
      _state = ExpressionState.empty;
      return [const ClearExpression()];
    }

    return [const NoOp()];
  }

  /// Обработка событий из состояния ERROR
  List<ExpressionAction> _fromError(ExpressionEvent event) {
    if (event is DigitEvent || event is ClearEvent || event is ClearAllEvent) {
      _state = ExpressionState.empty;
      return [const ClearExpression()];
    }
    return [const NoOp()];
  }

  /// Сбросить FSM в начальное состояние
  void reset() {
    _state = ExpressionState.empty;
  }
}
