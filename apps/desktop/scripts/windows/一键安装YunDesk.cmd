@echo off
rem YunDesk one-click installer for Windows.
rem Put this file in the same folder as yundesk-win-*.exe and double-click it.
rem It works around the NSIS error "Error writing temporary file" by giving the
rem installer a fresh, writable TEMP folder, and it requests admin rights itself.
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul

rem ---- 1. Re-launch as administrator if needed ----
net session >nul 2>&1
if errorlevel 1 (
    echo 正在请求管理员权限……
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"

rem ---- 2. Find the newest installer next to this script ----
set "INSTALLER="
for /f "delims=" %%F in ('dir /b /o:d "%~dp0yundesk-win-*.exe" 2^>nul') do set "INSTALLER=%~dp0%%F"
if not defined INSTALLER (
    echo [错误] 没在这个文件夹里找到 yundesk-win-*.exe 安装包。
    echo        请把本脚本和安装包放在同一个文件夹，再双击运行。
    goto :fail
)
echo 安装包：!INSTALLER!

rem Remove the "downloaded from the internet" mark so Windows does not block it.
powershell -NoProfile -ExecutionPolicy Bypass -Command "Unblock-File -LiteralPath '!INSTALLER!'" >nul 2>&1

rem ---- 3. Prepare a writable temp folder ----
set "YD_TEMP="
for %%D in ("%SystemDrive%\YunDeskTemp" "%~dp0YunDeskTemp" "%PUBLIC%\YunDeskTemp") do (
    if not defined YD_TEMP (
        if not exist "%%~D" mkdir "%%~D" >nul 2>&1
        echo test> "%%~D\write_test.tmp" 2>nul
        if exist "%%~D\write_test.tmp" (
            del /f /q "%%~D\write_test.tmp" >nul 2>&1
            set "YD_TEMP=%%~D"
        )
    )
)
if not defined YD_TEMP (
    echo [错误] 找不到可写的临时目录，可能被杀毒软件拦截。
    echo        请暂时关闭 360 / 火绒 / Windows Defender 实时防护后再试。
    goto :fail
)
echo 临时目录：!YD_TEMP!
set "TEMP=!YD_TEMP!"
set "TMP=!YD_TEMP!"

rem ---- 4. Run the installer and wait for it ----
echo 正在启动安装程序……
start "" /wait "!INSTALLER!"
set "RC=!errorlevel!"

rd /s /q "!YD_TEMP!" >nul 2>&1

if not "!RC!"=="0" (
    echo [提示] 安装程序退出码 !RC!（取消安装也会是非 0）。
    goto :fail
)
rem ---- 5. Trust the server root CA (installers older than 2.2.4 skip this) ----
if exist "%~dp0yundesk_root.crt" (
    certutil -f -addstore Root "%~dp0yundesk_root.crt" >nul 2>&1
    if errorlevel 1 (
        echo [提示] 导入服务器根证书失败，连接时可能提示证书无效。
    ) else (
        echo 已导入服务器根证书。
    )
)
echo.
echo 安装完成。
timeout /t 5 >nul
exit /b 0

:fail
echo.
echo 按任意键关闭窗口……
pause >nul
exit /b 1
