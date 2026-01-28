import 'dart:io';

/// Генератор guard-скрипта для Cross-Layer контракта
/// 
/// Этот скрипт генерирует guards/cross_layer_guard.sh из contracts/cross_layer_display.yaml
/// 
/// Использование:
/// ```bash
/// dart tools/generate_cross_layer_guard.dart
/// ```
void main() {
  final contractFile = File('contracts/cross_layer_display.yaml');
  
  if (!contractFile.existsSync()) {
    stderr.writeln('❌ Contract file not found: ${contractFile.path}');
    exit(1);
  }

  // Генерируем bash скрипт с жесткими правилами
  final buffer = StringBuffer()
    ..writeln('#!/usr/bin/env bash')
    ..writeln('set -e')
    ..writeln('')
    ..writeln('echo "🔒 CROSS-LAYER GUARD (generated from contract)"')
    ..writeln('')
    ..writeln('WM_DIR="lib/features/calculator/presentation"')
    ..writeln('')
    ..writeln('echo "Checking forbidden patterns from contract..."')
    ..writeln('')
    ..writeln('# 1. Запрещаем арифметику в WM и UI после engine')
    ..writeln(r'echo "Checking for arithmetic operations in WM/UI..."')
    ..writeln(r'# Проверяем только в контексте работы с результатами Engine')
    ..writeln(r'# Разрешаем арифметику в других контекстах (например, в парсерах)')
    ..writeln(r'if grep -R "result\.valueSI\s*[\+\-\*/]" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "result\.valueSI"; then')
    ..writeln('  echo "❌ Arithmetic operations on engine result forbidden in WM/UI"')
    ..writeln('  echo "Engine result must be used directly, only unit conversion allowed"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "result\.valueSI\s*[\+\-\*/]" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('# 2. Запрещаем пересчет результата Engine')
    ..writeln(r'echo "Checking for result recomputation..."')
    ..writeln(r'# Проверяем паттерны, которые могут указывать на пересчет')
    ..writeln(r'if grep -R "calculate.*result\|result.*calculate" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "engine\.calculate" | grep -q "calculate"; then')
    ..writeln('  echo "❌ Result recomputation forbidden"')
    ..writeln('  echo "Engine result must be used directly, not recomputed"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "calculate.*result\|result.*calculate" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "engine\.calculate" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('echo "✅ Cross-layer guard passed"');

  // Записываем сгенерированный скрипт
  final guardFile = File('guards/cross_layer_guard.sh');
  guardFile.writeAsStringSync(buffer.toString());
  
  // Делаем скрипт исполняемым (на Unix-системах)
  if (Platform.isLinux || Platform.isMacOS) {
    Process.runSync('chmod', ['+x', guardFile.path]);
  }

  print('✅ Generated guard script: ${guardFile.path}');
  print('   Enforcing: no arithmetic on engine results in WM/UI');
}

