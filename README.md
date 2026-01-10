# 儿童健康科普平台

## 项目简介

儿童健康科普平台是一个专注于儿童疾病知识科普与健康咨询的综合性平台。通过专业的内容管理、智能症状查询和专家在线答疑等功能，为家长提供全面、可信的儿童健康知识和服务。

## 技术栈

### 后端
- **框架**: Spring Boot 2.7.14
- **数据库**: MySQL 8.0
- **ORM**: MyBatis Plus 3.5.3
- **安全**: Spring Security + JWT
- **缓存**: Redis
- **文档**: Swagger 3.0

### 前端
- **框架**: Vue 3.3
- **UI组件**: Element Plus 2.3
- **状态管理**: Pinia 2.1
- **路由**: Vue Router 4.2
- **HTTP客户端**: Axios 1.4

## 功能特性

### 核心功能

1. **知识库模块**
   - 文章分类浏览
   - 关键词搜索
   - 文章详情查看
   - 文章收藏

2. **疾病百科**
   - 疾病信息查询
   - 疾病详细介绍（症状、病因、治疗、预防）
   - 按分类浏览

3. **症状查询**
   - 多症状智能匹配
   - 疾病匹配度展示
   - 相关疾病推荐

4. **专家答疑**
   - 在线提问
   - 医生回答
   - 问答浏览
   - 最佳答案标记

5. **用户中心**
   - 个人信息管理
   - 我的收藏
   - 浏览历史
   - 提问记录

6. **管理后台**
   - 数据统计
   - 用户管理
   - 内容管理
   - 疾病管理

### 权限角色

- **普通用户**: 浏览内容、提问、收藏
- **医生/专家**: 回答问题、撰写文章
- **管理员**: 全部管理权限

## 项目结构

```
child-health-platform/
├── backend/                # 后端项目
│   ├── src/
│   │   ├── main/
│   │   │   ├── java/
│   │   │   │   └── com/childhealth/platform/
│   │   │   │       ├── common/          # 通用类
│   │   │   │       ├── config/          # 配置类
│   │   │   │       ├── controller/      # 控制器
│   │   │   │       ├── entity/          # 实体类
│   │   │   │       ├── enums/           # 枚举类
│   │   │   │       ├── mapper/          # 数据访问层
│   │   │   │       ├── security/        # 安全配置
│   │   │   │       ├── service/         # 服务层
│   │   │   │       └── util/            # 工具类
│   │   │   └── resources/
│   │   │       ├── application.yml      # 配置文件
│   │   │       └── mapper/              # MyBatis映射文件
│   │   └── test/
│   └── pom.xml
├── frontend/               # 前端项目
│   ├── public/
│   ├── src/
│   │   ├── api/                # API接口
│   │   ├── assets/             # 静态资源
│   │   ├── components/         # 公共组件
│   │   ├── router/             # 路由配置
│   │   ├── store/              # 状态管理
│   │   ├── utils/              # 工具函数
│   │   ├── views/              # 页面组件
│   │   ├── App.vue
│   │   └── main.js
│   ├── package.json
│   └── vue.config.js
├── database/               # 数据库脚本
│   └── schema.sql
└── README.md
```

## 快速开始

### 环境要求

- JDK 1.8+
- Node.js 14+
- MySQL 8.0+
- Redis 5.0+ (可选)
- Maven 3.6+

### 数据库配置

1. 创建数据库：
```sql
CREATE DATABASE child_health_platform CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

2. 导入数据库脚本：
```bash
mysql -u root -p child_health_platform < database/schema.sql
```

### 测试账号

数据库初始化后会自动创建以下测试账号（**所有账号密码统一为：123456**）：

| 角色 | 用户名 | 密码 | 真实姓名 | 说明 |
|------|--------|------|----------|------|
| 管理员 | admin | 123456 | 系统管理员 | 可访问管理后台 |
| 医生 | doctor1 | 123456 | 张医生 | 主任医师，儿科 |
| 医生 | doctor2 | 123456 | 李医生 | 副主任医师，儿科 |
| 普通用户 | user1 | 123456 | 王小明 | - |
| 普通用户 | user2 | 123456 | 李小红 | - |

**初始数据统计：**
- ✅ 7个疾病分类
- ✅ 5个常见疾病信息
- ✅ 5篇科普文章
- ✅ 4个问答示例
- ✅ 8个常见症状

### 后端启动

1. 进入后端目录：
```bash
cd backend
```

2. 修改配置文件 `src/main/resources/application.yml`，配置数据库连接：
```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/child_health_platform
    username: root
    password: your_password
```

3. 编译运行：
```bash
mvn clean install
mvn spring-boot:run
```

后端服务将在 `http://localhost:8080/api` 启动

API文档访问：`http://localhost:8080/api/swagger-ui/`

### 前端启动

1. 进入前端目录：
```bash
cd frontend
```

2. 安装依赖：
```bash
npm install
```

3. 启动开发服务器：
```bash
npm run serve
```

前端应用将在 `http://localhost:3000` 启动

## 部署说明

### 后端部署

1. 打包项目：
```bash
cd backend
mvn clean package
```

2. 运行jar包：
```bash
java -jar target/child-health-platform-1.0.0.jar
```

### 前端部署

1. 构建生产版本：
```bash
cd frontend
npm run build
```

2. 将 `dist` 目录部署到Nginx或其他Web服务器

Nginx配置示例：
```nginx
server {
    listen 80;
    server_name your-domain.com;
    
    location / {
        root /path/to/dist;
        try_files $uri $uri/ /index.html;
    }
    
    location /api {
        proxy_pass http://localhost:8080;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

## 默认账号

### 管理员账号
- 用户名: `admin`
- 密码: `admin123`（请在生产环境中修改）

## API文档

启动后端服务后，访问 Swagger API文档：
```
http://localhost:8080/api/swagger-ui/
```

## 开发规范

### 后端规范
- 使用RESTful API设计风格
- 统一返回结果格式（Result类）
- 异常统一处理
- 日志规范记录

### 前端规范
- 组件化开发
- 统一的代码风格
- 响应式设计
- 路由守卫验证

## 主要依赖版本

### 后端
- Spring Boot: 2.7.14
- MyBatis Plus: 3.5.3.1
- JWT: 0.11.5
- FastJSON: 2.0.25
- Hutool: 5.8.18

### 前端
- Vue: 3.3.4
- Element Plus: 2.3.7
- Pinia: 2.1.4
- Axios: 1.4.0

## 许可证

本项目仅供学习交流使用

## 联系方式

如有问题，请提交Issue或联系开发团队

---

© 2024 儿童健康科普平台. All rights reserved.

