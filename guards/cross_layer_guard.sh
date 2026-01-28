#!/usr/bin/env bash
set -e

echo "🔒 CROSS-LAYER GUARD (generated from contract)"

WM_DIR="lib/features/calculator/presentation"

echo "Checking forbidden patterns from contract..."

# 1. Запрещаем арифметику в WM и UI после engine
echo "Checking for arithmetic operations in WM/UI..."
# Проверяем только в контексте работы с результатами Engine
# Разрешаем арифметику в других контекстах (например, в парсерах)
if grep -R "result\.valueSI\s*[\+\-\*/]" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "result\.valueSI"; then
  echo "❌ Arithmetic operations on engine result forbidden in WM/UI"
  echo "Engine result must be used directly, only unit conversion allowed"
  echo "Found in:"
  grep -R "result\.valueSI\s*[\+\-\*/]" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

# 2. Запрещаем пересчет результата Engine
echo "Checking for result recomputation..."
# Проверяем паттерны, которые могут указывать на пересчет
if grep -R "calculate.*result\|result.*calculate" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "engine\.calculate" | grep -q "calculate"; then
  echo "❌ Result recomputation forbidden"
  echo "Engine result must be used directly, not recomputed"
  echo "Found in:"
  grep -R "calculate.*result\|result.*calculate" "$WM_DIR" --exclude-dir=build | grep -v "//.*" | grep -v "///.*" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "engine\.calculate" || true
  exit 1
fi

echo "✅ Cross-layer guard passed"
