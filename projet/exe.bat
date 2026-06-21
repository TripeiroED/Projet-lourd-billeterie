@echo off
setlocal enabledelayedexpansion

echo ==================================
echo   BILLETERIE V2 - BUILD PRO SAFE
echo ==================================

set "PROJECT_DIR=%~dp0"
set "SRC=%PROJECT_DIR%src"
set "BIN=%PROJECT_DIR%bin"
set "DIST=%PROJECT_DIR%dist"
set "RUNTIME=C:\billeterie-runtime-build-%RANDOM%"
set "JAVAFX=C:\javafx\lib"
set "MAIN=billeterie.view.App"
set "OUTAPP=%PROJECT_DIR%Billeterie_v2"

echo.
echo [1/9] Kill Java processes...
taskkill /F /T /IM java.exe >nul 2>&1
taskkill /F /T /IM javaw.exe >nul 2>&1

timeout /t 2 >nul

echo.
echo [2/9] Clean build folders...
if exist "%BIN%" rmdir /s /q "%BIN%"
if exist "%DIST%" rmdir /s /q "%DIST%"

echo.
echo [3/9] Force delete old app output...
if exist "%OUTAPP%" (
    attrib -r -h -s "%OUTAPP%" /S /D >nul 2>&1
    rmdir /s /q "%OUTAPP%" >nul 2>&1
)

mkdir "%BIN%" >nul 2>&1
mkdir "%DIST%" >nul 2>&1

echo.
echo [4/9] Compile...
javac --release 21 ^
 --module-path "%JAVAFX%" ^
 --add-modules javafx.controls,javafx.fxml ^
 -d "%BIN%" ^
 -cp "lib/*" ^
 %SRC%\billeterie\model\*.java ^
 %SRC%\billeterie\controller\*.java ^
 %SRC%\billeterie\utils\*.java ^
 %SRC%\billeterie\view\*.java

if errorlevel 1 (
    echo COMPILATION FAILED
    pause
    exit /b
)

echo.
echo [5/9] Create JAR...
jar --create ^
 --file "%DIST%\Billeterie.jar" ^
 --main-class %MAIN% ^
 -C "%BIN%" .

echo.
echo [6/9] Build runtime (jlink)...

if exist "%RUNTIME%" rmdir /s /q "%RUNTIME%"

jlink ^
 --module-path "C:\Program Files\Java\jdk-21\jmods" ^
 --add-modules java.base,java.sql,java.naming,java.desktop ^
 --output "%RUNTIME%" ^
 --strip-debug ^
 --compress=2 ^
 --no-header-files ^
 --no-man-pages

echo.
echo [7/9] Build app-image...

jpackage ^
 --type app-image ^
 --name Billeterie_v2 ^
 --input dist ^
 --main-jar Billeterie.jar ^
 --main-class billeterie.view.App ^
 --dest build ^
 --module-path "C:\javafx\lib;C:\Program Files\Java\jdk-21\jmods" ^
 --add-modules javafx.controls,javafx.fxml,java.base,java.sql ^
 --java-options "-Ddb.url=jdbc:mysql://billeterie-db.cghguuuwmyh7.us-east-1.rds.amazonaws.com:3306/billeterie" ^
 --java-options "-Ddb.user=admin" ^
 --java-options "-Ddb.password=EnzoTripeiro78!"

if errorlevel 1 (
    echo JPACKAGE FAILED
    pause
    exit /b
)

echo.
echo [8/9] SUCCESS
echo APP GENERATED : %OUTAPP%

pause