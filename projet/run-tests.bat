@echo off
setlocal enabledelayedexpansion

set "PROJECT_DIR=%~dp0"
set "JAVAFX_LIB=C:\javafx\lib"
set "LIB_DIR=%PROJECT_DIR%lib"
set "SRC_DIR=%PROJECT_DIR%src\billeterie"
set "TEST_DIR=%PROJECT_DIR%test\billeterie"
set "BIN_DIR=%PROJECT_DIR%bin-test"
set "CLASSPATH=%LIB_DIR%\*;%LIB_DIR%\test\*"

if exist "%BIN_DIR%" rmdir /s /q "%BIN_DIR%"
mkdir "%BIN_DIR%"

echo ======================
echo Compilation des tests...
echo ======================

set "SOURCES="
for /r "%SRC_DIR%" %%f in (*.java) do call set SOURCES=%%SOURCES%% "%%f"
for /r "%TEST_DIR%" %%f in (*.java) do call set SOURCES=%%SOURCES%% "%%f"

javac --release 21 --module-path "%JAVAFX_LIB%" --add-modules javafx.controls,javafx.fxml -cp "%CLASSPATH%" -d "%BIN_DIR%" %SOURCES%

if errorlevel 1 (
    echo ERREUR COMPILATION TESTS
    pause
    exit /b 1
)

echo ======================
echo Lancement des tests...
echo ======================

java --module-path "%JAVAFX_LIB%" --add-modules javafx.controls,javafx.fxml -cp "%BIN_DIR%;%CLASSPATH%" billeterie.test.TestRunner

if errorlevel 1 (
    echo ECHEC TESTS
    pause
    exit /b 1
)

echo TESTS OK
pause
endlocal
