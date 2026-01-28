import 'dart:io';

/// Генератор guard-скрипта для WM из контракта
/// 
/// Этот скрипт генерирует guards/wm_guard.sh из contracts/calculator_wm.yaml
/// 
/// Использование:
/// ```bash
/// dart tools/generate_wm_guard.dart
/// ```
void main() {
  final contractFile = File('contracts/calculator_wm.yaml');
  
  if (!contractFile.existsSync()) {
    stderr.writeln('❌ Contract file not found: ${contractFile.path}');
    exit(1);
  }

  final yamlContent = contractFile.readAsStringSync();
  
  // Парсим forbidden_patterns из YAML
  final patterns = <String>[];
  final lines = yamlContent.split('\n');
  bool inForbiddenPatterns = false;
  
  for (final line in lines) {
    final trimmed = line.trim();
    
    if (trimmed.startsWith('forbidden_patterns:')) {
      inForbiddenPatterns = true;
      continue;
    }
    
    if (inForbiddenPatterns) {
      if (trimmed.isEmpty || (!trimmed.startsWith('-') && !trimmed.startsWith('#'))) {
        if (trimmed.isNotEmpty && !trimmed.startsWith('#')) {
          inForbiddenPatterns = false;
        }
        continue;
      }
      
      // Извлекаем паттерн из строки вида "- \"pattern\""
      final patternMatch = RegExp(r'-\s*"([^"]+)"').firstMatch(trimmed);
      if (patternMatch != null) {
        patterns.add(patternMatch.group(1)!);
      } else {
        // Альтернативный формат: - pattern
        final altMatch = RegExp(r'-\s*(.+)$').firstMatch(trimmed);
        if (altMatch != null && !altMatch.group(1)!.startsWith('#')) {
          patterns.add(altMatch.group(1)!.trim());
        }
      }
    }
  }

  if (patterns.isEmpty) {
    stderr.writeln('⚠️  No forbidden patterns found in contract');
  }

  // Генерируем bash скрипт
  final buffer = StringBuffer()
    ..writeln('#!/usr/bin/env bash')
    ..writeln('set -e')
    ..writeln('')
    ..writeln('echo "🔒 WM GUARD (generated from contract)"')
    ..writeln('')
    ..writeln('WM_DIR="lib/features/calculator/presentation"')
    ..writeln('')
    ..writeln('echo "Checking forbidden patterns from contract..."')
    ..writeln('');

  for (final pattern in patterns) {
    // Экранируем специальные символы для bash
    final escapedPattern = pattern
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll(r'$', r'\$')
        .replaceAll('`', r'\`')
        .replaceAll('(', r'\(')
        .replaceAll(')', r'\)');
    
    buffer
      ..writeln('echo "Checking pattern: $escapedPattern"')
      ..writeln(r'PATTERN="' + escapedPattern + r'"')
      ..writeln(r'if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then')
      ..writeln('  echo "❌ Forbidden pattern detected: $escapedPattern"')
      ..writeln('  echo "Found in:"')
      ..writeln(r'  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true')
      ..writeln('  exit 1')
      ..writeln('fi')
      ..writeln('');
  }

  buffer.writeln('echo "✅ WM guard passed"');

  // Записываем сгенерированный скрипт
  final guardFile = File('guards/wm_guard.sh');
  guardFile.writeAsStringSync(buffer.toString());
  
  // Делаем скрипт исполняемым (на Unix-системах)
  if (Platform.isLinux || Platform.isMacOS) {
    Process.runSync('chmod', ['+x', guardFile.path]);
  }

  print('✅ Generated guard script: ${guardFile.path}');
  print('   Found ${patterns.length} forbidden patterns');
}

