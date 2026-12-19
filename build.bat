@echo off
rem Configure and build EQ Offline Inventory Search (Release) with Visual Studio 2022.
rem Usage: build.bat            builds the app and tests
rem        build.bat test       builds, then runs the parser tests
setlocal

set "ROOT=%~dp0"
if not defined QT_DIR set "QT_DIR=C:\Qt\6.8.3\msvc2022_64"
set "TOOLS=%ROOT%.tools\venv\Scripts"
set "WIX_TOOLS=%ROOT%.tools\wix"
set "RESULT=0"

rem A double-clicked script runs as "cmd /c"; keep that window open at the end so the output can be read.
set "PAUSE_AT_END="
for %%a in (%cmdcmdline%) do if /i "%%~a"=="/c" set "PAUSE_AT_END=1"

for /f "usebackq delims=" %%i in (`"%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe" -latest -property installationPath`) do set "VSDIR=%%i"
if not defined VSDIR (
    echo Visual Studio 2022 with C++ tools was not found.
    goto :fail
)
call "%VSDIR%\VC\Auxiliary\Build\vcvars64.bat" >nul || goto :fail

if exist "%TOOLS%\cmake.exe" set "PATH=%TOOLS%;%PATH%"

if not exist "%WIX_TOOLS%\wix.exe" (
    where wix >nul 2>nul || (
        echo Installing WiX Toolset v5 into .tools\wix...
        dotnet tool install --tool-path "%WIX_TOOLS%" wix --version 5.0.2 || goto :fail
    )
)
if exist "%WIX_TOOLS%\wix.exe" set "PATH=%WIX_TOOLS%;%PATH%"

rem Configure only once; later builds re-run CMake automatically when CMakeLists.txt changes.
rem Vulkan is an optional Qt feature this app does not use, so skip looking for it.
if not exist "%ROOT%build\build.ninja" (
    cmake -S "%ROOT%." -B "%ROOT%build" -G Ninja -Wno-deprecated -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="%QT_DIR%" -DCMAKE_DISABLE_FIND_PACKAGE_WrapVulkanHeaders=ON || goto :fail
)
cmake --build "%ROOT%build" || goto :fail

if /i "%~1"=="test" (
    ctest --test-dir "%ROOT%build" --output-on-failure || goto :fail
)

echo.
for %%f in ("%ROOT%dist\*-Setup-*.msi") do echo Installer: %%~ff
goto :end

:fail
set "RESULT=1"
echo.
echo BUILD FAILED - see the messages above.

:end
if defined PAUSE_AT_END pause
endlocal & exit /b %RESULT%
