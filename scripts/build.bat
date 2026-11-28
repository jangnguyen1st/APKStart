@echo off
setlocal
cd /d "%~dp0\.."

echo ==========================================
echo        ApkStart - Build Automation        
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

:: 3. Lua chon che do build
set "TARGET=%~1"
if not "%TARGET%"=="" goto RUN_BUILD

echo.
echo Chon kieu build ban muon thuc hien:
echo   1. Portable ^(nhe, thu muc dist/ApkStart-win64-portable^)
echo   2. Portable + Zip ^(nen file zip sau khi pack^)
echo   3. Full Setup.exe ^(offline installer, nen kem runtime^)
echo   4. MSIX Package ^(cho Microsoft Store^)
echo   5. APPX Package
echo   6. Chi chuan bi Runtime ^(npm run runtime^)
echo   0. Thoat
echo.
set /p CHOICE="Nhap lua chon [1-6, mac dinh 1]: "
if "%CHOICE%"=="1" set "TARGET=portable"
if "%CHOICE%"=="2" set "TARGET=portable-zip"
if "%CHOICE%"=="3" set "TARGET=setup"
if "%CHOICE%"=="4" set "TARGET=msix"
if "%CHOICE%"=="5" set "TARGET=appx"
if "%CHOICE%"=="6" set "TARGET=runtime"
if "%CHOICE%"=="0" (
    echo Da huy thao tac.
    exit /b 0
)
if "%TARGET%"=="" set "TARGET=portable"

:RUN_BUILD
echo.
echo [2/2] Bat dau build muc tieu: %TARGET%
echo ------------------------------------------

if /i "%TARGET%"=="portable" (
    call npm run pack
) else if /i "%TARGET%"=="portable-zip" (
    call npm run pack
    if %errorlevel% equ 0 (
        echo Dang nen file zip...
        node build/zip.js dist/ApkStart-win64-portable ApkStart-win64-portable.zip
    )
) else if /i "%TARGET%"=="setup" (
    call npm run runtime
    if %errorlevel% equ 0 (
        call npm run build:exe
    )
) else if /i "%TARGET%"=="msix" (
    call npm run build:msix
) else if /i "%TARGET%"=="appx" (
    call npm run build:appx
) else if /i "%TARGET%"=="runtime" (
    call npm run runtime
) else (
    echo [ERROR] Muc tieu build khong hop le: %TARGET%
    pause
    exit /b 1
)

if %errorlevel% equ 0 (
    echo.
    echo ==========================================
    echo           BUILD THANH CONG!              
    echo ==========================================
) else (
    echo.
    echo [ERROR] Build that bai voi ma loi %errorlevel%
)

pause
