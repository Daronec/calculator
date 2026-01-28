/// Эффект (Effect) - что должно произойти в результате обработки Intent
/// 
/// WM эмитит Effects, но не выполняет их сам.
/// Effects обрабатываются внешними обработчиками.
/// 
/// См. contracts/calculator_wm.yaml для полного описания контракта.
sealed class Effect {
  const Effect();
  
  /// Эффект: выполнить расчет
  const factory Effect.calculate() = CalculateEffect;
  
  /// Эффект: обновить отображение
  const factory Effect.updateDisplay(String display) = UpdateDisplayEffect;
  
  /// Эффект: показать ошибку
  const factory Effect.showError(String error) = ShowErrorEffect;
  
  /// Эффект: очистить отображение
  const factory Effect.clearDisplay() = ClearDisplayEffect;
  
  /// Эффект: навигация
  const factory Effect.navigate(String route) = NavigateEffect;
  
  /// Эффект: обновить состояние
  const factory Effect.updateState(String stateName, dynamic value) = UpdateStateEffect;
}

/// Эффект: выполнить расчет
final class CalculateEffect extends Effect {
  const CalculateEffect();
}

/// Эффект: обновить отображение
final class UpdateDisplayEffect extends Effect {
  final String display;
  const UpdateDisplayEffect(this.display);
}

/// Эффект: показать ошибку
final class ShowErrorEffect extends Effect {
  final String error;
  const ShowErrorEffect(this.error);
}

/// Эффект: очистить отображение
final class ClearDisplayEffect extends Effect {
  const ClearDisplayEffect();
}

/// Эффект: навигация
final class NavigateEffect extends Effect {
  final String route;
  const NavigateEffect(this.route);
}

/// Эффект: обновить состояние
final class UpdateStateEffect extends Effect {
  final String stateName;
  final dynamic value;
  const UpdateStateEffect(this.stateName, this.value);
}

