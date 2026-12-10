@echo off
setlocal
call "%~dp0format.bat"
if errorlevel 1 exit /b %errorlevel%
call "%~dp0build.bat" %1
if errorlevel 1 exit /b %errorlevel%
call "%~dp0shaders.bat"
if errorlevel 1 exit /b %errorlevel%
exit /b 0
