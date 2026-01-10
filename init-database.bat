@echo off
chcp 65001 >nul 2>&1

echo ==========================================
echo   儿童健康科普平台 - 数据库初始化脚本
echo ==========================================
echo.

REM 默认配置
set DEFAULT_HOST=localhost
set DEFAULT_PORT=3306
set DEFAULT_USER=root
set DB_NAME=child_health_platform

echo 请输入MySQL连接信息（直接回车使用默认值）
echo.

set /p DB_HOST=MySQL主机 [%DEFAULT_HOST%]: 
if "%DB_HOST%"=="" set DB_HOST=%DEFAULT_HOST%

set /p DB_PORT=MySQL端口 [%DEFAULT_PORT%]: 
if "%DB_PORT%"=="" set DB_PORT=%DEFAULT_PORT%

set /p DB_USER=MySQL用户名 [%DEFAULT_USER%]: 
if "%DB_USER%"=="" set DB_USER=%DEFAULT_USER%

set /p DB_PASS=MySQL密码: 

echo.
echo ========================================
echo 开始初始化数据库
echo ========================================
echo.

REM 检查MySQL客户端是否存在
where mysql >nul 2>&1
if %errorlevel% neq 0 (
    echo [错误] 未找到MySQL客户端
    echo 请确保MySQL已安装并添加到PATH环境变量中
    pause
    exit /b 1
)
echo [1/3] MySQL客户端检查通过

echo.
set /p DROP_DB=是否删除已存在的数据库 (Y/N) [N]: 
if /i "%DROP_DB%"=="Y" (
    echo 正在删除旧数据库...
    mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASS% -e "DROP DATABASE IF EXISTS %DB_NAME%;" 2>nul
    if %errorlevel% equ 0 (
        echo [OK] 旧数据库已删除
    )
)

echo.
echo [2/3] 正在创建数据库...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASS% -e "CREATE DATABASE IF NOT EXISTS %DB_NAME% CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>nul
if %errorlevel% neq 0 (
    echo [错误] 创建数据库失败
    echo 请检查MySQL连接信息和权限
    pause
    exit /b 1
)
echo [OK] 数据库创建成功

echo.
echo [3/3] 正在导入表结构和数据...
mysql -h %DB_HOST% -P %DB_PORT% -u %DB_USER% -p%DB_PASS% --default-character-set=utf8mb4 %DB_NAME% < database\schema.sql
if %errorlevel% neq 0 (
    echo [错误] 导入SQL文件失败
    echo 请检查 database\schema.sql 文件是否存在
    pause
    exit /b 1
)
echo [OK] 数据导入成功

echo.
echo ========================================
echo 数据库初始化完成！
echo ========================================
echo.
echo 数据库名称: %DB_NAME%
echo 数据库主机: %DB_HOST%:%DB_PORT%
echo 用户名: %DB_USER%
echo.
echo ========================================
echo 测试账号（所有账号密码统一为：123456）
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
echo   职称: 主任医师
echo.
echo 【医生账号2】
echo   账号: doctor2
echo   密码: 123456
echo   真实姓名: 李医生
echo   职称: 副主任医师
echo.
echo 【普通用户1】
echo   账号: user1
echo   密码: 123456
echo   真实姓名: 王小明
echo.
echo 【普通用户2】
echo   账号: user2
echo   密码: 123456
echo   真实姓名: 李小红
echo.
echo ========================================
echo 初始数据说明
echo ========================================
echo.
echo [OK] 已创建 7 个疾病分类
echo [OK] 已插入 5 个常见疾病信息
echo [OK] 已发布 5 篇科普文章
echo [OK] 已创建 4 个问答示例
echo [OK] 已添加 8 个常见症状
echo.
echo ========================================
echo 重要提示！
echo ========================================
echo.
echo 请手动修改后端配置文件：
echo 文件路径: backend\src\main\resources\application.yml
echo.
echo 修改以下配置项：
echo   url: jdbc:mysql://%DB_HOST%:%DB_PORT%/%DB_NAME%
echo   username: %DB_USER%
echo   password: %DB_PASS%
echo.
echo 配置完成后，即可运行 quick-start.bat 启动项目
echo.
pause
