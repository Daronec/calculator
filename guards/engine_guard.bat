@echo off
setlocal enabledelayedexpansion

echo 🔒 ENGINE GUARD

set ENGINE_DIR=lib\features\calculator\domain
set ERROR_FOUND=0

echo Checking forbidden patterns...

REM Проверка на throw (исключая комментарии)
findstr /S /I /R "throw " "%ENGINE_DIR%\*.dart" | findstr /V /R "//.*throw ///.*throw ^\s*// ^\s*\*" >nul 2>&1
if !errorlevel! equ 0 (
  echo ❌ Engine must not throw
  echo Found 'throw' statements in engine code
  findstr /S /I /R "throw " "%ENGINE_DIR%\*.dart" | findstr /V /R "//.*throw ///.*throw ^\s*// ^\s*\*"
  set ERROR_FOUND=1
)

REM Проверка на NaN (исключая комментарии и проверки)
findstr /S /I /R "NaN" "%ENGINE_DIR%\*.dart" | findstr /V /R "//.*NaN ///.*NaN ^\s*// ^\s*\* isNaN isFinite" >nul 2>&1
if !errorlevel! equ 0 (
  echo ❌ NaN detected in engine
  echo Found 'NaN' in engine code (excluding comments and checks)
  findstr /S /I /R "NaN" "%ENGINE_DIR%\*.dart" | findstr /V /R "//.*NaN ///.*NaN ^\s*// ^\s*\* isNaN isFinite"
  set ERROR_FOUND=1
)

REM Проверка на Infinity (исключая комментарии и проверки)
findstr /S /I /R "Infinity" "%ENGINE_DIR%\*.dart" | findstr /V /R "//.*Infinity ///.*Infinity ^\s*// ^\s*\* isInfinite isFinite" >nul 2>&1
if !errorlevel! equ 0 (
  echo ❌ Infinity detected in engine
  echo Found 'Infinity' in engine code (excluding comments and checks)
  findstr /S /I /R "Infinity" "%ENGINE_DIR%\*.dart" | findstr /V /R "//.*Infinity ///.*Infinity ^\s*// ^\s*\* isInfinite isFinite"
  set ERROR_FOUND=1
)

if !ERROR_FOUND! equ 0 (
  echo ✅ Engine guard passed
  exit /b 0
) else (
  exit /b 1
)

