@echo off
setlocal EnableExtensions
title Adobe Service Purge

set "DIR=%LOCALAPPDATA%\AdobeServicePurge"
set "APP=%DIR%\Adobe_Service_Purge.bat"
set "FLAG=%DIR%\watch.flag"
set "SNAP=%DIR%\snapshot.csv"
set "RUNKEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Run"
if not exist "%DIR%" mkdir "%DIR%"

if /i "%~1"=="/watch" goto watch

mode con: cols=100 lines=40
for /f %%a in ('echo prompt $E^| cmd') do set "ESC=%%a"
set "G=%ESC%[92m"
set "R=%ESC%[91m"
set "Y=%ESC%[93m"
set "M=%ESC%[95m"
set "D=%ESC%[90m"
set "N=%ESC%[0m"

:menu
cls
set "STATE=%R%OFF%N%"
set "TOGGLE=Enable"
set "TARGET=enable"
reg query "%RUNKEY%" /v AdobeServicePurge >nul 2>&1 || goto menu_show
set "STATE=%G%ON%N%"
set "TOGGLE=Disable"
set "TARGET=disable"
:menu_show
echo.
echo %M%---------------- Adobe Service Purge ----------------%N%
echo.
echo   Automation: %STATE%
echo.
echo   [1] Purge now
echo   [2] %TOGGLE% automation
echo   [3] About
echo   [4] Exit
echo.
set "choice="
set /p "choice=Choose an option (1-4): "
if "%choice%"=="1" goto purge
if "%choice%"=="2" goto %TARGET%
if "%choice%"=="3" goto about
if "%choice%"=="4" exit /b
goto menu

:purge
cls
echo %M%---------------- Purge Operation ----------------%N%
echo.
echo %Y%Save your work and close your Adobe apps first.%N%
set "ok="
set /p "ok=Continue? (Y/N): "
if /i not "%ok%"=="Y" goto menu
net session >nul 2>&1 || echo %D%Not running as administrator: some services may fail to close.%N%
echo.
set /a CLOSED=0, SKIPPED=0, FAILED=0
call :purge_safe
call :kill "Adobe Desktop Service.exe"
call :kill "AdobeIPCBroker.exe"
call :kill "CEPHtmlEngine.exe"
call :kill "AdobeUpdateService.exe"
echo.
echo Done.  %G%Closed: %CLOSED%%N%   %D%Not running: %SKIPPED%%N%   %R%Failed: %FAILED%%N%
echo.
pause
goto menu

rem Processes that open apps do not need for licensing or extension panels
:purge_safe
call :kill "Creative Cloud.exe"
call :kill "Creative Cloud Helper.exe"
call :kill "Adobe CEF Helper.exe"
call :kill "CCXProcess.exe"
call :kill "CCLibrary.exe"
call :kill "CoreSync.exe"
call :kill "AdobeNotificationClient.exe"
call :kill "acrotray.exe"
goto :eof

:kill
tasklist /fi "imagename eq %~1" /fo csv /nh 2>nul | find /i "%~1" >nul
if errorlevel 1 goto kill_skip
taskkill /f /im "%~1" >nul 2>&1
if errorlevel 1 goto kill_fail
set /a CLOSED+=1
echo   %G%[CLOSED]%N%       %~1
goto :eof
:kill_skip
set /a SKIPPED+=1
echo   %D%[NOT RUNNING]  %~1%N%
goto :eof
:kill_fail
set /a FAILED+=1
echo   %R%[FAILED]%N%       %~1
goto :eof

:enable
cls
if /i not "%~f0"=="%APP%" copy /y "%~f0" "%APP%" >nul
if not exist "%APP%" goto enable_fail
powershell -NoProfile -Command "$q=[char]34; $a='--headless cmd.exe /d /c '+$q+$q+$env:APP+$q+' /watch'+$q; Set-ItemProperty -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run' -Name AdobeServicePurge -Value ('conhost.exe '+$a) -ErrorAction Stop; Start-Process conhost.exe -ArgumentList $a"
if errorlevel 1 goto enable_fail
echo %G%Automation enabled.%N%
echo It runs in the background and starts with Windows.
echo About 30 seconds after you open an Adobe app, extra background processes are closed.
echo.
pause
goto menu
:enable_fail
echo %R%Could not enable automation.%N%
pause
goto menu

:disable
cls
reg delete "%RUNKEY%" /v AdobeServicePurge /f >nul 2>&1
del "%FLAG%" >nul 2>&1
echo Automation disabled. The background watcher stops within a few seconds.
echo.
pause
goto menu

:about
cls
echo %M%---------------- About ----------------%N%
echo.
echo Adobe Service Purge v1.0
echo Closes unnecessary Adobe background processes to free memory and CPU.
echo.
echo Created by: r1uw
echo GitHub:     https://github.com/r1uw
echo Discord:    r1uw
echo.
pause
goto menu

rem ---------------- Background watcher ----------------
:watch
set "MYID=%random%%random%"
>"%FLAG%" echo %MYID%

:watch_loop
rem Stop if automation was disabled or a newer watcher took over
if not exist "%FLAG%" exit /b
set "CUR="
set /p "CUR=" <"%FLAG%"
if not "%CUR%"=="%MYID%" exit /b

set "NEW="
tasklist /fo csv /nh >"%SNAP%" 2>nul
call :check PS "Photoshop.exe"
call :check AE "AfterFX.exe"
call :check PR "Adobe Premiere Pro.exe"
call :check PR2 "Adobe Premiere.exe"
call :check AI "Illustrator.exe"
call :check ID "InDesign.exe"
call :check ME "Adobe Media Encoder.exe"
call :check LR "Lightroom.exe"
call :check AU "Adobe Audition.exe"
call :check AN "Animate.exe"
call :check AC "Acrobat.exe"

if not defined NEW goto watch_wait
rem Give the app time to finish starting
ping -n 31 127.0.0.1 >nul
if not exist "%FLAG%" exit /b
call :purge_safe >nul

:watch_wait
ping -n 6 127.0.0.1 >nul
goto watch_loop

:check
find /i "%~2" "%SNAP%" >nul
if errorlevel 1 goto check_closed
if not defined SEEN_%1 set "NEW=1"
set "SEEN_%1=1"
goto :eof
:check_closed
set "SEEN_%1="
goto :eof
