#!/usr/bin/env bash
set -e

echo "🔒 WM ↔ ENGINE GUARD (generated from contract)"

WM_DIR="lib/features/calculator/presentation"

echo "Checking forbidden patterns from contract..."

# 1. Запрещён прямой вызов engine.calculate в WM слое
echo "Checking pattern: engine.calculate"
PATTERN="engine\.calculate"
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" | grep -q "$PATTERN"; then
  echo "❌ WM must not call engine.calculate directly"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" || true
  exit 1
fi

# 2. Запрещён calculate() вне execution layer
echo "Checking pattern: .calculate("
PATTERN="\.calculate\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" | grep -v "ExpressionService" | grep -q "$PATTERN"; then
  echo "❌ calculate() forbidden in WM layer"
  echo "All calculations must go through Execution Layer"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "execution/" | grep -v "ExpressionService" || true
  exit 1
fi

echo "✅ WM ↔ ENGINE guard passed"
