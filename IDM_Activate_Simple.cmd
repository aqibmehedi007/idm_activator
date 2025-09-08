@echo off
setlocal EnableDelayedExpansion

::============================================================================
::   IDM Activation Script (Simplified)
::   For organizational environments with restricted Windows Defender
::============================================================================

title IDM Activation Script - Simplified

:: Check admin privileges
>nul 2>&1 fltmc || (
    echo This script requires administrator privileges.
    echo Right-click and select "Run as administrator"
    pause
    exit /b
)

:: Get current user SID
set _sid=
for /f "delims=" %%a in ('powershell.exe "([System.Security.Principal.NTAccount](Get-WmiObject -Class Win32_ComputerSystem).UserName).Translate([System.Security.Principal.SecurityIdentifier]).Value" 2^>nul') do (set _sid=%%a)

:: Determine architecture
for /f "skip=2 tokens=2*" %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v PROCESSOR_ARCHITECTURE') do set arch=%%b
if /i not "%arch%"=="x86" set arch=x64

:: Set registry paths based on architecture
if "%arch%"=="x86" (
    set "CLSID=HKCU\Software\Classes\CLSID"
    set "CLSID2=HKU\%_sid%\Software\Classes\CLSID"
    set "HKLM=HKLM\Software\Internet Download Manager"
) else (
    set "CLSID=HKCU\Software\Classes\Wow6432Node\CLSID"
    set "CLSID2=HKU\%_sid%\Software\Classes\Wow6432Node\CLSID"
    set "HKLM=HKLM\SOFTWARE\Wow6432Node\Internet Download Manager"
)

:: Find IDM installation path
for /f "tokens=2*" %%a in ('reg query "HKU\%_sid%\Software\DownloadManager" /v ExePath 2^>nul') do call set "IDMan=%%b"

if not exist "%IDMan%" (
    if %arch%==x64 set "IDMan=%ProgramFiles(x86)%\Internet Download Manager\IDMan.exe"
    if %arch%==x86 set "IDMan=%ProgramFiles%\Internet Download Manager\IDMan.exe"
)

echo.
echo ========================================
echo    IDM Activation Script - Simplified
echo ========================================
echo.

:: Check if IDM is installed
if not exist "%IDMan%" (
    echo IDM [Internet Download Manager] is not installed.
    echo You can download it from https://www.internetdownloadmanager.com/download.html
    pause
    exit /b
)

:: Kill IDM process if running
tasklist /fi "imagename eq idman.exe" | findstr /i "idman.exe" >nul && (
    echo Stopping IDM process...
    taskkill /f /im idman.exe
)

:: Create backup timestamp
set _time=
for /f %%a in ('powershell.exe "(Get-Date).ToString('yyyyMMdd-HHmmssfff')"') do set _time=%%a

echo Creating registry backup...
reg export %CLSID% "%SystemRoot%\Temp\_Backup_HKCU_CLSID_%_time%.reg" >nul 2>&1
reg export %CLSID2% "%SystemRoot%\Temp\_Backup_HKU-%_sid%_CLSID_%_time%.reg" >nul 2>&1

echo.
echo Deleting existing IDM registry keys...

:: Delete existing registration data
reg query "HKCU\Software\DownloadManager" >nul 2>&1 && (
    reg delete "HKCU\Software\DownloadManager" /f >nul 2>&1
    if !errorlevel!==0 (
        echo Deleted - HKCU\Software\DownloadManager
    ) else (
        echo Failed - HKCU\Software\DownloadManager
    )
)

reg query "HKU\%_sid%\Software\DownloadManager" >nul 2>&1 && (
    reg delete "HKU\%_sid%\Software\DownloadManager" /f >nul 2>&1
    if !errorlevel!==0 (
        echo Deleted - HKU\%_sid%\Software\DownloadManager
    ) else (
        echo Failed - HKU\%_sid%\Software\DownloadManager
    )
)

echo.
echo Adding registration details...

:: Generate random registration data
set /a fname = %random% %% 9999 + 1000
set /a lname = %random% %% 9999 + 1000
set email=%fname%.%lname%@tonec.com

:: Generate fake serial key
for /f "delims=" %%a in ('powershell.exe "$key = -join ((Get-Random -Count 20 -InputObject ([char[]]('ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'))));$key = ($key.Substring(0,5) + '-' + $key.Substring(5,5) + '-' + $key.Substring(10,5) + '-' + $key.Substring(15,5) + $key.Substring(20));Write-Output $key" 2^>nul') do (set key=%%a)

:: Add registration keys to HKCU
reg add "HKCU\SOFTWARE\DownloadManager" /v FName /t REG_SZ /d "%fname%" /f >nul 2>&1
reg add "HKCU\SOFTWARE\DownloadManager" /v LName /t REG_SZ /d "%lname%" /f >nul 2>&1
reg add "HKCU\SOFTWARE\DownloadManager" /v Email /t REG_SZ /d "%email%" /f >nul 2>&1
reg add "HKCU\SOFTWARE\DownloadManager" /v Serial /t REG_SZ /d "%key%" /f >nul 2>&1

:: Add registration keys to HKU
reg add "HKU\%_sid%\SOFTWARE\DownloadManager" /v FName /t REG_SZ /d "%fname%" /f >nul 2>&1
reg add "HKU\%_sid%\SOFTWARE\DownloadManager" /v LName /t REG_SZ /d "%lname%" /f >nul 2>&1
reg add "HKU\%_sid%\SOFTWARE\DownloadManager" /v Email /t REG_SZ /d "%email%" /f >nul 2>&1
reg add "HKU\%_sid%\SOFTWARE\DownloadManager" /v Serial /t REG_SZ /d "%key%" /f >nul 2>&1

echo Registration details added:
echo Name: %fname% %lname%
echo Email: %email%
echo Serial: %key%

echo.
echo Adding AdvIntDriverEnabled2 key...

:: Add AdvIntDriverEnabled2 key
reg add "%HKLM%" /v "AdvIntDriverEnabled2" /t REG_DWORD /d "1" /f >nul 2>&1
if !errorlevel!==0 (
    echo Added - %HKLM%\AdvIntDriverEnabled2
) else (
    echo Failed - %HKLM%\AdvIntDriverEnabled2
)

echo.
echo Triggering downloads to create registry keys...

:: Create temp directory if it doesn't exist
if not exist "%SystemRoot%\Temp" md "%SystemRoot%\Temp"

:: Download files to trigger IDM registry creation
set "file=%SystemRoot%\Temp\temp.png"
set _fileexist=

:: Download 1
if exist "%file%" del /f /q "%file%"
start "" /B "%IDMan%" /n /d "https://www.internetdownloadmanager.com/images/idm_box_min.png" /p "%SystemRoot%\Temp" /f temp.png

:: Wait for download
set /a attempt=0
:check_file1
timeout /t 1 >nul
set /a attempt+=1
if exist "%file%" set _fileexist=1&goto download2
if %attempt% GEQ 10 goto download2
goto check_file1

:download2
:: Download 2
if exist "%file%" del /f /q "%file%"
start "" /B "%IDMan%" /n /d "https://www.internetdownloadmanager.com/register/IDMlib/images/idman_logos.png" /p "%SystemRoot%\Temp" /f temp.png

:: Wait for download
set /a attempt=0
:check_file2
timeout /t 1 >nul
set /a attempt+=1
if exist "%file%" set _fileexist=1&goto download3
if %attempt% GEQ 10 goto download3
goto check_file2

:download3
:: Download 3
if exist "%file%" del /f /q "%file%"
start "" /B "%IDMan%" /n /d "https://www.internetdownloadmanager.com/pictures/idm_about.png" /p "%SystemRoot%\Temp" /f temp.png

:: Wait for download
set /a attempt=0
:check_file3
timeout /t 1 >nul
set /a attempt+=1
if exist "%file%" set _fileexist=1&goto cleanup
if %attempt% GEQ 10 goto cleanup
goto check_file3

:cleanup
:: Cleanup
timeout /t 3 >nul
tasklist /fi "imagename eq idman.exe" | findstr /i "idman.exe" >nul && taskkill /f /im idman.exe
if exist "%file%" del /f /q "%file%"

echo.
echo ========================================
echo    IDM Activation Completed
echo ========================================
echo.
echo Registry backups saved to:
echo %SystemRoot%\Temp\_Backup_HKCU_CLSID_%_time%.reg
echo %SystemRoot%\Temp\_Backup_HKU-%_sid%_CLSID_%_time%.reg
echo.
echo Registration Details:
echo Name: %fname% %lname%
echo Email: %email%
echo Serial: %key%
echo.
echo You can now restart IDM to see the activation.
echo If fake serial screen appears, the activation may not work
echo and you should use the Freeze Trial option instead.
echo.
pause
