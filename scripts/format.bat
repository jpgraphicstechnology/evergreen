@echo off
setlocal
where clang-format >nul 2>nul
if errorlevel 1 (
  echo ERROR: clang-format was not found on PATH.
  exit /b 1
)
pushd "%~dp0.."
for %%d in (src include) do if exist "%%d" (
  for /R "%%d" %%f in (*.cpp *.hpp *.h) do (
    clang-format -i "%%f"
    if errorlevel 1 (popd & exit /b 1)
  )
)
popd
exit /b 0
