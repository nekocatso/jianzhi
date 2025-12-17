@echo off
chcp 65001 >nul 2>&1

echo ==========================================
echo   儿童健康科普网站 - 一键启动脚本
echo ==========================================
echo.
echo 本脚本将自动执行：
echo   [1] 检查运行环境
echo   [2] 编译后端项目（如需要）
echo   [3] 安装前端依赖（如需要）
echo   [4] 启动后端服务
echo   [5] 启动前端服务
echo.
echo 提示：请确保已使用 init-database.bat 初始化数据库！
echo.
pause

echo.
echo [1/4] 检查环境...
echo.

where java >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到Java，请先安装JDK 1.8+
    pause
    exit /b 1
)
echo ✓ Java已安装

where mvn >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到Maven，请先安装Maven
    pause
    exit /b 1
)
echo ✓ Maven已安装

where node >nul 2>&1
if errorlevel 1 (
    echo [错误] 未找到Node.js，请先安装Node.js 14+
    pause
    exit /b 1
)
echo ✓ Node.js已安装

where mysql >nul 2>&1
if errorlevel 1 (
    echo [警告] 未找到MySQL命令行工具
)

echo.
echo [2/4] 检查后端...
echo.

cd backend

if not exist "target\child-health-platform-1.0.0.jar" (
    echo Maven项目未编译，正在编译...
    call mvn clean package -DskipTests -q
    if errorlevel 1 (
        echo [错误] 后端编译失败！
        cd ..
        pause
        exit /b 1
    )
    echo ✓ 后端编译完成
) else (
    echo ✓ 后端已编译
)

cd ..

echo.
echo [3/4] 检查前端...
echo.

cd frontend

if not exist "node_modules" (
    echo 前端依赖未安装，正在安装...
    echo 这可能需要几分钟，请耐心等待...
    call npm install -q
    if errorlevel 1 (
        echo [错误] 前端依赖安装失败！
        cd ..
        pause
        exit /b 1
    )
    echo ✓ 前端依赖安装完成
) else (
    echo ✓ 前端依赖已安装
)

cd ..

echo.
echo [4/4] 启动服务...
echo.

echo 正在启动后端服务...
start "后端服务 - 儿童健康科普网站" cmd /k "cd backend && mvn spring-boot:run"

timeout /t 5 /nobreak >nul

echo 正在启动前端服务...
start "前端服务 - 儿童健康科普网站" cmd /k "cd frontend && npm run serve"

echo.
echo ========================================
echo 启动完成！
echo ========================================
echo.
echo 后端服务: http://localhost:8080/api
echo Swagger文档: http://localhost:8080/api/swagger-ui/
echo 前端服务: http://localhost:3000
echo.
echo ========================================
echo 测试账号（密码统一为：123456）
echo ========================================
echo.
echo 【管理员账号】
echo   账号: admin
echo   密码: 123456
echo   说明: 可访问管理后台
echo.
echo 【医生账号1】
echo   账号: doctor1
echo   密码: 123456
echo   真实姓名: 张医生
echo.
echo 【医生账号2】
echo   账号: doctor2
echo   密码: 123456
echo   真实姓名: 李医生
echo.
echo 【普通用户1】
echo   账号: user1
echo   密码: 123456
echo.
echo 【普通用户2】
echo   账号: user2
echo   密码: 123456
echo.
echo ========================================
echo 提示
echo ========================================
echo.
echo - 后端启动需要约30秒
echo - 前端启动需要约20秒
echo - 请等待服务完全启动后再访问
echo - 可以在新打开的窗口中查看启动日志
echo.
pause

