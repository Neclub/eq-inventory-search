@echo off
rem Build the latest code, then launch the app for testing.
rem Usage: run_gui.bat           rebuild (only what changed), then start the app
rem        run_gui.bat nobuild   skip the build and start the existing exe
setlocal

set "ROOT=%~dp0"
set "EXE=%ROOT%build\app\EQOfflineInventory.exe"

if /i not "%~1"=="nobuild" (
    call "%ROOT%build.bat" || (
        echo.
        echo Build failed - not starting the app.
        pause
        exit /b 1
    )
)

if not exist "%EXE%" (
    echo %EXE% was not found. Run build.bat first.
    pause
    exit /b 1
)

echo Starting EQ Offline Inventory Search...
start "" "%EXE%"
endlocal
