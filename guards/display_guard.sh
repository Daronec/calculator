#!/usr/bin/env bash
set -e

echo "🔒 DISPLAY GUARD (generated from contract)"

WM_DIR="lib/features/calculator/presentation"
DOMAIN_DIR="lib/features/calculator/domain"

# Запрещаем строковые значения в main result
echo "Checking: main result must be numeric only"
if grep -R "updateMainResult.*String\|updateMainResult.*material\|updateMainResult.*Material" "$WM_DIR" "$DOMAIN_DIR" --exclude-dir=build | grep -v "//.*updateMainResult" | grep -v "///.*updateMainResult" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "updateMainResult"; then
  echo "❌ Forbidden pattern detected: Main display must be numeric only (no strings, no material)"
  echo "Found in:"
  grep -R "updateMainResult.*String\|updateMainResult.*material\|updateMainResult.*Material" "$WM_DIR" "$DOMAIN_DIR" --exclude-dir=build | grep -v "//.*updateMainResult" | grep -v "///.*updateMainResult" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

# Запрещаем установку материала в state.result.value
echo "Checking: pipe material must not be set to state.result.value"
if grep -R "result\.value\s*=\s*.*material\|result\.value\s*=\s*.*Material\|result\.value\s*=\s*.*pipeMaterial" "$WM_DIR" --exclude-dir=build | grep -v "//.*result.value" | grep -v "///.*result.value" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "result.value"; then
  echo "❌ Forbidden pattern detected: Pipe material must not be set to state.result.value"
  echo "Found in:"
  grep -R "result\.value\s*=\s*.*material\|result\.value\s*=\s*.*Material\|result\.value\s*=\s*.*pipeMaterial" "$WM_DIR" --exclude-dir=build | grep -v "//.*result.value" | grep -v "///.*result.value" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

# Запрещаем setResult с материалом
echo "Checking: setResult must not be called with pipe material"
if grep -R "setResult(.*material\|setResult(.*Material\|setResult(.*pipeMaterial\|setResult(.*currentPipeMaterial" "$WM_DIR" --exclude-dir=build | grep -v "//.*setResult" | grep -v "///.*setResult" | grep -v "^\s*//" | grep -v "^\s*\*" | grep -q "setResult"; then
  echo "❌ Forbidden pattern detected: setResult must not be called with pipe material"
  echo "Found in:"
  grep -R "setResult(.*material\|setResult(.*Material\|setResult(.*pipeMaterial\|setResult(.*currentPipeMaterial" "$WM_DIR" --exclude-dir=build | grep -v "//.*setResult" | grep -v "///.*setResult" | grep -v "^\s*//" | grep -v "^\s*\*" || true
  exit 1
fi

echo "✅ Display guard passed"

