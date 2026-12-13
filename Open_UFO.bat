@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title UFO CLIPPING LAB - Universal
color 0D
cls
echo.
echo  ============================================================
echo                    UFO CLIPPING LAB
echo                 UNIVERSAL CLIP FACTORY
echo  ============================================================
echo.

set "INTERNAL=%~dp0UFO Core"
if not exist "%INTERNAL%\iniciar.py" goto MISSING
set "MOTOR=%INTERNAL%\.motor"
set "PYTHON="

rem Prefer the portable Python version downloaded by UFO.
if exist "%MOTOR%\python\python.exe" set "PYTHON=%MOTOR%\python\python.exe"

rem If it is unavailable, try the Windows py launcher.
if not defined PYTHON (
  where py >nul 2>nul
  if not errorlevel 1 (
    py -3 -c "import sys; raise SystemExit(0 if (3,11) <= sys.version_info[:2] < (3,16) else 1)" >nul 2>nul
    if not errorlevel 1 set "PYTHON=py -3"
  )
)

rem Last attempt: the python command.
if not defined PYTHON (
  where python >nul 2>nul
  if not errorlevel 1 (
    python -c "import sys; raise SystemExit(0 if (3,11) <= sys.version_info[:2] < (3,16) else 1)" >nul 2>nul
    if not errorlevel 1 set "PYTHON=python"
  )
)

rem If Python is missing, download a verified portable copy.
if not defined PYTHON (
  echo   Setting up Python for the first time. This may take a few minutes.
  echo.
  powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Setup_Python_UFO.ps1" -Motor "%MOTOR%"
  if errorlevel 1 goto PYERROR
  if exist "%MOTOR%\python\python.exe" set "PYTHON=%MOTOR%\python\python.exe"
)

if not defined PYTHON goto PYERROR

cd /d "%INTERNAL%"
set "PATH=%MOTOR%\ffmpeg;%PATH%"
echo.
echo   Starting UFO Clipping Lab...
echo.
%PYTHON% iniciar.py %*
set "RESULTADO=%ERRORLEVEL%"
echo.
if not "%RESULTADO%"=="0" (
  echo   UFO closed with an error. Check the messages above.
) else (
  echo   UFO Clipping Lab has closed.
)
echo.
pause
exit /b %RESULTADO%

:MISSING
echo.
echo   Cannot find the "UFO Core" folder.
echo   Extract the entire ZIP and keep this BAT next to that folder.
echo.
pause
exit /b 1

:PYERROR
echo.
echo   Python could not be set up automatically.
echo   Check your internet connection and run Open_UFO.bat again.
echo.
pause
exit /b 1
