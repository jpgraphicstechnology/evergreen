@echo off
setlocal
set "PREFIX=%~dp0..\build\install"
if not "%~1"=="" set "PREFIX=%~f1"
call "%~dp0build.bat"
if errorlevel 1 exit /b %errorlevel%
call "%~dp0build.bat" Release
if errorlevel 1 exit /b %errorlevel%
pushd "%~dp0.."
cmake --install build/vs2019-x64 --config Debug --prefix "%PREFIX%"
if errorlevel 1 (popd & exit /b 1)
cmake --install build/vs2019-x64 --config Release --prefix "%PREFIX%"
set "RESULT=%errorlevel%"
popd
exit /b %RESULT%

