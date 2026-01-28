import 'dart:io';

/// Генератор guard-скрипта из контракта
/// 
/// Этот скрипт генерирует guards/engine_guard.sh из contracts/calculator_engine.yaml
/// 
/// Использование:
/// ```bash
/// dart tools/generate_engine_guard.dart
/// ```
void main() {
  final contractFile = File('contracts/calculator_engine.yaml');
  
  if (!contractFile.existsSync()) {
    stderr.writeln('❌ Contract file not found: ${contractFile.path}');
    exit(1);
  }

  final yamlContent = contractFile.readAsStringSync();
  
  // Простой парсер YAML (без внешних зависимостей)
  // Ищем forbidden_patterns в YAML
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
      if (trimmed.isEmpty || !trimmed.startsWith('-')) {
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
        if (altMatch != null) {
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
    ..writeln('echo "🔒 ENGINE GUARD (generated from contract)"')
    ..writeln('')
    ..writeln('ENGINE_DIR="lib/features/calculator/domain"')
    ..writeln('')
    ..writeln('echo "Checking forbidden patterns from contract..."')
    ..writeln('');

  for (final pattern in patterns) {
    // Экранируем специальные символы для bash
    final escapedPattern = pattern
        .replaceAll(r'\', r'\\')
        .replaceAll('"', r'\"')
        .replaceAll(r'$', r'\$')
        .replaceAll('`', r'\`');
    
    buffer
      ..writeln('echo "Checking pattern: $escapedPattern"')
      ..writeln(r'PATTERN="' + escapedPattern + r'"')
      ..writeln(r'if grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "$PATTERN"; then')
      ..writeln('  echo "❌ Forbidden pattern detected: $escapedPattern"')
      ..writeln('  echo "Found in:"')
      ..writeln(r'  grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" || true')
      ..writeln('  exit 1')
      ..writeln('fi')
      ..writeln('');
  }

  buffer.writeln('echo "✅ Engine guard passed"');

  // Записываем сгенерированный скрипт
  final guardFile = File('guards/engine_guard.sh');
  guardFile.writeAsStringSync(buffer.toString());
  
  // Делаем скрипт исполняемым (на Unix-системах)
  if (Platform.isLinux || Platform.isMacOS) {
    Process.runSync('chmod', ['+x', guardFile.path]);
  }

  print('✅ Generated guard script: ${guardFile.path}');
  print('   Found ${patterns.length} forbidden patterns');
}

