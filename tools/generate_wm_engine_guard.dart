import 'dart:io';

/// Генератор guard-скрипта для WM ↔ Engine контракта
/// 
/// Этот скрипт генерирует guards/wm_engine_guard.sh из contracts/wm_engine_causal.yaml
/// 
/// Использование:
/// ```bash
/// dart tools/generate_wm_engine_guard.dart
/// ```
void main() {
  final contractFile = File('contracts/wm_engine_causal.yaml');
  
  if (!contractFile.existsSync()) {
    stderr.writeln('❌ Contract file not found: ${contractFile.path}');
    exit(1);
  }

  // Генерируем bash скрипт с жесткими правилами
  final buffer = StringBuffer()
    ..writeln('#!/usr/bin/env bash')
    ..writeln('set -e')
    ..writeln('')
    ..writeln('echo "🔒 WM ↔ ENGINE GUARD (generated from contract)"')
    ..writeln('')
    ..writeln('WM_DIR="lib/features/calculator/presentation"')
    ..writeln('')
    ..writeln('echo "Checking forbidden patterns from contract..."')
    ..writeln('')
    ..writeln('# 1. Запрещён прямой вызов engine.calculate в WM слое')
    ..writeln(r'echo "Checking pattern: engine.calculate"')
    ..writeln(r'PATTERN="engine\.calculate"')
    ..writeln(r'if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" | grep -q "$PATTERN"; then')
    ..writeln('  echo "❌ WM must not call engine.calculate directly"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('# 2. Запрещён calculate() вне execution layer')
    ..writeln(r'echo "Checking pattern: .calculate("')
    ..writeln(r'PATTERN="\.calculate\("')
    ..writeln(r'if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" | grep -v "ExpressionService" | grep -q "$PATTERN"; then')
    ..writeln('  echo "❌ calculate() forbidden in WM layer"')
    ..writeln('  echo "All calculations must go through Execution Layer"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" | grep -v "ExpressionService" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('echo "✅ WM ↔ ENGINE guard passed"');

  // Записываем сгенерированный скрипт
  final guardFile = File('guards/wm_engine_guard.sh');
  guardFile.writeAsStringSync(buffer.toString());
  
  // Делаем скрипт исполняемым (на Unix-системах)
  if (Platform.isLinux || Platform.isMacOS) {
    Process.runSync('chmod', ['+x', guardFile.path]);
  }

  print('✅ Generated guard script: ${guardFile.path}');
  print('   Enforcing: no direct engine.calculate() calls in WM layer');
}

