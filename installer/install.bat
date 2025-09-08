@REM Copyright(C) 2024-2025 Advanced Micro Devices, Inc.
@REM SPDX-License-Identifier: MIT

@echo off
setlocal EnableExtensions EnableDelayedExpansion

:: ----------------------------
:: Args & basic validation
:: ----------------------------
set "PYTHON_EXE=%~1"
set "INSTALL_DIR=%~2"

if "%PYTHON_EXE%"=="" (
  echo ERROR: Missing argument 1 (path to python.exe)
  echo Usage: install_gaia.bat "C:\path\to\python.exe" "C:\Users\You\AppData\Local\GAIA"
  exit /b 2
)

if not exist "%PYTHON_EXE%" (
  echo ERROR: Python executable not found: "%PYTHON_EXE%"
  exit /b 2
)

if "%INSTALL_DIR%"=="" (
  echo ERROR: Missing argument 2 (install directory)
  echo Usage: install_gaia.bat "C:\path\to\python.exe" "C:\Users\You\AppData\Local\GAIA"
  exit /b 2
)

:: Remove any surrounding quotes from INSTALL_DIR for safe path building
set "INSTALL_DIR_UNQUOTED=%INSTALL_DIR:"=%"

:: Ensure install dir exists
if not exist "%INSTALL_DIR_UNQUOTED%" mkdir "%INSTALL_DIR_UNQUOTED%"
if not exist "%INSTALL_DIR_UNQUOTED%" (
  echo ERROR: Could not create install directory: "%INSTALL_DIR_UNQUOTED%"
  exit /b 3
)

:: Log file path
set "LOG_FILE=%INSTALL_DIR_UNQUOTED%\gaia_install.log"

echo Install directory: "%INSTALL_DIR_UNQUOTED%"
echo Log file: "%LOG_FILE%"

:: Persist env var for future shells and current process
setx GAIA_INSTALL_DIR "%INSTALL_DIR_UNQUOTED%" >nul
set "GAIA_INSTALL_DIR=%INSTALL_DIR_UNQUOTED%"

:: ----------------------------
:: Log header
:: ----------------------------
> "%LOG_FILE%" (
  echo GAIA Installation Log
  echo Timestamp: %date% %time%
  echo Python: %PYTHON_EXE%
  echo Install Dir: "%INSTALL_DIR_UNQUOTED%"
  echo.
  echo Installing GAIA. Please be patient, this can take 5-10 minutes...
  echo.
)

echo Installing GAIA. Please be patient, this can take 5-10 minutes...

:: ----------------------------
:: Upgrade pip toolchain
:: ----------------------------
echo Updating pip, setuptools, and wheel... >> "%LOG_FILE%"
"%PYTHON_EXE%" -m pip install --upgrade pip setuptools wheel >> "%LOG_FILE%" 2>&1
if %ERRORLEVEL% neq 0 (
  echo ERROR: Failed to update pip, setuptools, or wheel. See log: "%LOG_FILE%"
  echo ERROR: Failed to update pip, setuptools, or wheel >> "%LOG_FILE%"
  exit /b 4
)

:: ----------------------------
:: Resolve GAIA package root
:: Supports either:
::   INSTALL_DIR\pyproject.toml or setup.py
::   INSTALL_DIR\gaia\pyproject.toml or setup.py
:: Falls back to INSTALL_DIR if none found
:: ----------------------------
set "PKG_PATH="

if exist "%INSTALL_DIR_UNQUOTED%\pyproject.toml" set "PKG_PATH=%INSTALL_DIR_UNQUOTED%"
if exist "%INSTALL_DIR_UNQUOTED%\setup.py"        set "PKG_PATH=%INSTALL_DIR_UNQUOTED%"

if not defined PKG_PATH (
  if exist "%INSTALL_DIR_UNQUOTED%\gaia\pyproject.toml" set "PKG_PATH=%INSTALL_DIR_UNQUOTED%\gaia"
)
if not defined PKG_PATH (
  if exist "%INSTALL_DIR_UNQUOTED%\gaia\setup.py" set "PKG_PATH=%INSTALL_DIR_UNQUOTED%\gaia"
)

if not defined PKG_PATH (
  :: Fallback to the provided directory (may still be a valid PEP 517 src)
  set "PKG_PATH=%INSTALL_DIR_UNQUOTED%"
)

echo Resolved GAIA package path: "%PKG_PATH%" >> "%LOG_FILE%"

:: ----------------------------
:: Install GAIA with extras
:: The critical quoting fix is here:
::   "%PKG_PATH%[talk,dev,eval,youtube,audio]"
:: ----------------------------
set "GAIA_REQ=%PKG_PATH%[talk,dev,eval,youtube,audio]"

echo Installing GAIA from "%GAIA_REQ%" ... >> "%LOG_FILE%"
"%PYTHON_EXE%" -m pip install --no-warn-script-location "%GAIA_REQ%" >> "%LOG_FILE%" 2>&1
if %ERRORLEVEL% neq 0 (
  echo ERROR: Installation failed. See log: "%LOG_FILE%"
  echo ERROR: Installation failed >> "%LOG_FILE%"
  exit /b 5
)

echo GAIA package installation successful >> "%LOG_FILE%"
echo Done. GAIA installed successfully.
exit /b 0
