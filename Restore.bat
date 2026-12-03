@echo off
setlocal
chcp 65001 >nul <nul
set "SCRIPT_DIR=%~dp0"
cd /d "%TEMP%"

set "HAS_CHECK="
set "HAS_NOWAIT="
set "HAS_AUTO="
set "HAS_NOLAUNCH="
set "HAS_QUIET="
:PARSE_ARGS
if "%~1"=="" goto :ARGS_DONE
if /i "%~1"=="--check" set "HAS_CHECK=1"
if /i "%~1"=="--no-wait" set "HAS_NOWAIT=1"
if /i "%~1"=="--auto" set "HAS_AUTO=1"
if /i "%~1"=="--no-launch" set "HAS_NOLAUNCH=1"
if /i "%~1"=="--quiet" set "HAS_QUIET=1"
shift
goto :PARSE_ARGS

:ARGS_DONE
set "EXTRA_FLAGS=--restore"
if not defined HAS_NOLAUNCH set "EXTRA_FLAGS=%EXTRA_FLAGS% --launch"

set "TMP_ENGINE=%TEMP%\ag_restore_engine_%RANDOM%_%RANDOM%.js"
copy /y "%SCRIPT_DIR%localization_engine.js" "%TMP_ENGINE%" >nul 2>nul
if errorlevel 1 (
    set "TMP_ENGINE=%SCRIPT_DIR%localization_engine.js"
)

set "ANTIGRAVITY_EXE=%LOCALAPPDATA%\Programs\antigravity\Antigravity.exe"
if not exist "%ANTIGRAVITY_EXE%" set "ANTIGRAVITY_EXE=%ProgramFiles%\Antigravity\Antigravity.exe"
if not exist "%ANTIGRAVITY_EXE%" set "ANTIGRAVITY_EXE=%ProgramFiles(x86)%\Antigravity\Antigravity.exe"
if not exist "%ANTIGRAVITY_EXE%" goto :TRY_NODE

set "ELECTRON_RUN_AS_NODE=1"
(
    "%ANTIGRAVITY_EXE%" "%TMP_ENGINE%" %EXTRA_FLAGS% %*
    if errorlevel 1 (
        if /i not "%TMP_ENGINE%"=="%SCRIPT_DIR%localization_engine.js" del /f /q "%TMP_ENGINE%" >nul 2>nul
        if not defined HAS_CHECK if not defined HAS_NOWAIT if not defined HAS_AUTO if not defined HAS_QUIET pause
        exit /b 1
    )
    if /i not "%TMP_ENGINE%"=="%SCRIPT_DIR%localization_engine.js" del /f /q "%TMP_ENGINE%" >nul 2>nul
    exit 0
)

:TRY_NODE
if exist "%ProgramFiles%\nodejs\node.exe" set "PATH=%ProgramFiles%\nodejs;%PATH%"
if exist "%ProgramFiles(x86)%\nodejs\node.exe" set "PATH=%ProgramFiles(x86)%\nodejs;%PATH%"
if exist "%LOCALAPPDATA%\Programs\nodejs\node.exe" set "PATH=%LOCALAPPDATA%\Programs\nodejs;%PATH%"

where node >nul 2>nul
if %errorlevel% neq 0 goto :NO_RUNTIME
(
    call node "%TMP_ENGINE%" %EXTRA_FLAGS% %*
    if errorlevel 1 (
        if /i not "%TMP_ENGINE%"=="%SCRIPT_DIR%localization_engine.js" del /f /q "%TMP_ENGINE%" >nul 2>nul
        if not defined HAS_CHECK if not defined HAS_NOWAIT if not defined HAS_AUTO if not defined HAS_QUIET pause
        exit /b 1
    )
    if /i not "%TMP_ENGINE%"=="%SCRIPT_DIR%localization_engine.js" del /f /q "%TMP_ENGINE%" >nul 2>nul
    exit 0
)

:NO_RUNTIME
echo [ERROR] Antigravity or Node.js runtime not found.
echo Default path: %LOCALAPPDATA%\Programs\antigravity\Antigravity.exe
if /i not "%TMP_ENGINE%"=="%SCRIPT_DIR%localization_engine.js" del /f /q "%TMP_ENGINE%" >nul 2>nul
if not defined HAS_NOWAIT if not defined HAS_AUTO if not defined HAS_QUIET pause
exit /b 1
