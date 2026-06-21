@echo off
setlocal enabledelayedexpansion

echo ==================================
echo   BILLETERIE - BUILD PROD (Windows)
echo ==================================

REM ------------------------------------------------------------------
REM  Identifiants de la base de PROD : fournis via variables d'env.
REM  NE JAMAIS coder le mot de passe en dur dans ce fichier.
REM
REM  Avant de lancer ce script, definir :
REM    set DB_URL=jdbc:mysql://<host>:3306/billeterie?useSSL=true^&serverTimezone=UTC
REM    set DB_USER=admin
REM    set DB_PASSWORD=********
REM ------------------------------------------------------------------
if "%DB_URL%"=="" (
    echo ERREUR : variable DB_URL non definie.
    echo Definir DB_URL, DB_USER et DB_PASSWORD avant de lancer ce script.
    pause
    exit /b 1
)
if "%DB_USER%"=="" (
    echo ERREUR : variable DB_USER non definie.
    pause
    exit /b 1
)
if "%DB_PASSWORD%"=="" (
    echo ERREUR : variable DB_PASSWORD non definie.
    pause
    exit /b 1
)

set "PROJECT_DIR=%~dp0"
set "SRC=%PROJECT_DIR%src"
set "BIN=%PROJECT_DIR%bin"
set "DIST=%PROJECT_DIR%dist"
set "BUILD=%PROJECT_DIR%build"
set "JAVAFX=C:\javafx\lib"
set "JMODS=C:\Program Files\Java\jdk-21\jmods"
set "MAIN=billeterie.view.App"
set "APPNAME=Billeterie"

echo.
echo [1/5] Clean build folders...
if exist "%BIN%" rmdir /s /q "%BIN%"
if exist "%DIST%" rmdir /s /q "%DIST%"
if exist "%BUILD%" rmdir /s /q "%BUILD%"
mkdir "%BIN%" >nul 2>&1
mkdir "%DIST%" >nul 2>&1

echo.
echo [2/5] Compile...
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
    exit /b 1
)

echo.
echo [3/5] Copy runtime dependencies (JDBC, ZXing, JavaFX) into dist...
copy /Y "%PROJECT_DIR%lib\*.jar" "%DIST%\" >nul
copy /Y "%JAVAFX%\*.jar" "%DIST%\" >nul

echo.
echo [4/5] Create application JAR...
jar --create ^
 --file "%DIST%\%APPNAME%.jar" ^
 --main-class %MAIN% ^
 -C "%BIN%" .
if errorlevel 1 (
    echo JAR FAILED
    pause
    exit /b 1
)

echo.
echo [5/5] Build distributable installer (jpackage)...
jpackage ^
 --type app-image ^
 --name %APPNAME% ^
 --input "%DIST%" ^
 --main-jar %APPNAME%.jar ^
 --main-class %MAIN% ^
 --dest "%BUILD%" ^
 --module-path "%JAVAFX%;%JMODS%" ^
 --add-modules javafx.controls,javafx.fxml,java.base,java.sql,java.naming,java.desktop ^
 --java-options "-Ddb.url=%DB_URL%" ^
 --java-options "-Ddb.user=%DB_USER%" ^
 --java-options "-Ddb.password=%DB_PASSWORD%"
if errorlevel 1 (
    echo JPACKAGE FAILED
    pause
    exit /b 1
)

echo.
echo ==================================
echo   SUCCESS
echo   App generee : %BUILD%\%APPNAME%
echo ==================================
pause
endlocal
