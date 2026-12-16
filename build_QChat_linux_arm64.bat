
@echo off
chcp 65001 >nul
setlocal EnableExtensions

title QChat Linux ARM64 Build

echo ==========================================
echo          QChat Linux ARM64 Build
echo ==========================================
echo.

REM 切换到脚本所在目录（项目根目录）
cd /d "%~dp0"

REM 检查 Go 环境
where go >nul 2>nul
if errorlevel 1 (
    echo [ERROR] 未找到 Go，请先安装 Go 并配置 PATH。
    pause
    exit /b 1
)

echo [INFO] Go version:
go version
echo.

REM 设置交叉编译环境
set GOOS=linux
set GOARCH=arm64
set CGO_ENABLED=0

REM 输出目录
set "DIST_DIR=%~dp0dist"
set "PACKAGE_DIR=%DIST_DIR%\QChat-linux-arm64"
set "OUTPUT_FILE=%PACKAGE_DIR%\QChat"
set "ZIP_FILE=%DIST_DIR%\QChat-linux-arm64.zip"

REM 创建目录
if not exist "%PACKAGE_DIR%" mkdir "%PACKAGE_DIR%"
if not exist "%PACKAGE_DIR%\data" mkdir "%PACKAGE_DIR%\data"
if not exist "%PACKAGE_DIR%\uploads" mkdir "%PACKAGE_DIR%\uploads"

REM 检查配置文件
if not exist "config.json" (
    echo [ERROR] 项目根目录缺少 config.json
    pause
    exit /b 1
)

REM 首次打包时复制配置文件，后续保留已有配置
if not exist "%PACKAGE_DIR%\config.json" (
    copy /Y "config.json" "%PACKAGE_DIR%\config.json" >nul
)

echo [INFO] Downloading Go dependencies...
go mod download
if errorlevel 1 (
    echo [ERROR] Go dependencies download failed.
    pause
    exit /b 1
)

echo.
echo [INFO] Building Linux ARM64 binary...
go build -trimpath -ldflags="-s -w" -o "%OUTPUT_FILE%" .
if errorlevel 1 (
    echo [ERROR] Build failed.
    pause
    exit /b 1
)

if not exist "%OUTPUT_FILE%" (
    echo [ERROR] Build output not found.
    pause
    exit /b 1
)

REM 删除旧压缩包
if exist "%ZIP_FILE%" del /F /Q "%ZIP_FILE%"

echo.
echo [INFO] Packaging deployment files...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
 "Compress-Archive -Path '%PACKAGE_DIR%\*' -DestinationPath '%ZIP_FILE%' -Force"

if errorlevel 1 (
    echo [ERROR] ZIP packaging failed.
    pause
    exit /b 1
)

echo.
echo ==========================================
echo              BUILD SUCCESS
echo ==========================================
echo.
echo Binary:
echo %OUTPUT_FILE%
echo.
echo Package:
echo %ZIP_FILE%
echo.
echo Target: Linux ARM64 / aarch64
echo CGO_ENABLED: 0
echo.
echo 注意：请检查部署包中的 config.json，
echo 修改管理员密码及监听地址。
echo.
pause
