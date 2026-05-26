@echo off
setlocal
:: Ensure JAVA_HOME is set for this session
if not defined JAVA_HOME (
    if exist "C:\Program Files\Java\jdk-26\bin\java.exe" (
        set "JAVA_HOME=C:\Program Files\Java\jdk-26"
    ) else if exist "C:\Program Files\Java\jdk-25.0.3\bin\java.exe" (
        set "JAVA_HOME=C:\Program Files\Java\jdk-25.0.3"
    ) else if exist "C:\Program Files (x86)\Java\jdk-26\bin\java.exe" (
        set "JAVA_HOME=C:\Program Files (x86)\Java\jdk-26"
    ) else (
        for /f "delims=" %%J in ('where java 2^>nul') do (
            if exist "%%~dpJ..\bin\java.exe" set "JAVA_HOME=%%~dpJ.."
        )
    )
)
:: Trim any leading/trailing spaces from JAVA_HOME
setlocal enabledelayedexpansion
set "TMPJAVA=!JAVA_HOME!"
:TRIM_LOOP
if defined TMPJAVA if "!TMPJAVA:~0,1!"==" " set "TMPJAVA=!TMPJAVA:~1!" & goto TRIM_LOOP
if defined TMPJAVA if "!TMPJAVA:~-1!"==" " set "TMPJAVA=!TMPJAVA:~0,-1!" & goto TRIM_LOOP
endlocal & set "JAVA_HOME=%TMPJAVA%"
echo [DEBUG] JAVA_HOME=%JAVA_HOME%
if "%JAVA_HOME%"=="" (
    echo [ERROR] JAVA_HOME is not set. Please install Java or set JAVA_HOME.
    pause
    exit /b 1
)
call mvnw.cmd spring-boot:run
