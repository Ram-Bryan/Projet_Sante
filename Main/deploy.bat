@echo off
setlocal enabledelayedexpansion

REM ============================================
REM Build Script for Spring MVC Test Application
REM ============================================

set APP_NAME=SpringMVCTestASDSDSD22

set SRC_DIR=src\main\java
set RESOURCES_DIR=src\main\resources
set WEB_DIR=src\main\webapp

set BUILD_DIR=build
set PROJECT_LIB=lib

set TOMCAT_LIB=E:\Dossier_Bryan\ITU\tools\tomcat\lib
set TOMCAT_WEBAPPS=E:\Dossier_Bryan\ITU\tools\tomcat\webapps

set JDBC=E:\Dossier_Bryan\ITU\tools\mysql.jar

REM ============================================
REM Java
REM ============================================

set JAVA_HOME=C:\Program Files\Java\jdk-23
set PATH=%JAVA_HOME%\bin;%SystemRoot%\System32;%SystemRoot%;%SystemRoot%\System32\Wbem;%PATH%

echo.
echo ============================================
echo Building %APP_NAME%
echo ============================================
echo.

REM ============================================
REM Check required commands
REM ============================================

where java
if errorlevel 1 (
    echo ERROR: java not found.
    exit /b 1
)

where javac
if errorlevel 1 (
    echo ERROR: javac not found.
    exit /b 1
)

where jar
if errorlevel 1 (
    echo ERROR: jar not found.
    exit /b 1
)

REM ============================================
REM Clean build directory
REM ============================================

echo Cleaning build directory...

if exist "%BUILD_DIR%" (
    rmdir /s /q "%BUILD_DIR%"
)

mkdir "%BUILD_DIR%"
mkdir "%BUILD_DIR%\WEB-INF"
mkdir "%BUILD_DIR%\WEB-INF\classes"
mkdir "%BUILD_DIR%\WEB-INF\lib"
mkdir "%BUILD_DIR%\WEB-INF\views"

REM ============================================
REM Find Java source files
REM ============================================

echo.
echo Finding Java source files...

dir /b /s "%SRC_DIR%\*.java" > sources.txt

if not exist sources.txt (
    echo ERROR: No Java source files found.
    exit /b 1
)

REM ============================================
REM Build classpath
REM ============================================

echo Building classpath...

set CLASSPATH=%TOMCAT_LIB%\servlet-api.jar

REM Add JDBC
if exist "%JDBC%" (
    set CLASSPATH=!CLASSPATH!;"%JDBC%"
)

REM Add all Tomcat JARs
for %%f in ("%TOMCAT_LIB%\*.jar") do (
    set CLASSPATH=!CLASSPATH!;"%%f"
)

REM Add project JARs
if exist "%PROJECT_LIB%\*.jar" (
    for %%f in ("%PROJECT_LIB%\*.jar") do (
        set CLASSPATH=!CLASSPATH!;"%%f"
    )
)

REM ============================================
REM Compile Java
REM ============================================

echo.
echo Compiling Java files...

javac -parameters -cp "!CLASSPATH!" -d "%BUILD_DIR%\WEB-INF\classes" @sources.txt

if errorlevel 1 (
    echo.
    echo ============================================
    echo Compilation FAILED!
    echo ============================================
    del sources.txt
    pause
    exit /b 1
)

echo Compilation successful.

del sources.txt

REM ============================================
REM Copy resources
REM ============================================

echo.
echo Copying resources...

if exist "%RESOURCES_DIR%" (

    "%SystemRoot%\System32\xcopy.exe" /E /I /Y "%RESOURCES_DIR%\*" "%BUILD_DIR%\WEB-INF\classes\"

    if errorlevel 1 (
        echo ERROR: Failed to copy resources.
        pause
        exit /b 1
    )

) else (

    echo WARNING: No resources directory found.

)

REM ============================================
REM Verify application.xml
REM ============================================

if exist "%BUILD_DIR%\WEB-INF\classes\application.xml" (

    echo application.xml successfully copied.

) else (

    echo ERROR: application.xml was NOT copied!
    pause
    exit /b 1

)

REM ============================================
REM Copy web files
REM ============================================

echo.
echo Copying web files...

if exist "%WEB_DIR%" (

    "%SystemRoot%\System32\xcopy.exe" /E /I /Y "%WEB_DIR%\*" "%BUILD_DIR%\"

    if errorlevel 1 (
        echo ERROR: Failed to copy web files.
        pause
        exit /b 1
    )

) else (

    echo ERROR: Web directory not found:
    echo %WEB_DIR%
    pause
    exit /b 1

)

REM ============================================
REM Verify web.xml
REM ============================================

if exist "%BUILD_DIR%\WEB-INF\web.xml" (

    echo web.xml successfully copied.

) else (

    echo ERROR: web.xml was NOT copied!
    pause
    exit /b 1

)

REM ============================================
REM Move/copy JSP views into WEB-INF/views
REM ============================================

echo.
echo Checking JSP views...

if exist "%WEB_DIR%\WEB-INF\views" (

    echo JSP views found.

) else (

    echo WARNING: No WEB-INF\views directory found.

)

REM ============================================
REM Copy JARs into WEB-INF/lib
REM ============================================

echo.
echo Copying JAR files to WEB-INF/lib...

REM JDBC
if exist "%JDBC%" (
    copy /Y "%JDBC%" "%BUILD_DIR%\WEB-INF\lib\" >nul
)

REM Project JARs
if exist "%PROJECT_LIB%\*.jar" (

    for %%f in ("%PROJECT_LIB%\*.jar") do (
        copy /Y "%%f" "%BUILD_DIR%\WEB-INF\lib\" >nul
    )

)

REM ============================================
REM Count JARs
REM ============================================

echo.
echo JAR files in WEB-INF/lib:

dir /b "%BUILD_DIR%\WEB-INF\lib\*.jar"

REM ============================================
REM Create WAR
REM ============================================

echo.
echo Creating WAR file...

if exist "%BUILD_DIR%\%APP_NAME%.war" (
    del /q "%BUILD_DIR%\%APP_NAME%.war"
)

cd /d "%BUILD_DIR%"

jar -cvf "%APP_NAME%.war" *

if errorlevel 1 (
    cd /d ..
    echo.
    echo ERROR: WAR creation failed!
    pause
    exit /b 1
)

cd /d ..

echo.
echo WAR created successfully.

REM ============================================
REM Verify WAR contents
REM ============================================

echo.
echo ============================================
echo Verifying WAR contents
echo ============================================

jar tf "%BUILD_DIR%\%APP_NAME%.war" > war_contents.txt

findstr /C:"WEB-INF/web.xml" war_contents.txt >nul

if errorlevel 1 (
    echo ERROR: WEB-INF/web.xml is missing from WAR!
    del war_contents.txt
    pause
    exit /b 1
) else (
    echo OK: WEB-INF/web.xml found in WAR.
)

findstr /C:"WEB-INF/classes/application.xml" war_contents.txt >nul

if errorlevel 1 (
    echo ERROR: WEB-INF/classes/application.xml is missing from WAR!
    del war_contents.txt
    pause
    exit /b 1
) else (
    echo OK: WEB-INF/classes/application.xml found in WAR.
)

del war_contents.txt

REM ============================================
REM Deploy WAR to Tomcat
REM ============================================

echo.
echo Deploying WAR to Tomcat...

copy /Y "%BUILD_DIR%\%APP_NAME%.war" "%TOMCAT_WEBAPPS%\" >nul

if errorlevel 1 (
    echo ERROR: Failed to copy WAR to Tomcat.
    pause
    exit /b 1
)

echo WAR deployed successfully.

REM ============================================
REM Restart Tomcat
REM ============================================

echo.
echo ============================================
echo Restarting Tomcat
echo ============================================

cd /d "E:\Dossier_Bryan\ITU\tools\tomcat\bin"

call shutdown.bat

"%SystemRoot%\System32\timeout.exe" /t 5 /nobreak >nul

call startup.bat

REM ============================================
REM Done
REM ============================================

echo.
echo ============================================
echo Deployment complete!
echo ============================================
echo.
echo Application:
echo http://localhost:8080/%APP_NAME%/
echo.
echo WAR:
echo %TOMCAT_WEBAPPS%\%APP_NAME%.war
echo.
echo ============================================

pause