@echo off
setlocal
cd /d "%~dp0\.."

echo ==========================================
echo        ApkStart - Dev and Test Suite
echo ==========================================

:: 1. Kiem tra Node.js va npm
where node >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Khong tim thay Node.js tren he thong! Vui long cai dat Node.js.
    pause
    exit /b 1
)

where npm >nul 2>nul
if %errorlevel% neq 0 (
    echo [ERROR] Khong tim thay npm tren he thong!
    pause
    exit /b 1
)

:: 2. Kiem tra thu vien node_modules va binary Electron
if not exist "node_modules\" (
    echo [1/2] Thu muc node_modules chua ton tai. Dang cai dat thu vien...
    call npm install
    if %errorlevel% neq 0 (
        echo [ERROR] Loi khi chay npm install!
        pause
        exit /b %errorlevel%
    )
) else if not exist "node_modules\electron\dist\" (
    echo [1/2] Thieu binary Electron trong node_modules. Dang tai ve...
    call npm install
    if %errorlevel% neq 0 (
        echo [ERROR] Loi khi tai Electron binary!
        pause
        exit /b %errorlevel%
    )
) else (
    echo [1/2] Kiem tra thu vien node_modules: OK
)

:: 3. Lua chon tac vu
set "ACTION=%~1"
if not "%ACTION%"=="" goto RUN_ACTION

echo.
echo Chon tac vu muon chay:
echo   1. Chay Dev mode ^(kem DevTools: npm run dev^)
echo   2. Chay ung dung thong thuong ^(npm start^)
echo   3. Chay toan bo Unit Tests ^(npm test^)
echo   4. Chay Settings UI Tests ^(npm run test:ui^)
echo   5. Chay Runtime / Device Selftest ^(npm run selftest^)
echo   0. Thoat
echo.
set /p CHOICE="Nhap lua chon [1-5, mac dinh 1]: "
if "%CHOICE%"=="1" set "ACTION=dev"
if "%CHOICE%"=="2" set "ACTION=start"
if "%CHOICE%"=="3" set "ACTION=test"
if "%CHOICE%"=="4" set "ACTION=test-ui"
if "%CHOICE%"=="5" set "ACTION=selftest"
if "%CHOICE%"=="0" (
    echo Da huy thao tac.
    exit /b 0
)
if "%ACTION%"=="" set "ACTION=dev"

:RUN_ACTION
echo.
echo [2/2] Dang thuc thi tac vu: %ACTION%
echo ------------------------------------------

if /i "%ACTION%"=="dev" (
    call npm run dev
) else if /i "%ACTION%"=="start" (
    call npm start
) else if /i "%ACTION%"=="test" (
    call npm test
) else if /i "%ACTION%"=="test-ui" (
    call npm run test:ui
) else if /i "%ACTION%"=="selftest" (
    call npm run selftest
) else (
    echo [ERROR] Tac vu khong hop le: %ACTION%
    pause
    exit /b 1
)

pause
