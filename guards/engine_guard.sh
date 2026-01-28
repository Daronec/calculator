#!/usr/bin/env bash
set -e

echo "🔒 ENGINE GUARD (generated from contract)"

ENGINE_DIR="lib/features/calculator/domain"

echo "Checking forbidden patterns from contract..."

echo "Checking pattern: throw "
PATTERN="throw "
if grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: throw "
  echo "Found in:"
  grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

echo "Checking pattern: Exception("
PATTERN="Exception("
if grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: Exception("
  echo "Found in:"
  grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

echo "Checking pattern: NaN"
PATTERN="NaN"
if grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: NaN"
  echo "Found in:"
  grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

echo "Checking pattern: Infinity"
PATTERN="Infinity"
if grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "$PATTERN"; then
  echo "❌ Forbidden pattern detected: Infinity"
  echo "Found in:"
  grep -R "$PATTERN" "$ENGINE_DIR" --exclude-dir=build | grep -v "//.*$PATTERN" | grep -v "///.*$PATTERN" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

echo "✅ Engine guard passed"
