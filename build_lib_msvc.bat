@echo off
setlocal

set "ARCH=%~1"
if "%ARCH%"=="" set "ARCH=x86"

if /I "%ARCH%"=="x86" (
  set MACHINE=X86
) else if /I "%ARCH%"=="x64" (
  set MACHINE=X64
) else (
  goto :usage
)

set "OUTDIR=dist\%ARCH%"
set "DEF_FILE=%OUTDIR%\libquickjs.def"

if not exist "%DEF_FILE%" (
  echo %DEF_FILE% not found. Run build_dll_mingw.sh first.
  exit /b 1
)

if not exist "%OUTDIR%" mkdir "%OUTDIR%"

lib.exe /DEF:"%DEF_FILE%" /MACHINE:%MACHINE% /OUT:"%OUTDIR%\libquickjs.lib"
if errorlevel 1 exit /b 1

echo Generated %OUTDIR%\libquickjs.lib
exit /b 0

:usage
echo Usage: build_lib_msvc.bat [x86^|x64]
exit /b 1
