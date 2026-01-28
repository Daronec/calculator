import 'package:calc/core/calculators/field.dart';
import 'package:calc/core/units/unit.dart';
import 'package:calc/core/units/unit_value.dart';
import 'package:calc/core/units/units_registry.dart';
import 'package:calc/features/calculations/presentation/screens/calculator_runner/calculator_runner_wm.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template field_input.class}
/// Универсальный виджет ввода поля.
/// 
/// Отображает поле ввода с возможностью выбора единицы измерения.
/// Автоматически конвертирует значение при смене единицы.
/// Отображает ошибки валидации.
/// {@endtemplate}
class FieldInput extends StatefulWidget {
  /// Поле для ввода
  final Field field;

  /// {@macro field_input.class}
  const FieldInput({
    super.key,
    required this.field,
  });

  @override
  State<FieldInput> createState() => _FieldInputState();
}

class _FieldInputState extends State<FieldInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    final wm = context.read<CalculatorRunnerWM>();
    final value = wm.valueOf(widget.field.id);
    _controller = TextEditingController(
      text: value?.value.toString() ?? '',
    );
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  /// Синхронизировать контроллер с моделью
  /// 
  /// Вызывается ТОЛЬКО при внешних изменениях (смена единицы, calculate).
  /// НИКОГДА не вызывается во время пользовательского ввода.
  void _syncController(UnitValue? value) {
    if (_isEditing) return;

    final newText = value?.value.toString() ?? '';
    if (_controller.text != newText) {
      _controller.text = newText;
    }
  }

  @override
  void didUpdateWidget(FieldInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Синхронизируем контроллер ТОЛЬКО если мы не в процессе редактирования
    // и значение изменилось извне (например, при смене единицы)
    if (!_isEditing) {
      final wm = context.read<CalculatorRunnerWM>();
      final value = wm.valueOf(widget.field.id);
      _syncController(value);
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      // Потеря фокуса - фиксируем значение и синхронизируем контроллер
      _isEditing = false;
      final wm = context.read<CalculatorRunnerWM>();
      wm.commitValue(widget.field.id);
      final value = wm.valueOf(widget.field.id);
      _syncController(value);
    } else {
      // Получение фокуса - начинаем редактирование
      _isEditing = true;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) {
      throw FlutterError('AppLocalizations not found in context');
    }
    final wm = context.watch<CalculatorRunnerWM>();
    final value = wm.valueOf(widget.field.id);
    final error = wm.errorOf(widget.field.id);

    // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ синхронизируем контроллер в build()
    // Это вызовет перезапись во время пользовательского ввода
    // Синхронизация происходит только в:
    // - didUpdateWidget (если !_isEditing) - при внешних изменениях
    // - _onFocusChange (при потере фокуса) - фиксация значения
    // - onChanged единицы (внешнее событие) - смена единицы

    // Получаем список доступных единиц
    final units = widget.field.allowedUnits ??
        UnitsRegistry.forQuantity(widget.field.quantity);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.field.label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    border: const OutlineInputBorder(),
                    hintText: l10n.enterValue,
                    errorText: error,
                  ),
                  onChanged: (rawText) {
                    // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ форматируем обратно в строку
                    // WM работает только с raw input и parsed value
                    _isEditing = true;
                    
                    // Парсим raw input
                    if (rawText.isEmpty) {
                      // Если поле пустое, удаляем значение из WM
                      // (для опциональных полей это нормально)
                      // Для обязательных полей валидация покажет ошибку
                      // Используем silent: false для обновления canCalculate
                      // Контроллер защищен от перезаписи флагом _isEditing в _syncController
                      wm.clearValue(widget.field.id, silent: false);
                      return;
                    }
                    
                    final numValue = double.tryParse(rawText);
                    if (numValue != null) {
                      // Используем текущую единицу или единицу по умолчанию
                      final currentUnit = value?.unit ?? widget.field.defaultUnit;
                      // Используем silent: false для обновления canCalculate
                      // Контроллер защищен от перезаписи флагом _isEditing в _syncController
                      wm.setValue(
                        widget.field.id,
                        UnitValue(numValue, currentUnit),
                        silent: false,
                      );
                    }
                    // ❗ НЕ обновляем _controller.text здесь!
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Dropdown для выбора единицы измерения
              if (units.isNotEmpty)
                DropdownButton<Unit>(
                  value: value?.unit ?? widget.field.defaultUnit,
                  items: units
                      .map(
                        (unit) => DropdownMenuItem<Unit>(
                          value: unit,
                          child: Text(unit.symbol),
                        ),
                      )
                      .toList(),
                  onChanged: (newUnit) {
                    if (newUnit != null) {
                      // Смена единицы - внешнее событие, не пользовательский ввод
                      _isEditing = false;
                      wm.changeUnit(widget.field.id, newUnit);
                      // Синхронизируем контроллер с новым значением
                      final newValue = wm.valueOf(widget.field.id);
                      _syncController(newValue);
                    }
                  },
                )
              else
                Text(
                  value?.unit.symbol ?? widget.field.defaultUnit.symbol,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

