-- 儿童健康科普平台数据库设计
-- 创建数据库
CREATE DATABASE IF NOT EXISTS child_health_platform DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE child_health_platform;

-- 1. 用户表
CREATE TABLE users (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) NOT NULL UNIQUE COMMENT '用户名',
    password VARCHAR(255) NOT NULL COMMENT '密码（加密）',
    real_name VARCHAR(50) COMMENT '真实姓名',
    email VARCHAR(100) UNIQUE COMMENT '邮箱',
    phone VARCHAR(20) COMMENT '手机号',
    avatar VARCHAR(255) COMMENT '头像URL',
    role ENUM('USER', 'DOCTOR', 'ADMIN') DEFAULT 'USER' COMMENT '角色：普通用户/医生/管理员',
    status TINYINT DEFAULT 1 COMMENT '状态：1启用 0禁用',
    title VARCHAR(100) COMMENT '职称（医生）',
    department VARCHAR(100) COMMENT '科室（医生）',
    introduction TEXT COMMENT '个人简介',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    last_login_at TIMESTAMP NULL,
    INDEX idx_username (username),
    INDEX idx_role (role),
    INDEX idx_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

-- 2. 疾病分类表
CREATE TABLE categories (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL COMMENT '分类名称',
    parent_id BIGINT DEFAULT 0 COMMENT '父分类ID，0表示顶级分类',
    description TEXT COMMENT '分类描述',
    icon VARCHAR(255) COMMENT '图标URL',
    sort_order INT DEFAULT 0 COMMENT '排序',
    status TINYINT DEFAULT 1 COMMENT '状态：1启用 0禁用',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_parent_id (parent_id),
    INDEX idx_sort (sort_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='疾病分类表';

-- 3. 疾病信息表
CREATE TABLE diseases (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL COMMENT '疾病名称',
    category_id BIGINT COMMENT '分类ID',
    alias VARCHAR(255) COMMENT '别名',
    description TEXT COMMENT '疾病简介',
    symptoms TEXT COMMENT '症状',
    causes TEXT COMMENT '病因',
    prevention TEXT COMMENT '预防措施',
    treatment TEXT COMMENT '治疗方法',
    complications TEXT COMMENT '并发症',
    prognosis TEXT COMMENT '预后',
    age_range VARCHAR(50) COMMENT '好发年龄',
    severity ENUM('MILD', 'MODERATE', 'SEVERE') COMMENT '严重程度',
    is_contagious TINYINT DEFAULT 0 COMMENT '是否传染：1是 0否',
    incubation_period VARCHAR(50) COMMENT '潜伏期',
    thumbnail VARCHAR(255) COMMENT '缩略图',
    view_count INT DEFAULT 0 COMMENT '浏览次数',
    status TINYINT DEFAULT 1 COMMENT '状态：1已发布 0草稿',
    created_by BIGINT COMMENT '创建人ID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (created_by) REFERENCES users(id),
    INDEX idx_name (name),
    INDEX idx_category (category_id),
    INDEX idx_view_count (view_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='疾病信息表';

-- 4. 文章表
CREATE TABLE articles (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL COMMENT '标题',
    summary TEXT COMMENT '摘要',
    content LONGTEXT COMMENT '内容',
    type ENUM('KNOWLEDGE', 'NEWS', 'VIDEO', 'QA') DEFAULT 'KNOWLEDGE' COMMENT '文章类型',
    category_id BIGINT COMMENT '分类ID',
    disease_id BIGINT COMMENT '关联疾病ID',
    author_id BIGINT NOT NULL COMMENT '作者ID',
    thumbnail VARCHAR(255) COMMENT '缩略图',
    video_url VARCHAR(255) COMMENT '视频URL',
    is_featured TINYINT DEFAULT 0 COMMENT '是否推荐：1是 0否',
    is_top TINYINT DEFAULT 0 COMMENT '是否置顶：1是 0否',
    view_count INT DEFAULT 0 COMMENT '浏览次数',
    like_count INT DEFAULT 0 COMMENT '点赞数',
    favorite_count INT DEFAULT 0 COMMENT '收藏数',
    comment_count INT DEFAULT 0 COMMENT '评论数',
    status ENUM('DRAFT', 'PENDING', 'PUBLISHED', 'REJECTED') DEFAULT 'DRAFT' COMMENT '状态',
    audit_by BIGINT COMMENT '审核人ID',
    audit_at TIMESTAMP NULL COMMENT '审核时间',
    audit_remarks TEXT COMMENT '审核备注',
    published_at TIMESTAMP NULL COMMENT '发布时间',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (disease_id) REFERENCES diseases(id),
    FOREIGN KEY (author_id) REFERENCES users(id),
    FOREIGN KEY (audit_by) REFERENCES users(id),
    INDEX idx_title (title),
    INDEX idx_type (type),
    INDEX idx_author (author_id),
    INDEX idx_status (status),
    INDEX idx_view_count (view_count),
    INDEX idx_published_at (published_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章表';

-- 5. 标签表
CREATE TABLE tags (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(50) NOT NULL UNIQUE COMMENT '标签名称',
    usage_count INT DEFAULT 0 COMMENT '使用次数',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name),
    INDEX idx_usage (usage_count)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='标签表';

-- 6. 文章标签关联表
CREATE TABLE article_tags (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    article_id BIGINT NOT NULL,
    tag_id BIGINT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE,
    UNIQUE KEY uk_article_tag (article_id, tag_id),
    INDEX idx_article (article_id),
    INDEX idx_tag (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='文章标签关联表';

-- 7. 评论表
CREATE TABLE comments (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    target_type ENUM('ARTICLE', 'DISEASE', 'QUESTION') NOT NULL COMMENT '评论目标类型',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    parent_id BIGINT DEFAULT 0 COMMENT '父评论ID，0表示顶级评论',
    content TEXT NOT NULL COMMENT '评论内容',
    like_count INT DEFAULT 0 COMMENT '点赞数',
    status TINYINT DEFAULT 1 COMMENT '状态：1正常 0已删除',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_target (target_type, target_id),
    INDEX idx_user (user_id),
    INDEX idx_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论表';

-- 8. 问题表（专家答疑）
CREATE TABLE questions (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL COMMENT '提问用户ID',
    title VARCHAR(200) NOT NULL COMMENT '问题标题',
    content TEXT NOT NULL COMMENT '问题详情',
    disease_id BIGINT COMMENT '相关疾病ID',
    child_age VARCHAR(20) COMMENT '孩子年龄',
    is_anonymous TINYINT DEFAULT 0 COMMENT '是否匿名：1是 0否',
    status ENUM('PENDING', 'ANSWERED', 'CLOSED') DEFAULT 'PENDING' COMMENT '状态',
    view_count INT DEFAULT 0 COMMENT '浏览次数',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (disease_id) REFERENCES diseases(id),
    INDEX idx_user (user_id),
    INDEX idx_status (status),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='问题表';

-- 9. 回答表
CREATE TABLE answers (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    question_id BIGINT NOT NULL COMMENT '问题ID',
    doctor_id BIGINT NOT NULL COMMENT '医生ID',
    content TEXT NOT NULL COMMENT '回答内容',
    like_count INT DEFAULT 0 COMMENT '点赞数',
    is_best TINYINT DEFAULT 0 COMMENT '是否最佳答案：1是 0否',
    status TINYINT DEFAULT 1 COMMENT '状态：1正常 0已删除',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    FOREIGN KEY (doctor_id) REFERENCES users(id),
    INDEX idx_question (question_id),
    INDEX idx_doctor (doctor_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='回答表';

-- 10. 用户收藏表
CREATE TABLE favorites (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL COMMENT '用户ID',
    target_type ENUM('ARTICLE', 'DISEASE', 'QUESTION') NOT NULL COMMENT '收藏目标类型',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_target (user_id, target_type, target_id),
    INDEX idx_user (user_id),
    INDEX idx_target (target_type, target_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

-- 11. 浏览历史表
CREATE TABLE view_history (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL COMMENT '用户ID',
    target_type ENUM('ARTICLE', 'DISEASE', 'QUESTION') NOT NULL COMMENT '浏览目标类型',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    view_duration INT DEFAULT 0 COMMENT '浏览时长（秒）',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_target (target_type, target_id),
    INDEX idx_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='浏览历史表';

-- 12. 点赞表
CREATE TABLE likes (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    user_id BIGINT NOT NULL COMMENT '用户ID',
    target_type ENUM('ARTICLE', 'COMMENT', 'ANSWER') NOT NULL COMMENT '点赞目标类型',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    UNIQUE KEY uk_user_target (user_id, target_type, target_id),
    INDEX idx_user (user_id),
    INDEX idx_target (target_type, target_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='点赞表';

-- 13. 系统统计表
CREATE TABLE statistics (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    stat_date DATE NOT NULL COMMENT '统计日期',
    total_visits INT DEFAULT 0 COMMENT '总访问量',
    unique_visitors INT DEFAULT 0 COMMENT '独立访客数',
    new_users INT DEFAULT 0 COMMENT '新增用户数',
    active_users INT DEFAULT 0 COMMENT '活跃用户数',
    new_articles INT DEFAULT 0 COMMENT '新增文章数',
    new_questions INT DEFAULT 0 COMMENT '新增问题数',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_date (stat_date),
    INDEX idx_date (stat_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统统计表';

-- 14. 症状表
CREATE TABLE symptoms (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL COMMENT '症状名称',
    description TEXT COMMENT '症状描述',
    severity ENUM('MILD', 'MODERATE', 'SEVERE') COMMENT '严重程度',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='症状表';

-- 15. 疾病症状关联表
CREATE TABLE disease_symptoms (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    disease_id BIGINT NOT NULL,
    symptom_id BIGINT NOT NULL,
    weight DECIMAL(3,2) DEFAULT 1.0 COMMENT '权重（用于智能匹配）',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (disease_id) REFERENCES diseases(id) ON DELETE CASCADE,
    FOREIGN KEY (symptom_id) REFERENCES symptoms(id) ON DELETE CASCADE,
    UNIQUE KEY uk_disease_symptom (disease_id, symptom_id),
    INDEX idx_disease (disease_id),
    INDEX idx_symptom (symptom_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='疾病症状关联表';

-- 16. 系统配置表
CREATE TABLE system_config (
    id BIGINT PRIMARY KEY AUTO_INCREMENT,
    config_key VARCHAR(100) NOT NULL UNIQUE COMMENT '配置键',
    config_value TEXT COMMENT '配置值',
    description VARCHAR(255) COMMENT '配置说明',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_key (config_key)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统配置表';

-- 插入初始数据

-- 插入测试账号（密码统一为：123456）
-- MD5加密后的 "123456" 密码
INSERT INTO users (username, password, real_name, email, phone, role, status, title, department, introduction) VALUES 
('admin', 'e10adc3949ba59abbe56e057f20f883e', '系统管理员', 'admin@childhealth.com', '13800138000', 'ADMIN', 1, NULL, NULL, '网站管理员账号'),
('doctor1', 'e10adc3949ba59abbe56e057f20f883e', '张医生', 'zhangdoc@childhealth.com', '13800138001', 'DOCTOR', 1, '主任医师', '儿科', '从事儿科临床工作20年，擅长儿童呼吸系统疾病诊治'),
('doctor2', 'e10adc3949ba59abbe56e057f20f883e', '李医生', 'lidoc@childhealth.com', '13800138002', 'DOCTOR', 1, '副主任医师', '儿科', '擅长儿童消化系统疾病、营养与喂养指导'),
('doctor3', 'e10adc3949ba59abbe56e057f20f883e', '王医生', 'wangdoc@childhealth.com', '13800138003', 'DOCTOR', 1, '主治医师', '皮肤科', '擅长儿童皮肤疾病诊治，从事儿科皮肤工作15年'),
('doctor4', 'e10adc3949ba59abbe56e057f20f883e', '刘医生', 'liudoc@childhealth.com', '13800138004', 'DOCTOR', 1, '副主任医师', '传染科', '专注儿童传染病预防与治疗，有丰富的临床经验'),
('user1', 'e10adc3949ba59abbe56e057f20f883e', '王小明', 'user1@example.com', '13900139001', 'USER', 1, NULL, NULL, '普通用户'),
('user2', 'e10adc3949ba59abbe56e057f20f883e', '李小红', 'user2@example.com', '13900139002', 'USER', 1, NULL, NULL, '普通用户'),
('user3', 'e10adc3949ba59abbe56e057f20f883e', '赵晓丽', 'user3@example.com', '13900139003', 'USER', 1, NULL, NULL, '普通用户'),
('user4', 'e10adc3949ba59abbe56e057f20f883e', '钱大伟', 'user4@example.com', '13900139004', 'USER', 1, NULL, NULL, '普通用户');

-- 插入疾病分类
INSERT INTO categories (name, parent_id, description, sort_order) VALUES
('呼吸系统疾病', 0, '儿童呼吸系统相关疾病', 1),
('消化系统疾病', 0, '儿童消化系统相关疾病', 2),
('传染性疾病', 0, '儿童常见传染病', 3),
('皮肤疾病', 0, '儿童皮肤相关疾病', 4),
('神经系统疾病', 0, '儿童神经系统相关疾病', 5),
('心血管疾病', 0, '儿童心血管系统疾病', 6),
('营养代谢疾病', 0, '儿童营养与代谢相关疾病', 7);

-- 插入二级分类
INSERT INTO categories (name, parent_id, description, sort_order) VALUES
('感冒流感', 1, '普通感冒和流行性感冒', 1),
('支气管炎', 1, '急慢性支气管炎', 2),
('肺炎', 1, '各类儿童肺炎', 3),
('腹泻', 2, '儿童腹泻相关疾病', 1),
('便秘', 2, '儿童便秘问题', 2),
('手足口病', 3, '手足口病', 1),
('水痘', 3, '水痘', 2);

-- 插入常见症状
INSERT INTO symptoms (name, description, severity) VALUES
('发热', '体温超过正常范围', 'MODERATE'),
('咳嗽', '呼吸道刺激引起的咳嗽', 'MILD'),
('流鼻涕', '鼻腔分泌物增多', 'MILD'),
('腹泻', '大便次数增多且稀薄', 'MODERATE'),
('呕吐', '胃内容物反流', 'MODERATE'),
('皮疹', '皮肤出现红疹', 'MODERATE'),
('头痛', '头部疼痛', 'MILD'),
('食欲不振', '不想吃东西', 'MILD');

-- 插入疾病信息（带主题图片）
INSERT INTO diseases (name, category_id, alias, description, symptoms, causes, prevention, treatment, thumbnail, status, view_count) VALUES
-- 呼吸系统疾病
('儿童感冒', 1, '普通感冒,上呼吸道感染', '儿童感冒是最常见的儿童疾病之一，多由病毒引起，一般7-10天可自愈。', '流鼻涕、打喷嚏、咳嗽、轻度发热', '病毒感染，主要通过飞沫传播', '注意保暖、勤洗手、避免接触患病儿童', '多休息、多喝水、对症治疗', '/uploads/themes/huxi.png', 1, 1580),
('支气管炎', 1, '急性支气管炎', '支气管炎是儿童常见的呼吸道疾病，需要及时治疗避免发展为肺炎。', '咳嗽、有痰、气促、发热', '病毒或细菌感染', '避免受凉、增强体质、避免接触刺激性气体', '止咳化痰、抗感染治疗', '/uploads/themes/huxi.png', 1, 1200),
('儿童肺炎', 1, '小儿肺炎', '肺炎是儿童常见的严重呼吸道感染，需要及时就医治疗。', '高热、咳嗽、气促、呼吸困难、精神差', '细菌、病毒或支原体感染', '接种肺炎疫苗、增强免疫力、避免交叉感染', '抗感染治疗、雾化治疗、必要时住院', '/uploads/themes/huxi.png', 1, 980),
('哮喘', 1, '支气管哮喘', '儿童哮喘是常见的慢性呼吸道疾病，需要长期规范管理。', '反复喘息、咳嗽、气促、胸闷', '遗传因素、过敏原、呼吸道感染', '避免过敏原、预防感冒、规律用药', '吸入糖皮质激素、支气管扩张剂', '/uploads/themes/huxi.png', 1, 760),

-- 消化系统疾病
('儿童腹泻', 2, '急性腹泻', '儿童腹泻是常见的消化系统疾病，注意预防脱水。', '大便次数增多、大便稀薄或水样、腹痛', '病毒或细菌感染、饮食不当', '注意饮食卫生、母乳喂养、接种轮状病毒疫苗', '补充水分和电解质、益生菌、必要时抗生素', '/uploads/themes/xiaohua.png', 1, 1400),
('便秘', 2, '儿童便秘', '儿童便秘是常见的排便困难，多与饮食习惯有关。', '排便困难、大便干结、腹痛腹胀', '饮食纤维不足、饮水少、运动少', '多吃蔬菜水果、多喝水、适当运动', '调整饮食、必要时使用开塞露', '/uploads/themes/xiaohua.png', 1, 890),
('肠炎', 2, '急性肠炎', '肠炎是消化道炎症，常见于夏秋季节。', '腹痛、腹泻、恶心呕吐、发热', '细菌或病毒感染、食物不洁', '注意饮食卫生、不吃变质食物', '补液治疗、抗感染、益生菌', '/uploads/themes/xiaohua.png', 1, 720),
('消化不良', 2, '功能性消化不良', '儿童消化不良常与饮食不当有关。', '腹胀、打嗝、食欲不振、恶心', '饮食不规律、进食过快、心理因素', '规律饮食、细嚼慢咽、避免过饱', '助消化药物、调整饮食习惯', '/uploads/themes/xiaohua.png', 1, 650),

-- 传染性疾病
('手足口病', 3, 'HFMD', '手足口病是由肠道病毒引起的传染病，多发生在春夏季，大多数患儿预后良好。', '发热、手足口腔出现疱疹、食欲不振', '肠道病毒感染，多见于5岁以下儿童', '勤洗手、避免密切接触、接种疫苗', '对症治疗、注意隔离、重症需住院', '/uploads/themes/chuanran.png', 1, 1680),
('水痘', 3, 'chickenpox', '水痘是高度传染性疾病，但大多预后良好，接种疫苗可有效预防。', '发热、皮肤出现红色丘疹和水疱、瘙痒', '水痘-带状疱疹病毒感染', '接种水痘疫苗、避免接触患者', '对症治疗、保持皮肤清洁、防止抓破感染', '/uploads/themes/chuanran.png', 1, 1320),
('流行性腮腺炎', 3, '痄腮', '腮腺炎是由病毒引起的急性传染病，可累及腮腺及其他器官。', '腮腺肿痛、发热、头痛、食欲减退', '腮腺炎病毒感染，通过飞沫传播', '接种麻腮风疫苗、避免接触患者', '对症治疗、注意隔离、预防并发症', '/uploads/themes/chuanran.png', 1, 890),
('猩红热', 3, '烂喉痧', '猩红热是由A组溶血性链球菌引起的急性传染病。', '发热、咽痛、全身皮疹、杨梅舌', '链球菌感染，通过飞沫传播', '避免接触患者、增强体质', '抗生素治疗、对症处理', '/uploads/themes/chuanran.png', 1, 560),

-- 皮肤疾病
('湿疹', 4, '特应性皮炎', '湿疹是儿童常见的过敏性皮肤病，反复发作。', '皮肤干燥、瘙痒、红斑、渗液', '过敏体质、遗传因素、环境刺激', '避免过敏原、保持皮肤湿润、穿棉质衣物', '外用激素软膏、保湿剂、抗组胺药', '/uploads/themes/pifu.png', 1, 1150),
('荨麻疹', 4, '风疹块', '荨麻疹是常见的过敏性皮肤病，表现为风团和瘙痒。', '皮肤出现风团、瘙痒、消退后不留痕迹', '食物、药物、感染等过敏因素', '寻找并避免过敏原', '抗组胺药物、严重时激素治疗', '/uploads/themes/pifu.png', 1, 820),
('痱子', 4, '汗疹', '痱子是夏季常见的皮肤问题，因出汗不畅引起。', '皮肤出现针头大小的红色丘疹、瘙痒', '汗液排出不畅、环境闷热潮湿', '保持凉爽、勤洗澡、穿透气衣物', '外用痱子粉、炉甘石洗剂', '/uploads/themes/pifu.png', 1, 680),
('脓疱疮', 4, '黄水疮', '脓疱疮是由细菌感染引起的化脓性皮肤病。', '皮肤出现水疱、脓疱、结痂', '葡萄球菌或链球菌感染', '注意皮肤卫生、避免抓挠', '抗生素软膏、必要时口服抗生素', '/uploads/themes/pifu.png', 1, 540);

-- 插入疾病症状关联
INSERT INTO disease_symptoms (disease_id, symptom_id, weight) VALUES
-- 呼吸系统疾病
(1, 1, 0.8), (1, 2, 1.0), (1, 3, 1.0), -- 儿童感冒
(2, 1, 0.7), (2, 2, 1.0), -- 支气管炎
(3, 1, 1.0), (3, 2, 1.0), -- 儿童肺炎
(4, 2, 1.0), -- 哮喘
-- 消化系统疾病
(5, 4, 1.0), (5, 5, 0.8), (5, 8, 0.6), -- 儿童腹泻
(6, 8, 0.9), -- 便秘
(7, 4, 1.0), (7, 5, 1.0), (7, 1, 0.8), -- 肠炎
(8, 5, 0.7), (8, 8, 1.0), -- 消化不良
-- 传染性疾病
(9, 1, 1.0), (9, 6, 1.0), (9, 8, 0.7), -- 手足口病
(10, 1, 0.9), (10, 6, 1.0), -- 水痘
(11, 1, 0.9), (11, 7, 0.6), -- 流行性腮腺炎
(12, 1, 1.0), (12, 6, 1.0), -- 猩红热
-- 皮肤疾病
(13, 6, 1.0), -- 湿疹
(14, 6, 1.0), -- 荨麻疹
(15, 6, 0.8), -- 痱子
(16, 6, 1.0), (16, 1, 0.6); -- 脓疱疮

-- 插入科普文章（带主题图片）
INSERT INTO articles (title, category_id, author_id, summary, content, thumbnail, status, is_featured, is_top, view_count, like_count) VALUES
-- 呼吸系统文章
('儿童感冒的预防与护理', 1, 2, '全面解析儿童感冒的成因、症状、预防措施及科学护理方法，帮助家长正确应对', 
'<h2>儿童感冒医学概述</h2>
<p>儿童感冒是由多种病毒感染引起的上呼吸道疾病，是儿童最常见的疾病之一。</p>
<ul>
<li><strong>主要病原体</strong>：鼻病毒、冠状病毒、腺病毒、呼吸道合胞病毒等</li>
<li><strong>传播途径</strong>：飞沫传播、接触传播</li>
<li><strong>潜伏期</strong>：1-3天</li>
<li><strong>病程</strong>：一般7-10天自愈</li>
</ul>

<h2>临床症状识别</h2>
<h3>早期症状（1-2天）</h3>
<ul>
<li><strong>鼻部症状</strong>：鼻塞、流涕（初期清水样，后变黏稠）</li>
<li><strong>咽部症状</strong>：咽干、咽痒、轻微咳嗽</li>
<li><strong>全身症状</strong>：低热或不发热、轻微头痛</li>
</ul>

<h3>典型症状（2-4天）</h3>
<ul>
<li><strong>呼吸道症状</strong>：咳嗽加重、喷嚏频繁</li>
<li><strong>发热</strong>：可有中等程度发热（38-39°C）</li>
<li><strong>食欲</strong>：食欲减退、精神稍差</li>
</ul>

<h2>科学预防策略</h2>
<h3>环境防护</h3>
<ul>
<li><strong>室内通风</strong>：每日开窗通风2-3次，每次15-30分钟</li>
<li><strong>湿度控制</strong>：保持室内湿度50-60%</li>
<li><strong>温度适宜</strong>：室温保持在18-22°C</li>
<li><strong>空气净化</strong>：使用空气净化器，定期清洗滤网</li>
</ul>

<h3>个人卫生</h3>
<ul>
<li><strong>手部卫生</strong>：用肥皂洗手至少20秒，特别是饭前便后</li>
<li><strong>呼吸礼仪</strong>：咳嗽、打喷嚏时用纸巾或手肘遮挡</li>
<li><strong>物品消毒</strong>：定期清洁玩具、餐具等日用品</li>
<li><strong>避免接触</strong>：减少与感冒患者的密切接触</li>
</ul>

<h3>增强免疫力</h3>
<ul>
<li><strong>均衡营养</strong>：多吃新鲜蔬菜水果，补充维生素C</li>
<li><strong>适度运动</strong>：每天户外活动1-2小时</li>
<li><strong>充足睡眠</strong>：学龄前儿童需10-12小时睡眠</li>
<li><strong>心理健康</strong>：保持愉快情绪，减少压力</li>
</ul>

<h2>家庭护理指南</h2>
<h3>症状缓解措施</h3>
<ul>
<li><strong>充分休息</strong>：保证充足睡眠，减少活动量</li>
<li><strong>多饮水</strong>：增加液体摄入，稀释痰液，预防脱水</li>
<li><strong>鼻腔护理</strong>：用生理盐水滴鼻或鼻腔冲洗</li>
<li><strong>蒸汽吸入</strong>：温热水蒸气有助缓解鼻塞</li>
</ul>

<h3>饮食调理</h3>
<ul>
<li><strong>清淡饮食</strong>：选择易消化的流质或半流质食物</li>
<li><strong>营养补充</strong>：适量补充蛋白质、维生素</li>
<li><strong>避免刺激</strong>：忌辛辣、油腻、过冷过热食物</li>
<li><strong>少量多餐</strong>：减轻胃肠负担</li>
</ul>

<h2>用药指导</h2>
<h3>对症用药原则</h3>
<ul>
<li><strong>退热药</strong>：体温≥38.5°C时可使用对乙酰氨基酚或布洛芬</li>
<li><strong>鼻塞缓解</strong>：可短期使用生理性海水鼻喷剂</li>
<li><strong>咳嗽处理</strong>：干咳可适量使用止咳药，有痰咳嗽不宜止咳</li>
<li><strong>避免滥用</strong>：不随意使用抗生素，感冒多为病毒感染</li>
</ul>

<h2>就医指征</h2>
<h3>需立即就医</h3>
<ul>
<li><strong>呼吸困难</strong>：呼吸急促、胸闷、喘息</li>
<li><strong>高热不退</strong>：体温持续≥39°C超过24小时</li>
<li><strong>精神异常</strong>：嗜睡、烦躁不安、意识改变</li>
<li><strong>脱水症状</strong>：尿量减少、皮肤弹性差</li>
</ul>

<h3>建议就医</h3>
<ul>
<li><strong>症状持续</strong>：感冒症状超过10天无好转</li>
<li><strong>并发症状</strong>：出现耳痛、剧烈头痛、颈部僵硬</li>
<li><strong>反复发热</strong>：退热后又反复发热</li>
<li><strong>咳嗽加重</strong>：咳嗽明显加重或痰中带血</li>
</ul>', 
'/uploads/themes/huxi.png', 'PUBLISHED', 1, 0, 1580, 95),

('如何应对儿童发热', 1, 3, '儿童发热是最常见的症状之一，正确的处理方法能有效缓解症状并预防并发症', 
'<h2>发热的医学定义</h2>
<p>发热是机体的一种正常防御反应，通常定义如下：</p>
<ul>
<li><strong>腋下体温</strong>：≥37.5°C</li>
<li><strong>口腔体温</strong>：≥37.8°C</li>
<li><strong>肛门体温</strong>：≥38.0°C</li>
<li><strong>耳温</strong>：≥37.8°C</li>
</ul>

<h2>物理降温方法详解</h2>
<h3>1. 温水擦浴（适用于体温38.5°C以下）</h3>
<ul>
<li><strong>水温控制</strong>：32-34°C温水，略低于体温</li>
<li><strong>擦拭部位</strong>：额头、颈部、腋窝、手心、足心、腹股沟等血管丰富区域</li>
<li><strong>擦拭方法</strong>：用毛巾蘸温水轻柔擦拭，每次10-15分钟</li>
<li><strong>注意事项</strong>：避免用酒精擦浴，可能引起酒精中毒</li>
</ul>

<h3>2. 环境温度调节</h3>
<ul>
<li><strong>室内温度</strong>：保持在22-24°C</li>
<li><strong>通风</strong>：适当开窗通风，保持空气流通</li>
<li><strong>湿度</strong>：维持在50-60%相对湿度</li>
</ul>

<h3>3. 衣物调整</h3>
<ul>
<li><strong>减少衣物</strong>：穿宽松、透气的棉质衣物</li>
<li><strong>被褥</strong>：使用轻薄被褥，避免过度保暖</li>
<li><strong>散热</strong>：让孩子处于凉爽环境中</li>
</ul>

<h3>4. 充足水分补充</h3>
<ul>
<li><strong>饮水量</strong>：比平时增加20-30%的水分摄入</li>
<li><strong>饮品选择</strong>：温开水、稀释果汁、口服补液盐</li>
<li><strong>频次</strong>：少量多次，避免一次大量饮用</li>
</ul>

<h2>药物退热指导</h2>
<h3>退热药物使用原则</h3>
<ul>
<li><strong>使用指征</strong>：体温≥38.5°C且孩子不适时</li>
<li><strong>首选药物</strong>：对乙酰氨基酚（3月龄以上）、布洛芬（6月龄以上）</li>
<li><strong>给药间隔</strong>：对乙酰氨基酚4-6小时，布洛芬6-8小时</li>
<li><strong>剂量计算</strong>：严格按体重计算，不可超量使用</li>
</ul>

<h2>紧急就医指征</h2>
<h3>立即就医（红色警报）</h3>
<ul>
<li><strong>年龄因素</strong>：3个月以下婴儿任何发热</li>
<li><strong>高热</strong>：体温≥40°C</li>
<li><strong>神经系统症状</strong>：惊厥、意识障碍、颈项强直</li>
<li><strong>呼吸系统</strong>：呼吸困难、喘憋、三凹征</li>
<li><strong>皮肤表现</strong>：出现皮疹、瘀点瘀斑</li>
<li><strong>脱水征象</strong>：尿量明显减少、皮肤弹性差、哭时无泪</li>
</ul>

<h3>尽快就医（黄色警报）</h3>
<ul>
<li><strong>持续高热</strong>：发热超过72小时</li>
<li><strong>反复发热</strong>：退热后再次发热超过5天</li>
<li><strong>精神状态</strong>：精神萎靡、嗜睡、烦躁不安</li>
<li><strong>伴随症状</strong>：持续呕吐、腹泻、头痛</li>
<li><strong>既往病史</strong>：有热性惊厥史、慢性疾病</li>
</ul>

<h2>家庭护理要点</h2>
<ul>
<li><strong>监测体温</strong>：每2-4小时测量一次体温</li>
<li><strong>观察症状</strong>：注意孩子的精神状态、食欲、睡眠</li>
<li><strong>记录日志</strong>：记录体温变化、用药时间及效果</li>
<li><strong>营养支持</strong>：提供易消化的流质或半流质饮食</li>
<li><strong>休息环境</strong>：保证充足睡眠，减少外界刺激</li>
</ul>', 
'/uploads/themes/huxi.png', 'PUBLISHED', 1, 1, 2100, 156),

('儿童哮喘的家庭管理', 1, 2, '哮喘需要长期管理，家长应掌握正确的护理方法', 
'<h2>哮喘的特点</h2><p>儿童哮喘是慢性炎症性疾病，需要长期规范治疗...</p><h2>日常管理</h2><p>1. 避免接触过敏原<br>2. 规律使用控制性药物<br>3. 监测峰流速<br>4. 预防呼吸道感染</p><h2>急性发作处理</h2><p>及时使用速效支气管扩张剂，严重时立即就医</p>', 
'/uploads/themes/huxi.png', 'PUBLISHED', 1, 0, 980, 67),

('小儿肺炎的早期识别', 1, 3, '肺炎是儿童常见的严重疾病，早期识别很重要', 
'<h2>肺炎的征兆</h2><p>高热、咳嗽加重、呼吸急促、精神萎靡...</p><h2>家长注意事项</h2><p>1. 观察呼吸频率<br>2. 注意精神状态<br>3. 及时就医<br>4. 遵医嘱用药</p>', 
'/uploads/themes/huxi.png', 'PUBLISHED', 1, 0, 1230, 89),

-- 消化系统文章
('儿童腹泻的家庭处理', 2, 3, '腹泻是儿童常见病，掌握正确的家庭处理方法', 
'<h2>腹泻的原因</h2><p>儿童腹泻多由感染、饮食不当等引起...</p><h2>预防脱水</h2><p>腹泻最危险的是脱水，要及时补充水分和电解质...</p><h2>饮食调理</h2><p>1. 继续母乳喂养<br>2. 选择易消化食物<br>3. 避免油腻食物</p>', 
'/uploads/themes/xiaohua.png', 'PUBLISHED', 1, 0, 1450, 104),

('儿童便秘的调理方法', 2, 3, '便秘影响孩子健康，需要从饮食和生活习惯入手', 
'<h2>便秘的原因</h2><p>饮食纤维不足、饮水少、运动少是主要原因...</p><h2>调理方法</h2><p>1. 多吃蔬菜水果<br>2. 增加饮水量<br>3. 养成定时排便习惯<br>4. 适当运动</p><h2>何时就医</h2><p>持续便秘超过1周、腹痛明显、大便带血等情况需及时就医</p>', 
'/uploads/themes/xiaohua.png', 'PUBLISHED', 1, 0, 890, 65),

('儿童营养均衡的重要性', 7, 3, '合理营养是儿童健康成长的基础', 
'<h2>儿童营养需求</h2><p>儿童处于生长发育的关键时期，需要充足而均衡的营养...</p><h2>营养搭配建议</h2><p>1. 保证优质蛋白质摄入<br>2. 多吃新鲜蔬菜水果<br>3. 适量摄入碳水化合物<br>4. 补充钙和维生素D</p>', 
'/uploads/themes/xiaohua.png', 'PUBLISHED', 1, 0, 750, 52),

('宝宝消化不良怎么办', 2, 3, '消化不良是常见问题，掌握正确方法很重要', 
'<h2>消化不良的表现</h2><p>腹胀、打嗝、食欲不振、恶心...</p><h2>缓解方法</h2><p>1. 少食多餐<br>2. 细嚼慢咽<br>3. 饭后适当活动<br>4. 避免油腻食物</p>', 
'/uploads/themes/xiaohua.png', 'PUBLISHED', 1, 0, 680, 47),

-- 传染病文章
('手足口病的识别与防治', 3, 4, '帮助家长识别手足口病症状，了解预防和治疗方法', 
'<h2>手足口病的症状</h2><p>手足口病主要表现为发热和手、足、口腔等部位出现疱疹...</p><h2>如何预防</h2><p>1. 勤洗手是关键<br>2. 不要让孩子喝生水<br>3. 避免去人多的地方<br>4. 及时接种疫苗</p><h2>治疗建议</h2><p>大多数手足口病患儿症状轻微，可在家观察治疗...</p>', 
'/uploads/themes/chuanran.png', 'PUBLISHED', 1, 0, 1680, 118),

('水痘疫苗接种指南', 3, 4, '水痘疫苗是预防水痘最有效的方法', 
'<h2>水痘的危害</h2><p>水痘传染性极强，可引起并发症...</p><h2>疫苗接种时间</h2><p>建议1岁和4-6岁各接种1剂</p><h2>接种注意事项</h2><p>1. 发热时不宜接种<br>2. 过敏体质需谨慎<br>3. 接种后观察30分钟</p>', 
'/uploads/themes/chuanran.png', 'PUBLISHED', 1, 0, 1120, 82),

('流行性腮腺炎的预防', 3, 4, '腮腺炎虽然常见，但可以通过疫苗预防', 
'<h2>腮腺炎的症状</h2><p>腮腺肿痛、发热、张口困难...</p><h2>预防措施</h2><p>1. 接种麻腮风疫苗<br>2. 避免接触患者<br>3. 注意个人卫生</p><h2>并发症预防</h2><p>重视男孩子的睾丸炎预防</p>', 
'/uploads/themes/chuanran.png', 'PUBLISHED', 1, 0, 760, 54),

('常见传染病的隔离期', 3, 4, '了解各种传染病的隔离期，保护孩子和他人', 
'<h2>常见传染病隔离期</h2><p>手足口病：2周<br>水痘：疱疹结痂后<br>流感：退热后48小时<br>腮腺炎：腺体消肿后1周</p><h2>隔离注意事项</h2><p>1. 单独居住<br>2. 物品消毒<br>3. 避免交叉感染</p>', 
'/uploads/themes/chuanran.png', 'PUBLISHED', 1, 0, 920, 68),

-- 皮肤病文章
('儿童湿疹的护理要点', 4, 5, '湿疹反复发作让家长头疼，正确护理很关键', 
'<h2>湿疹的特点</h2><p>皮肤干燥、瘙痒、反复发作...</p><h2>日常护理</h2><p>1. 保持皮肤湿润<br>2. 穿纯棉衣物<br>3. 避免过敏原<br>4. 温水洗澡</p><h2>用药建议</h2><p>遵医嘱使用激素药膏，不要擅自停药</p>', 
'/uploads/themes/pifu.png', 'PUBLISHED', 1, 0, 1240, 91),

('宝宝荨麻疹的应对', 4, 5, '荨麻疹来得突然，家长要学会正确应对', 
'<h2>荨麻疹的特征</h2><p>皮肤突然出现风团，瘙痒难耐...</p><h2>急性处理</h2><p>1. 避免抓挠<br>2. 冷敷缓解<br>3. 口服抗组胺药</p><h2>寻找病因</h2><p>记录发作前的饮食和接触物，帮助医生诊断</p>', 
'/uploads/themes/pifu.png', 'PUBLISHED', 1, 0, 850, 62),

('夏季痱子的预防与治疗', 4, 5, '炎热夏季，预防痱子让宝宝更舒适', 
'<h2>痱子的成因</h2><p>汗液排出不畅导致...</p><h2>预防方法</h2><p>1. 保持凉爽<br>2. 穿透气衣物<br>3. 勤洗澡<br>4. 保持皮肤干爽</p><h2>治疗建议</h2><p>使用痱子粉或炉甘石洗剂</p>', 
'/uploads/themes/pifu.png', 'PUBLISHED', 1, 0, 720, 51),

('儿童皮肤护理常识', 4, 5, '宝宝皮肤娇嫩，需要特别呵护', 
'<h2>皮肤护理原则</h2><p>温和清洁、充分保湿、防晒保护...</p><h2>常见误区</h2><p>1. 频繁洗澡<br>2. 使用成人护肤品<br>3. 忽视防晒</p><h2>选择产品</h2><p>选择温和无刺激的婴幼儿专用产品</p>', 
'/uploads/themes/pifu.png', 'PUBLISHED', 1, 0, 980, 73);

-- 插入标签
INSERT INTO tags (name) VALUES
('预防'),
('护理'),
('发热'),
('咳嗽'),
('腹泻'),
('营养'),
('疫苗'),
('传染病'),
('皮肤护理'),
('哮喘'),
('消化'),
('便秘'),
('湿疹'),
('隔离'),
('家庭治疗');

-- 插入文章标签关联
INSERT INTO article_tags (article_id, tag_id) VALUES
(1, 1), (1, 2), (1, 4),
(2, 2), (2, 3),
(3, 10), (3, 2),
(4, 3), (4, 2),
(5, 5), (5, 2), (5, 11),
(6, 12), (6, 2),
(7, 6), (7, 11),
(8, 11), (8, 2),
(9, 1), (9, 7), (9, 8), (9, 14),
(10, 7), (10, 1),
(11, 1), (11, 8),
(12, 8), (12, 14),
(13, 9), (13, 13),
(14, 9), (14, 2),
(15, 9), (15, 2),
(16, 9), (16, 2);

-- 插入问答
INSERT INTO questions (user_id, title, content, status, view_count) VALUES
(6, '宝宝发烧38.5度要不要吃退烧药？', '我家宝宝1岁半，今天下午开始发烧，现在体温38.5度，精神状态还可以，请问需要吃退烧药吗？', 'ANSWERED', 426),
(7, '孩子最近经常腹泻怎么办？', '孩子3岁，最近一周每天都拉肚子3-4次，吃了妈咪爱也没什么效果，请问该怎么办？', 'ANSWERED', 318),
(6, '手足口病需要隔离多久？', '孩子确诊手足口病，幼儿园要求隔离，请问一般需要隔离多长时间？', 'ANSWERED', 267),
(8, '孩子不爱吃饭怎么办？', '我家孩子2岁，最近半个月特别不爱吃饭，每顿只吃几口，担心营养不良，有什么好办法吗？', 'ANSWERED', 189),
(7, '宝宝湿疹反复发作怎么办？', '我家宝宝8个月，脸上和手臂的湿疹总是反复，擦了药膏好几天又起来了，特别心疼，请问有什么办法吗？', 'ANSWERED', 298),
(6, '儿童哮喘可以根治吗？', '孩子5岁被诊断为哮喘，需要长期用药吗？会不会影响生长发育？能根治吗？', 'ANSWERED', 234),
(8, '孩子便秘严重怎么办？', '孩子4岁，便秘很严重，3-4天才拉一次，每次都很费劲，该怎么改善？', 'ANSWERED', 176),
(7, '水痘疫苗需要打几针？', '请问水痘疫苗需要打几针？什么时候打比较合适？', 'ANSWERED', 145),
(6, '宝宝长痱子怎么处理？', '天气热了，宝宝身上长了很多痱子，特别痒，有什么好方法吗？', 'PENDING', 92);

-- 插入回答
INSERT INTO answers (question_id, doctor_id, content, is_best, like_count) VALUES
(1, 2, '<p>您好！儿童发热38.5℃时的处理建议如下：</p><p>1. 如果孩子精神状态好，可以先进行物理降温，如温水擦浴、减少衣物等</p><p>2. 体温超过38.5℃且孩子不舒服时，可以使用退烧药（布洛芬或对乙酰氨基酚）</p><p>3. 多喝水，注意观察孩子的精神状态</p><p>4. 如果持续高热或伴有其他症状，建议就医</p>', 1, 25),
(2, 3, '<p>孩子持续腹泻一周需要重视：</p><p>1. 建议带孩子到医院检查大便常规，明确腹泻原因</p><p>2. 预防脱水很重要，可以给孩子喝口服补液盐</p><p>3. 饮食清淡，避免油腻和生冷食物</p><p>4. 益生菌需要坚持服用，一般需要1-2周</p><p>5. 注意观察是否有脱水症状（尿少、哭时无泪、皮肤干燥等）</p>', 1, 19),
(3, 4, '<p>手足口病的隔离期建议：</p><p>1. 一般隔离2周左右</p><p>2. 体温正常、疱疹结痂后才能解除隔离</p><p>3. 隔离期间避免与其他儿童接触</p><p>4. 玩具和日用品要消毒</p><p>5. 具体返园时间需要医生开具证明</p>', 1, 16),
(4, 3, '<p>孩子不爱吃饭的应对方法：</p><p>1. 不要强迫进食，保持轻松的就餐氛围</p><p>2. 增加户外活动，促进食欲</p><p>3. 食物多样化，注意色香味</p><p>4. 定时定量，避免零食</p><p>5. 如果体重增长正常，不必过分担心</p><p>6. 检查是否缺锌，必要时补充</p>', 1, 14),
(5, 5, '<p>婴儿湿疹的护理要点：</p><p>1. 保湿是关键，每天多次涂抹保湿霜</p><p>2. 激素药膏不要突然停用，要逐渐减量</p><p>3. 穿纯棉衣物，避免过热</p><p>4. 母乳妈妈注意饮食，避免海鲜等易过敏食物</p><p>5. 添加辅食时注意观察过敏反应</p><p>6. 湿疹是慢性病，需要长期护理，不要过分焦虑</p>', 1, 22),
(6, 2, '<p>关于儿童哮喘的几点说明：</p><p>1. 哮喘目前无法根治，但可以控制</p><p>2. 规范治疗可以让孩子正常生活学习</p><p>3. 吸入激素是安全的，不影响生长发育</p><p>4. 很多孩子青春期后症状会明显减轻</p><p>5. 需要长期随访，根据情况调整用药</p><p>6. 避免接触过敏原，预防感冒很重要</p>', 1, 18),
(7, 3, '<p>便秘的调理建议：</p><p>1. 增加膳食纤维：多吃蔬菜水果、粗粮</p><p>2. 保证饮水量：每天至少800-1000ml</p><p>3. 养成定时排便习惯：每天同一时间蹲厕</p><p>4. 增加运动：促进肠道蠕动</p><p>5. 腹部按摩：顺时针按摩腹部</p><p>6. 严重时可用开塞露，但不宜长期使用</p><p>7. 必要时补充益生菌</p>', 1, 13),
(8, 4, '<p>水痘疫苗接种建议：</p><p>1. 接种程序：1岁和4-6岁各接种1剂，共2剂</p><p>2. 接种后2周产生免疫力</p><p>3. 保护率约90%，即使感染症状也较轻</p><p>4. 接种注意事项：发热、过敏时不宜接种</p><p>5. 接种后可能有轻微发热或皮疹，属正常反应</p>', 1, 11);

-- 插入评论
INSERT INTO comments (target_type, target_id, user_id, content, like_count) VALUES
('ARTICLE', 1, 6, '文章写得很实用，学到了很多预防感冒的方法！', 8),
('ARTICLE', 1, 7, '我家孩子经常感冒，按照这些方法试试', 5),
('ARTICLE', 2, 6, '发烧确实需要正确对待，不能盲目退烧', 7),
('ARTICLE', 5, 7, '腹泻时补液很重要，之前不知道', 6),
('ARTICLE', 9, 8, '最近手足口病高发，要特别注意预防', 9),
('ARTICLE', 9, 6, '疫苗什么时候打合适？', 4),
('ARTICLE', 13, 7, '湿疹真的很烦人，保湿确实有用', 10),
('ARTICLE', 13, 8, '感谢分享，非常实用的护理知识', 6),
('ARTICLE', 14, 6, '宝宝荨麻疹发作时真的吓人', 5),
('ARTICLE', 3, 7, '哮喘管理文章很专业，收藏了', 8),
('DISEASE', 1, 6, '孩子感冒时最担心了，这个介绍很详细', 7),
('DISEASE', 9, 7, '手足口病真的要重视，不能大意', 6),
('DISEASE', 13, 8, '湿疹反复发作太折磨人了', 5);

-- 插入系统配置
INSERT INTO system_config (config_key, config_value, description) VALUES
('site_name', '儿童健康科普平台', '网站名称'),
('site_description', '专注于儿童疾病知识科普与健康咨询', '网站描述'),
('upload_max_size', '10485760', '文件上传最大大小（字节）'),
('article_page_size', '10', '文章列表每页显示数量'),
('enable_register', 'true', '是否开放用户注册');

-- =============================================
-- 访问日志表（用于统计访问趋势）
-- =============================================
CREATE TABLE IF NOT EXISTS visit_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT COMMENT '用户ID（未登录为NULL）',
    target_type VARCHAR(20) NOT NULL COMMENT '访问目标类型（ARTICLE-文章, DISEASE-疾病）',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    ip VARCHAR(50) COMMENT 'IP地址',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '访问时间',
    INDEX idx_created_at (created_at),
    INDEX idx_target (target_type, target_id),
    INDEX idx_user (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='访问日志表';

-- =============================================
-- 用户活动日志表（用于统计用户活跃度）
-- =============================================
CREATE TABLE IF NOT EXISTS user_activity_logs (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    activity_type VARCHAR(50) NOT NULL COMMENT '活动类型（LOGIN-登录, VIEW-查看, COMMENT-评论, LIKE-点赞）',
    target_type VARCHAR(20) COMMENT '目标类型',
    target_id BIGINT COMMENT '目标ID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '活动时间',
    INDEX idx_user_created (user_id, created_at),
    INDEX idx_created_at (created_at),
    INDEX idx_activity_type (activity_type)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户活动日志表';

-- 插入模拟的历史访问日志（最近7天）
INSERT INTO visit_logs (user_id, target_type, target_id, ip, created_at) VALUES
-- 7天前
(4, 'ARTICLE', 1, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 6 DAY)),
(5, 'ARTICLE', 2, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 6 DAY)),
(4, 'DISEASE', 1, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 6 DAY)),
(NULL, 'ARTICLE', 1, '192.168.1.102', DATE_SUB(NOW(), INTERVAL 6 DAY)),
-- 6天前
(4, 'ARTICLE', 3, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(5, 'DISEASE', 2, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(4, 'ARTICLE', 1, '192.168.1.103', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(NULL, 'DISEASE', 1, '192.168.1.104', DATE_SUB(NOW(), INTERVAL 5 DAY)),
(5, 'ARTICLE', 2, '192.168.1.105', DATE_SUB(NOW(), INTERVAL 5 DAY)),
-- 5天前
(4, 'ARTICLE', 4, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(5, 'DISEASE', 3, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, 'ARTICLE', 1, '192.168.1.106', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(5, 'DISEASE', 1, '192.168.1.107', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(NULL, 'ARTICLE', 3, '192.168.1.108', DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, 'ARTICLE', 2, '192.168.1.109', DATE_SUB(NOW(), INTERVAL 4 DAY)),
-- 4天前
(5, 'ARTICLE', 5, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(4, 'DISEASE', 4, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(NULL, 'ARTICLE', 1, '192.168.1.110', DATE_SUB(NOW(), INTERVAL 3 DAY)),
(5, 'DISEASE', 2, '192.168.1.111', DATE_SUB(NOW(), INTERVAL 3 DAY)),
-- 3天前
(4, 'ARTICLE', 1, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 'ARTICLE', 2, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, 'DISEASE', 1, '192.168.1.112', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 'DISEASE', 3, '192.168.1.113', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(NULL, 'ARTICLE', 3, '192.168.1.114', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, 'ARTICLE', 4, '192.168.1.115', DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 'DISEASE', 5, '192.168.1.116', DATE_SUB(NOW(), INTERVAL 2 DAY)),
-- 2天前
(4, 'ARTICLE', 2, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'ARTICLE', 3, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'DISEASE', 2, '192.168.1.117', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(NULL, 'ARTICLE', 1, '192.168.1.118', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'DISEASE', 1, '192.168.1.119', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'ARTICLE', 5, '192.168.1.120', DATE_SUB(NOW(), INTERVAL 1 DAY)),
-- 1天前（昨天）
(4, 'ARTICLE', 1, '192.168.1.100', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'ARTICLE', 2, '192.168.1.101', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'DISEASE', 3, '192.168.1.121', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'ARTICLE', 3, '192.168.1.122', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(NULL, 'DISEASE', 1, '192.168.1.123', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'ARTICLE', 4, '192.168.1.124', DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'DISEASE', 2, '192.168.1.125', DATE_SUB(NOW(), INTERVAL 1 DAY)),
-- 今天
(4, 'ARTICLE', 1, '192.168.1.100', NOW()),
(5, 'ARTICLE', 2, '192.168.1.101', NOW()),
(4, 'DISEASE', 1, '192.168.1.126', NOW()),
(5, 'DISEASE', 4, '192.168.1.127', NOW()),
(NULL, 'ARTICLE', 3, '192.168.1.128', NOW()),
(4, 'ARTICLE', 5, '192.168.1.129', NOW()),
(5, 'DISEASE', 3, '192.168.1.130', NOW()),
(4, 'ARTICLE', 2, '192.168.1.131', NOW());

-- =============================================
-- 用户收藏表
-- =============================================
CREATE TABLE IF NOT EXISTS favorites (
    id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
    user_id BIGINT NOT NULL COMMENT '用户ID',
    target_type VARCHAR(20) NOT NULL COMMENT '收藏类型（ARTICLE-文章, DISEASE-疾病）',
    target_id BIGINT NOT NULL COMMENT '目标ID',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '收藏时间',
    UNIQUE KEY uk_user_target (user_id, target_type, target_id),
    INDEX idx_user (user_id),
    INDEX idx_target (target_type, target_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户收藏表';

-- 插入模拟的用户活动日志（最近7天）
INSERT INTO user_activity_logs (user_id, activity_type, target_type, target_id, created_at) VALUES
-- 7天前
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 6 DAY)),
(4, 'VIEW', 'ARTICLE', 1, DATE_SUB(NOW(), INTERVAL 6 DAY)),
-- 6天前
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(4, 'VIEW', 'ARTICLE', 3, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(5, 'VIEW', 'DISEASE', 2, DATE_SUB(NOW(), INTERVAL 5 DAY)),
(4, 'COMMENT', 'ARTICLE', 1, DATE_SUB(NOW(), INTERVAL 5 DAY)),
-- 5天前
(2, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(4, 'VIEW', 'ARTICLE', 4, DATE_SUB(NOW(), INTERVAL 4 DAY)),
(5, 'VIEW', 'DISEASE', 3, DATE_SUB(NOW(), INTERVAL 4 DAY)),
-- 4天前
(2, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(5, 'VIEW', 'ARTICLE', 5, DATE_SUB(NOW(), INTERVAL 3 DAY)),
(4, 'LIKE', 'ARTICLE', 1, DATE_SUB(NOW(), INTERVAL 3 DAY)),
-- 3天前
(2, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(3, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, 'VIEW', 'ARTICLE', 1, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 'VIEW', 'DISEASE', 3, DATE_SUB(NOW(), INTERVAL 2 DAY)),
(4, 'COMMENT', 'ARTICLE', 2, DATE_SUB(NOW(), INTERVAL 2 DAY)),
-- 2天前
(2, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'VIEW', 'ARTICLE', 2, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'VIEW', 'ARTICLE', 3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
-- 1天前（昨天）
(1, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(2, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(3, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'LOGIN', NULL, NULL, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'VIEW', 'ARTICLE', 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(5, 'VIEW', 'DISEASE', 1, DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'LIKE', 'ARTICLE', 3, DATE_SUB(NOW(), INTERVAL 1 DAY)),
-- 今天
(1, 'LOGIN', NULL, NULL, NOW()),
(2, 'LOGIN', NULL, NULL, NOW()),
(3, 'LOGIN', NULL, NULL, NOW()),
(4, 'LOGIN', NULL, NULL, NOW()),
(5, 'LOGIN', NULL, NULL, NOW()),
(4, 'VIEW', 'ARTICLE', 1, NOW()),
(5, 'VIEW', 'DISEASE', 4, NOW()),
(4, 'VIEW', 'ARTICLE', 5, NOW());

