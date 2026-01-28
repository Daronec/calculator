import 'package:calc/core/units/unit.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// {@template value_input.class}
/// Поле ввода значения для конвертации.
/// 
/// Фикс ввода: значение "220" вводится полностью, не превращается в "2.0".
/// Использует _isEditing флаг для предотвращения перезаписи во время ввода.
/// {@endtemplate}
class ValueInput extends StatefulWidget {
  /// Текущее значение
  final double value;

  /// Единица измерения
  final Unit unit;

  /// Callback при изменении значения
  final ValueChanged<double> onChanged;

  /// {@macro value_input.class}
  const ValueInput({
    super.key,
    required this.value,
    required this.unit,
    required this.onChanged,
  });

  @override
  State<ValueInput> createState() => _ValueInputState();
}

class _ValueInputState extends State<ValueInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.value == 0.0 ? '' : widget.value.toString(),
    );
    _focusNode = FocusNode();
    _focusNode.addListener(_onFocusChange);
  }

  /// Синхронизировать контроллер с моделью
  /// 
  /// Вызывается ТОЛЬКО при внешних изменениях (смена единицы).
  /// НИКОГДА не вызывается во время пользовательского ввода.
  void _syncController(double value) {
    if (_isEditing) return;

    final newText = value == 0.0 ? '' : value.toString();
    if (_controller.text != newText) {
      _controller.text = newText;
    }
  }

  @override
  void didUpdateWidget(ValueInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Синхронизируем контроллер ТОЛЬКО если мы не в процессе редактирования
    // и значение изменилось извне (например, при сбросе)
    if (!_isEditing) {
      _syncController(widget.value);
    }
  }

  void _onFocusChange() {
    if (!_focusNode.hasFocus) {
      // Потеря фокуса - фиксируем значение
      _isEditing = false;
      final text = _controller.text;
      if (text.isNotEmpty) {
        final value = double.tryParse(text);
        if (value != null) {
          widget.onChanged(value);
        }
      }
      // Синхронизируем контроллер с финальным значением
      _syncController(widget.value);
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
    // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ синхронизируем контроллер в build()
    // Это вызовет перезапись во время пользовательского ввода
    // Синхронизация происходит только в:
    // - didUpdateWidget (если !_isEditing) - при внешних изменениях
    // - _onFocusChange (при потере фокуса) - фиксация значения

    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      keyboardType: const TextInputType.numberWithOptions(
        decimal: true,
        signed: true,
      ),
      decoration: InputDecoration(
        labelText: AppLocalizations.of(context)?.enterValue ?? 'Введите значение',
        hintText: AppLocalizations.of(context)?.enterValue ?? 'Введите число',
        suffixText: widget.unit.symbol,
        border: const OutlineInputBorder(),
      ),
      onChanged: (rawText) {
        // ❗ КРИТИЧЕСКИ ВАЖНО: НЕ форматируем обратно в строку
        // WM работает только с raw input и parsed value
        _isEditing = true;

        // Парсим raw input
        if (rawText.isEmpty) {
          widget.onChanged(0.0);
          return;
        }

        final numValue = double.tryParse(rawText);
        if (numValue != null) {
          widget.onChanged(numValue);
        }
        // ❗ НЕ обновляем _controller.text здесь!
      },
    );
  }
}
