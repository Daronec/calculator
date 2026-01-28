import 'package:flutter/material.dart';

/// Тестовый виджет для golden-тестов дисплея калькулятора
/// 
/// Имитирует отображение результата на дисплее калькулятора
/// для визуального контракта через golden-тесты.
class TestDisplayWidget extends StatelessWidget {
  final String text;

  const TestDisplayWidget(
    this.text, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 32,
                color: Colors.greenAccent,
                fontFamily: 'monospace',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
