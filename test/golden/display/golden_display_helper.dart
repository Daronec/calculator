import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// {@template golden_display_helper.class}
/// Базовый хелпер для golden-тестов дисплея калькулятора.
///
/// Используется для создания изолированного виджета дисплея
/// без зависимости от всего экрана калькулятора.
/// {@endtemplate}
class GoldenDisplayHelper {
  /// Отобразить дисплей с заданным значением
  ///
  /// [tester] - WidgetTester из flutter_test
  /// [value] - значение для отображения
  /// [key] - ключ для поиска виджета (по умолчанию 'calculator-display-text')
  static Future<void> pumpDisplay(
    WidgetTester tester,
    String value, {
    String key = 'calculator-display-text',
  }) async {
    final display = ValueNotifier<String>(value);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.black,
          body: Center(
            child: Container(
              width: 400,
              height: 100,
              color: Colors.black,
              padding: const EdgeInsets.all(16),
              alignment: Alignment.centerRight,
              child: ValueListenableBuilder<String>(
                valueListenable: display,
                builder: (_, value, __) {
                  return Text(
                    value,
                    key: Key(key),
                    style: const TextStyle(
                      fontSize: 32,
                      color: Colors.greenAccent,
                      fontFamily: 'monospace',
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
  }

  /// Отобразить дисплей с подписью (например, "TRAV 15′-5 5/8″")
  ///
  /// [tester] - WidgetTester из flutter_test
  /// [label] - подпись (например, "TRAV", "TO", "CUT")
  /// [value] - значение для отображения
  static Future<void> pumpDisplayWithLabel(
    WidgetTester tester,
    String label,
    String value,
  ) async {
    await pumpDisplay(tester, '$label $value');
  }
}
