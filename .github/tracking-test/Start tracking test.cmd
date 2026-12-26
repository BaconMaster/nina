@echo off
setlocal
rem Starts the tracking reminder test copy. It keeps its data in %LOCALAPPDATA%\NINA-TrackingTest
rem and only reads from the installed N.I.N.A.'s folder.
set "SOURCE=%LOCALAPPDATA%\NINA\Profiles"
set "TARGET=%LOCALAPPDATA%\NINA-TrackingTest\Profiles"
set "PROFILENAME=Simulator (no real equipment)"
set "ID="

tasklist /fi "imagename eq NINA.exe" | find /i "NINA.exe" >nul
if not errorlevel 1 (
    echo N.I.N.A. is already running. Close it first, then start this again.
    pause
    exit /b 1
)

if not exist "%TARGET%" mkdir "%TARGET%"
for /f "delims=" %%F in ('findstr /m /c:"%PROFILENAME%" "%SOURCE%\*.profile" 2^>nul') do (
    set "ID=%%~nF"
    if not exist "%TARGET%\%%~nxF" (
        rem Copy the profile and point its data folders at the test copy's own ones
        powershell -NoProfile -Command "$t = [IO.File]::ReadAllText('%%F'); $t = $t -replace '(\\AppData\\Local\\NINA|\\N\.I\.N\.A)(?=[\\<])', '$1-TrackingTest'; [IO.File]::WriteAllText('%TARGET%\%%~nxF', $t)"
    )
)

if not defined ID (
    echo The profile "%PROFILENAME%" was not found, so N.I.N.A. starts with an empty one.
    timeout /t 5 >nul
    start "" "%~dp0NINA\NINA.exe"
    exit /b 0
)

start "" "%~dp0NINA\NINA.exe" --profileid %ID%
