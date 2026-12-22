@echo off
rem Runs the checks for Chroma Beat: asset import, smoke tests, autoplay and Web export.
rem A step fails on a non-zero exit code, on any "SCRIPT ERROR" / "ERROR:" line in its output,
rem or when its required last line is missing. --quit-after stops Godot if a script error
rem keeps the tests or the autoplay from quitting (smoke tests and autoplay).
setlocal
rem Set GODOT to your Godot 4.7.1 console executable, or edit this default path.
if not defined GODOT set "GODOT=C:\tools\godot\4.7.1\Godot_v4.7.1-stable_win64_console.exe"
cd /d "%~dp0.."
if not exist export\check mkdir export\check
if not exist export\web mkdir export\web
if not exist export\.gdignore type nul > export\.gdignore
echo === import
"%GODOT%" --headless --path . --import > export\check\import.log 2>&1
set "RC=%errorlevel%"
type export\check\import.log
if not "%RC%"=="0" (echo CHECK FAILED: import & exit /b 1)
findstr /C:"SCRIPT ERROR" /C:"ERROR:" export\check\import.log >nul && (echo CHECK FAILED: errors in import output & exit /b 1)
echo === smoke
"%GODOT%" --headless --path . --quit-after 6000 res://tests/smoke.tscn > export\check\smoke.log 2>&1
set "RC=%errorlevel%"
type export\check\smoke.log
if not "%RC%"=="0" (echo CHECK FAILED: smoke & exit /b 1)
findstr /C:"SCRIPT ERROR" /C:"ERROR:" export\check\smoke.log >nul && (echo CHECK FAILED: errors in smoke output & exit /b 1)
findstr /C:"SMOKE TESTS failures=0" export\check\smoke.log >nul || (echo CHECK FAILED: smoke did not finish with failures=0 & exit /b 1)
echo === autotest
"%GODOT%" --headless --path . --fixed-fps 60 --quit-after 40000 -- --autotest > export\check\autotest.log 2>&1
set "RC=%errorlevel%"
type export\check\autotest.log
if not "%RC%"=="0" (echo CHECK FAILED: autotest & exit /b 1)
findstr /C:"SCRIPT ERROR" /C:"ERROR:" export\check\autotest.log >nul && (echo CHECK FAILED: errors in autotest output & exit /b 1)
findstr /C:"AUTOTEST DONE" export\check\autotest.log >nul || (echo CHECK FAILED: autotest did not reach AUTOTEST DONE & exit /b 1)
echo === web export
"%GODOT%" --headless --path . --export-release "Web" export/web/index.html > export\check\web.log 2>&1
set "RC=%errorlevel%"
type export\check\web.log
if not "%RC%"=="0" (echo CHECK FAILED: web export & exit /b 1)
findstr /C:"SCRIPT ERROR" /C:"ERROR:" export\check\web.log >nul && (echo CHECK FAILED: errors in web export output & exit /b 1)
echo CHECK ALL PASSED
