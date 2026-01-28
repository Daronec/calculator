import 'dart:io';

/// Генератор тест-скелетов из контракта
/// 
/// Этот скрипт генерирует test/contract/engine_contract_skeleton_test.dart
/// из contracts/calculator_engine.yaml
/// 
/// Использование:
/// ```bash
/// dart tools/generate_engine_contract_tests.dart
/// ```
void main() {
  final contractFile = File('contracts/calculator_engine.yaml');
  
  if (!contractFile.existsSync()) {
    stderr.writeln('❌ Contract file not found: ${contractFile.path}');
    exit(1);
  }

  final yamlContent = contractFile.readAsStringSync();
  
  // Парсим invariants из YAML
  final invariants = <Map<String, String>>[];
  final lines = yamlContent.split('\n');
  bool inInvariants = false;
  String? currentId;
  String? currentDescription;
  
  for (final line in lines) {
    final trimmed = line.trim();
    
    if (trimmed.startsWith('invariants:')) {
      inInvariants = true;
      continue;
    }
    
    if (inInvariants) {
      if (trimmed.isEmpty && currentId != null) {
        if (currentDescription != null) {
          invariants.add({
            'id': currentId,
            'description': currentDescription,
          });
        }
        currentId = null;
        currentDescription = null;
        continue;
      }
      
      if (trimmed.startsWith('id:')) {
        currentId = trimmed.substring(3).trim();
      } else if (trimmed.startsWith('description:')) {
        currentDescription = trimmed.substring(12).trim();
      } else if (trimmed.startsWith('-') && !trimmed.startsWith('id:') && !trimmed.startsWith('description:')) {
        // Новый invariant
        if (currentId != null && currentDescription != null) {
          invariants.add({
            'id': currentId,
            'description': currentDescription,
          });
        }
        currentId = null;
        currentDescription = null;
      }
    }
  }
  
  // Добавляем последний invariant
  if (currentId != null && currentDescription != null) {
    invariants.add({
      'id': currentId,
      'description': currentDescription,
    });
  }

  if (invariants.isEmpty) {
    stderr.writeln('⚠️  No invariants found in contract');
  }

  // Генерируем тест-скелет
  final buffer = StringBuffer()
    ..writeln("/// Автоматически сгенерированный тест-скелет из контракта")
    ..writeln("///")
    ..writeln("/// ВАЖНО: Этот файл генерируется автоматически.")
    ..writeln("/// Не редактируйте его вручную - изменения будут потеряны.")
    ..writeln("///")
    ..writeln("/// Для добавления новых тестов:")
    ..writeln("/// 1. Добавьте invariant в contracts/calculator_engine.yaml")
    ..writeln("/// 2. Перегенерируйте: dart tools/generate_engine_contract_tests.dart")
    ..writeln("/// 3. Реализуйте тест в сгенерированном файле")
    ..writeln("")
    ..writeln("import 'package:test/test.dart';")
    ..writeln("import 'package:calc/features/calculator/domain/calculator_engine.dart';")
    ..writeln("")
    ..writeln("void main() {")
    ..writeln("  late CalculatorEngine engine;")
    ..writeln("")
    ..writeln("  setUp(() {")
    ..writeln("    engine = CalculatorEngine();")
    ..writeln("  });")
    ..writeln("")
    ..writeln("  group('Contract Invariants', () {");

  for (final inv in invariants) {
    buffer
      ..writeln("")
      ..writeln("    test('${inv['id']}: ${inv['description']}', () {")
      ..writeln("      // TODO: Implement test for invariant ${inv['id']}")
      ..writeln("      // Description: ${inv['description']}")
      ..writeln("      //")
      ..writeln("      // Example:")
      ..writeln("      // final input = CalculationInput(...);")
      ..writeln("      // final result = engine.calculate(input);")
      ..writeln("      // expect(result, ...);")
      ..writeln("      fail('Test not implemented for ${inv['id']}');")
      ..writeln("    });");
  }

  buffer
    ..writeln("  });")
    ..writeln("}");

  // Записываем сгенерированный файл
  final testFile = File('test/contract/engine_contract_skeleton_test.dart');
  testFile.writeAsStringSync(buffer.toString());

  print('✅ Generated test skeleton: ${testFile.path}');
  print('   Found ${invariants.length} invariants');
  print('');
  print('⚠️  ВАЖНО: Реализуйте тесты в сгенерированном файле!');
}

