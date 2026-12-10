@echo off
setlocal
if not defined VCPKG_ROOT (
  echo ERROR: Set VCPKG_ROOT to your bootstrapped vcpkg checkout.
  exit /b 1
)
pushd "%~dp0.."
cmake --preset windows-vs2019
if errorlevel 1 (popd & exit /b 1)
set "PRESET=debug"
if /I "%~1"=="Release" set "PRESET=release"
cmake --build --preset %PRESET%
set "RESULT=%errorlevel%"
popd
exit /b %RESULT%
