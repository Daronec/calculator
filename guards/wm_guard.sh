#!/usr/bin/env bash
set -e

echo "🔒 WM GUARD (generated from contract)"

WM_DIR="lib/features/calculator/presentation"

echo "Checking forbidden patterns from contract..."

echo "Checking pattern: engine.calculate\("
PATTERN="engine.calculate\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: engine.calculate\("
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

echo "Checking pattern: display.update\("
PATTERN="display.update\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: display.update\("
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

echo "Checking pattern: setState\("
PATTERN="setState\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: setState\("
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

echo "Checking pattern: Navigator.of\("
PATTERN="Navigator.of\("
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: Navigator.of\("
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

echo "Checking pattern: context.read<"
PATTERN="context.read<"
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: context.read<"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

echo "Checking pattern: context.watch<"
PATTERN="context.watch<"
if grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: context.watch<"
  echo "Found in:"
  grep -R "$PATTERN" "$WM_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -v "test/" || true
  exit 1
fi

echo "✅ WM guard passed"
