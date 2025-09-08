@echo off
setlocal EnableDelayedExpansion

::============================================================================
::   IDM Reset Script (Simplified)
::   For organizational environments with restricted Windows Defender
::============================================================================

title IDM Reset Script - Simplified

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

echo.
echo ========================================
echo    IDM Registry Reset - Simplified
echo ========================================
echo.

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
echo Deleting IDM registry keys...

:: Delete entire HKCU DownloadManager key
reg query "HKCU\Software\DownloadManager" >nul 2>&1 && (
    reg delete "HKCU\Software\DownloadManager" /f >nul 2>&1
    if !errorlevel!==0 (
        echo Deleted - HKCU\Software\DownloadManager
    ) else (
        echo Failed - HKCU\Software\DownloadManager
    )
)

:: Delete entire HKU DownloadManager key
reg query "HKU\%_sid%\Software\DownloadManager" >nul 2>&1 && (
    reg delete "HKU\%_sid%\Software\DownloadManager" /f >nul 2>&1
    if !errorlevel!==0 (
        echo Deleted - HKU\%_sid%\Software\DownloadManager
    ) else (
        echo Failed - HKU\%_sid%\Software\DownloadManager
    )
)

:: Delete HKLM Internet Download Manager key
reg query "%HKLM%" >nul 2>&1 && (
    reg delete "%HKLM%" /f >nul 2>&1
    if !errorlevel!==0 (
        echo Deleted - %HKLM%
    ) else (
        echo Failed - %HKLM%
    )
)

echo.
echo Adding registry key...

:: Add AdvIntDriverEnabled2 key
reg add "%HKLM%" /v "AdvIntDriverEnabled2" /t REG_DWORD /d "1" /f >nul 2>&1
if !errorlevel!==0 (
    echo Added - %HKLM%\AdvIntDriverEnabled2
) else (
    echo Failed - %HKLM%\AdvIntDriverEnabled2
)

echo.
echo ========================================
echo    IDM Reset Completed Successfully
echo ========================================
echo.
echo Registry backups saved to:
echo %SystemRoot%\Temp\_Backup_HKCU_CLSID_%_time%.reg
echo %SystemRoot%\Temp\_Backup_HKU-%_sid%_CLSID_%_time%.reg
echo.
echo You can now restart IDM to see the reset effect.
echo.
pause
