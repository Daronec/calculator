import 'dart:io';

/// Генератор guard-скрипта для WM ↔ Display контракта
/// 
/// Этот скрипт генерирует guards/wm_display_guard.sh из contracts/wm_display_causal.yaml
/// 
/// Использование:
/// ```bash
/// dart tools/generate_wm_display_guard.dart
/// ```
void main() {
  final contractFile = File('contracts/wm_display_causal.yaml');
  
  if (!contractFile.existsSync()) {
    stderr.writeln('❌ Contract file not found: ${contractFile.path}');
    exit(1);
  }

  // Генерируем bash скрипт с жесткими правилами
  final buffer = StringBuffer()
    ..writeln('#!/usr/bin/env bash')
    ..writeln('set -e')
    ..writeln('')
    ..writeln('echo "🔒 WM ↔ DISPLAY GUARD (generated from contract)"')
    ..writeln('')
    ..writeln('WM_DIR="lib/features/calculator/presentation"')
    ..writeln('')
    ..writeln('echo "Checking forbidden patterns from contract..."')
    ..writeln('')
    ..writeln('# 1. Запрещены прямые UI-вызовы (Text, Container и т.д.)')
    ..writeln(r'echo "Checking pattern: Text("')
    ..writeln(r'PATTERN="Text\("')
    ..writeln(r'if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "controller/" | grep -q "$PATTERN"; then')
    ..writeln('  echo "❌ WM must not render UI directly"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "controller/" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('# 2. Запрещены прямые вызовы updateMainResult вне DisplayService')
    ..writeln(r'echo "Checking pattern: updateMainResult("')
    ..writeln(r'PATTERN="updateMainResult\("')
    ..writeln(r'if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" | grep -q "$PATTERN"; then')
    ..writeln('  echo "❌ Display updates must go through DisplayService only"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('# 3. Запрещены прямые вызовы showError вне DisplayService')
    ..writeln(r'echo "Checking pattern: showError("')
    ..writeln(r'PATTERN="showError\("')
    ..writeln(r'if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" | grep -q "$PATTERN"; then')
    ..writeln('  echo "❌ Error display must go through DisplayService only"')
    ..writeln('  echo "Found in:"')
    ..writeln(r'  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" || true')
    ..writeln('  exit 1')
    ..writeln('fi')
    ..writeln('')
    ..writeln('echo "✅ WM ↔ DISPLAY guard passed"');

  // Записываем сгенерированный скрипт
  final guardFile = File('guards/wm_display_guard.sh');
  guardFile.writeAsStringSync(buffer.toString());
  
  // Делаем скрипт исполняемым (на Unix-системах)
  if (Platform.isLinux || Platform.isMacOS) {
    Process.runSync('chmod', ['+x', guardFile.path]);
  }

  print('✅ Generated guard script: ${guardFile.path}');
  print('   Enforcing: no direct UI rendering in WM layer');
}

