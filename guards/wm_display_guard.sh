#!/usr/bin/env bash
set -e

echo "🔒 WM ↔ DISPLAY GUARD (generated from contract)"

WM_DIR="lib/features/calculator/presentation"

echo "Checking forbidden patterns from contract..."

# 1. Запрещены прямые UI-вызовы (Text, Container и т.д.)
echo "Checking pattern: Text("
PATTERN="Text\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "controller/" | grep -q "$PATTERN"; then
  echo "❌ WM must not render UI directly"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "controller/" || true
  exit 1
fi

# 2. Запрещены прямые вызовы updateMainResult вне DisplayService
echo "Checking pattern: updateMainResult("
PATTERN="updateMainResult\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" | grep -q "$PATTERN"; then
  echo "❌ Display updates must go through DisplayService only"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" || true
  exit 1
fi

# 3. Запрещены прямые вызовы showError вне DisplayService
echo "Checking pattern: showError("
PATTERN="showError\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" | grep -q "$PATTERN"; then
  echo "❌ Error display must go through DisplayService only"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -v "service/" | grep -v "controller/" || true
  exit 1
fi

echo "✅ WM ↔ DISPLAY guard passed"
