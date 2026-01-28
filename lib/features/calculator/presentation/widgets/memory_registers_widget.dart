import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';
import 'package:flutter/material.dart';

/// {@template memory_registers_widget.class}
/// Виджет для отображения регистров памяти M1–M9.
/// Показывает содержимое всех регистров и позволяет взаимодействовать с ними.
/// {@endtemplate}
class MemoryRegistersWidget extends StatelessWidget {
  /// Сервис памяти калькулятора
  final ICalculatorMemoryService memoryService;

  /// Callback при нажатии на регистр
  final void Function(int register)? onRegisterTap;

  /// Callback при очистке регистра
  final void Function(int register)? onRegisterClear;

  /// {@macro memory_registers_widget.class}
  const MemoryRegistersWidget({
    super.key,
    required this.memoryService,
    this.onRegisterTap,
    this.onRegisterClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Регистры памяти',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          // Основная память (M)
          _buildMemoryRegister(
            context,
            label: 'M',
            value: memoryService.memoryValue,
            unit: memoryService.memoryUnit,
            hasValue: memoryService.hasMemoryValue(),
            onTap: () => onRegisterTap?.call(0),
            onClear: () => onRegisterClear?.call(0),
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          // Регистры M1–M9
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(9, (index) {
              final register = index + 1;
              final hasValue = memoryService.hasRegisterValue(register);
              final value = memoryService.getRegisterValue(register);
              final unit = memoryService.getRegisterUnit(register);
              
              return _buildMemoryRegister(
                context,
                label: 'M$register',
                value: value ?? '',
                unit: unit ?? '',
                hasValue: hasValue,
                onTap: () => onRegisterTap?.call(register),
                onClear: () => onRegisterClear?.call(register),
                isCompact: true,
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryRegister(
    BuildContext context, {
    required String label,
    required String value,
    required String unit,
    required bool hasValue,
    required VoidCallback? onTap,
    required VoidCallback? onClear,
    bool isCompact = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.all(isCompact ? 8 : 12),
        decoration: BoxDecoration(
          color: hasValue ? Colors.deepPurple[50] : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: hasValue ? Colors.deepPurple[300]! : Colors.grey[300]!,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: hasValue ? Colors.deepPurple[800] : Colors.grey[600],
                fontSize: isCompact ? 12 : 14,
              ),
            ),
            const SizedBox(width: 8),
            if (hasValue) ...[
              Text(
                value,
                style: TextStyle(
                  fontSize: isCompact ? 11 : 13,
                  color: Colors.deepPurple[800],
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: TextStyle(
                    fontSize: isCompact ? 10 : 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ] else ...[
              Text(
                'Пусто',
                style: TextStyle(
                  fontSize: isCompact ? 10 : 12,
                  color: Colors.grey[500],
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
            if (hasValue && onClear != null) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: Icon(
                  Icons.close,
                  size: isCompact ? 16 : 18,
                  color: Colors.grey[600],
                ),
                onPressed: onClear,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
