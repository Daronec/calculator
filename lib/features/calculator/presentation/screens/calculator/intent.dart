/// Намерение пользователя (Intent)
/// 
/// WM обрабатывает Intent'ы, а не прямые вызовы методов.
/// Это позволяет формализовать контракт и сделать WM контрактной FSM.
/// 
/// См. contracts/calculator_wm.yaml для полного описания контракта.
sealed class Intent {
  const Intent();
  
  /// Намерение ввести цифру
  const factory Intent.digit(String digit) = DigitIntent;
  
  /// Намерение очистить выражение
  const factory Intent.clear() = ClearIntent;
  
  /// Намерение выполнить расчет (равно)
  const factory Intent.equals() = EqualsIntent;
  
  /// Намерение удалить последний символ
  const factory Intent.delete() = DeleteIntent;
  
  /// Намерение изменить режим калькулятора
  const factory Intent.changeMode() = ChangeModeIntent;
  
  /// Намерение изменить единицу измерения ввода
  const factory Intent.changeInputUnit(String unit) = ChangeInputUnitIntent;
  
  /// Намерение изменить трубу
  const factory Intent.changePipe(String pipeId) = ChangePipeIntent;
  
  /// Намерение изменить фитинг
  const factory Intent.changeFitting(String fittingId) = ChangeFittingIntent;
  
  /// Намерение добавить функцию
  const factory Intent.addFunction(String function) = AddFunctionIntent;
  
  /// Намерение добавить константу
  const factory Intent.addConstant(String constant) = AddConstantIntent;
  
  /// Намерение выполнить операцию с памятью
  const factory Intent.memoryOperation(String operation) = MemoryOperationIntent;
}

/// Намерение ввести цифру
final class DigitIntent extends Intent {
  final String digit;
  const DigitIntent(this.digit);
}

/// Намерение очистить выражение
final class ClearIntent extends Intent {
  const ClearIntent();
}

/// Намерение выполнить расчет
final class EqualsIntent extends Intent {
  const EqualsIntent();
}

/// Намерение удалить последний символ
final class DeleteIntent extends Intent {
  const DeleteIntent();
}

/// Намерение изменить режим калькулятора
final class ChangeModeIntent extends Intent {
  const ChangeModeIntent();
}

/// Намерение изменить единицу измерения ввода
final class ChangeInputUnitIntent extends Intent {
  final String unit;
  const ChangeInputUnitIntent(this.unit);
}

/// Намерение изменить трубу
final class ChangePipeIntent extends Intent {
  final String pipeId;
  const ChangePipeIntent(this.pipeId);
}

/// Намерение изменить фитинг
final class ChangeFittingIntent extends Intent {
  final String fittingId;
  const ChangeFittingIntent(this.fittingId);
}

/// Намерение добавить функцию
final class AddFunctionIntent extends Intent {
  final String function;
  const AddFunctionIntent(this.function);
}

/// Намерение добавить константу
final class AddConstantIntent extends Intent {
  final String constant;
  const AddConstantIntent(this.constant);
}

/// Намерение выполнить операцию с памятью
final class MemoryOperationIntent extends Intent {
  final String operation; // "M+", "M-", "MR", "MC"
  const MemoryOperationIntent(this.operation);
}

