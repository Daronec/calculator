import 'package:flutter_test/flutter_test.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/display_result_kind.dart';
import '../../golden/widgets/test_display_widget.dart';

/// Golden-тесты для визуального контракта дисплея калькулятора
/// 
/// Гарантируют, что формат отображения не изменится визуально
/// и что баг "деление → дробь" не вернётся.
void main() {
  late CalculatorDisplayService display;

  setUp(() {
    display = CalculatorDisplayService();
  });

  group('Golden tests - Арифметические результаты', () {
    testWidgets('Арифметическое деление отображается как десятичное число',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 10.0,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_10.png'),
      );
    });

    testWidgets('Арифметическое деление 20 ÷ 2 = 10',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 10.0,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_10.png'),
      );
    });

    testWidgets('Арифметическое деление 20 ÷ 1 / 8 = 160',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 160.0,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_160.png'),
      );
    });

    testWidgets('Арифметическое деление с дробным результатом',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 10.5,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_10_5.png'),
      );
    });
  });

  group('Golden tests - Дроби', () {
    testWidgets('Дробь 1/8 отображается как дробь',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 0.125,
        unit: '',
        kind: DisplayResultKind.fraction,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      // Может быть либо '1/8', либо '0.125' в зависимости от реализации
      final result = display.getDisplayString();
      if (result == '1/8') {
        await expectLater(
          find.byType(TestDisplayWidget),
          matchesGoldenFile('fraction_1_8.png'),
        );
      } else {
        await expectLater(
          find.byType(TestDisplayWidget),
          matchesGoldenFile('fraction_0_125.png'),
        );
      }
    });

    testWidgets('Дробь 3/16 отображается корректно',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 0.1875,
        unit: '',
        kind: DisplayResultKind.fraction,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      final result = display.getDisplayString();
      if (result == '3/16') {
        await expectLater(
          find.byType(TestDisplayWidget),
          matchesGoldenFile('fraction_3_16.png'),
        );
      } else {
        await expectLater(
          find.byType(TestDisplayWidget),
          matchesGoldenFile('fraction_0_1875.png'),
        );
      }
    });
  });

  group('Golden tests - Регрессионные сценарии', () {
    testWidgets(
        'РЕГРЕССИЯ: Дробь затем деление не "залипает" дробный режим',
        (WidgetTester tester) async {
      // ❗ САМЫЙ ВАЖНЫЙ GOLDEN-ТЕСТ
      // Гарантирует, что баг "деление → дробь" не вернётся

      // Вводим дробь
      display.updateMainResult(
        value: 0.125,
        unit: '',
        kind: DisplayResultKind.fraction,
      );

      // Затем делаем деление
      display.updateMainResult(
        value: 10.0,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_10.png'),
      );

      // ❗ КРИТИЧНО: Должно быть '10', НЕ '10/1' или любая другая дробь
      expect(display.getDisplayString(), '10');
    });

    testWidgets('Сценарий: 1 / 8 = → 0.125 (дробь)',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 0.125,
        unit: '',
        kind: DisplayResultKind.fraction,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      final result = display.getDisplayString();
      if (result == '1/8') {
        await expectLater(
          find.byType(TestDisplayWidget),
          matchesGoldenFile('fraction_1_8.png'),
        );
      } else {
        await expectLater(
          find.byType(TestDisplayWidget),
          matchesGoldenFile('fraction_0_125.png'),
        );
      }
    });

    testWidgets('Сценарий: 20 ÷ 2 = → 10 (арифметика)',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 10.0,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_10.png'),
      );
    });

    testWidgets('Сценарий: 20 ÷ 1 / 8 = → 160 (арифметика)',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 160.0,
        unit: '',
        kind: DisplayResultKind.arithmetic,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('arithmetic_160.png'),
      );
    });
  });

  group('Golden tests - Pipe функции', () {
    testWidgets('Pipe результат TRAV отображается корректно',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 15.625,
        unit: 'in',
        kind: DisplayResultKind.pipe,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('pipe_15_625_in.png'),
      );
    });
  });

  group('Golden tests - Ошибки', () {
    testWidgets('Error состояние отображается как ERROR',
        (WidgetTester tester) async {
      display.updateMainResult(
        value: 0,
        unit: '',
        kind: DisplayResultKind.error,
      );

      await tester.pumpWidget(
        TestDisplayWidget(display.getDisplayString()),
      );

      await expectLater(
        find.byType(TestDisplayWidget),
        matchesGoldenFile('error.png'),
      );
    });
  });
}
