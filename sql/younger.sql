-- =============================================
-- 一、用户与认证模块（2张）
-- =============================================

-- 1. 用户元信息表
CREATE TABLE user_profile (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '用户唯一ID',
    nickname        VARCHAR(50)     NOT NULL COMMENT '昵称',
    real_name       VARCHAR(50)     DEFAULT NULL COMMENT '真实姓名',
    avatar          VARCHAR(255)    DEFAULT NULL COMMENT '头像URL',
    cover_image     VARCHAR(255)    DEFAULT NULL COMMENT '个人主页背景图URL',
    gender          TINYINT         DEFAULT 0 COMMENT '0:未知, 1:男, 2:女',
    birthday        DATE            DEFAULT NULL COMMENT '出生日期',
    bio             VARCHAR(500)    DEFAULT NULL COMMENT '个人简介',
    country         VARCHAR(50)     DEFAULT NULL COMMENT '国家',
    province        VARCHAR(50)     DEFAULT NULL COMMENT '省份/州',
    city            VARCHAR(50)     DEFAULT NULL COMMENT '城市',
    website         VARCHAR(255)    DEFAULT NULL COMMENT '个人网站',
    social_links    JSON            DEFAULT NULL COMMENT '社交链接 JSON',
    profession      VARCHAR(100)    DEFAULT NULL COMMENT '职业',
    interests       JSON            DEFAULT NULL COMMENT '兴趣标签 JSON',
    language        VARCHAR(20)     DEFAULT 'zh-CN' COMMENT '界面语言偏好',
    privacy_level   TINYINT         DEFAULT 0 COMMENT '资料公开程度: 0全部可见,1仅会员可见,2仅自己可见',
    register_ip     VARCHAR(45)     DEFAULT NULL COMMENT '注册时IP',
    register_source VARCHAR(30)     DEFAULT NULL COMMENT '注册来源: web,android,ios,invite',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_nickname (nickname),
    INDEX idx_city (city),
    INDEX idx_profession (profession),
    INDEX idx_created_time (created_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户元信息表';

-- 2. 用户认证信息表
CREATE TABLE user_auth (
    id                  BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    user_id             BIGINT          NOT NULL UNIQUE COMMENT '关联 user_profile.id',
    username            VARCHAR(50)     NOT NULL UNIQUE COMMENT '登录用户名',
    password            VARCHAR(255)    NOT NULL COMMENT '加密后的密码',
    email               VARCHAR(100)    DEFAULT NULL UNIQUE COMMENT '邮箱（可用于登录）',
    phone               VARCHAR(20)     DEFAULT NULL UNIQUE COMMENT '手机号',
    member_expire_time  DATETIME        DEFAULT NULL COMMENT '会员到期时间，NULL表示非会员或已过期',
    status              TINYINT         NOT NULL DEFAULT 1 COMMENT '账号状态：1正常，0禁用',
    is_deleted          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否注销：0未注销，1已注销',
    deleted_time        DATETIME        DEFAULT NULL COMMENT '注销时间',
    last_login_time     DATETIME        DEFAULT NULL COMMENT '最后登录时间',
    last_login_ip       VARCHAR(45)     DEFAULT NULL COMMENT '最后登录IP地址',
    created_time        DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time        DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_username (username),
    INDEX idx_email (email),
    INDEX idx_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户认证信息表';


-- =============================================
-- 二、权限控制模块（4张）
-- =============================================

-- 3. 角色表
CREATE TABLE role (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    role_code       VARCHAR(30)     NOT NULL UNIQUE COMMENT '角色标识：ROLE_USER, ROLE_MEMBER, ROLE_ADMIN, ROLE_SUPER_ADMIN',
    role_name       VARCHAR(50)     NOT NULL COMMENT '角色名称',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '角色描述',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '0禁用，1启用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色表';

-- 4. 权限标识表
CREATE TABLE permission (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    perm_code       VARCHAR(100)    NOT NULL UNIQUE COMMENT '权限标识：如 user:list, video:upload, resource:manage',
    perm_name       VARCHAR(100)    NOT NULL COMMENT '权限名称',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '权限描述',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='权限标识表';

-- 5. 用户角色关联表
CREATE TABLE user_role_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    user_id         BIGINT          NOT NULL COMMENT '用户ID，关联 user_profile.id',
    role_id         BIGINT          NOT NULL COMMENT '角色ID，关联 role.id',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '授予时间',
    UNIQUE KEY uk_user_role (user_id, role_id),
    INDEX idx_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户角色关联表';

-- 6. 角色权限关联表
CREATE TABLE role_permission_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    role_id         BIGINT          NOT NULL COMMENT '角色ID，关联 role.id',
    permission_id   BIGINT          NOT NULL COMMENT '权限ID，关联 permission.id',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '授予时间',
    UNIQUE KEY uk_role_permission (role_id, permission_id),
    INDEX idx_permission_id (permission_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='角色权限关联表';


-- =============================================
-- 三、资源与交易模块（7张）
-- =============================================

-- 7. 资源主表
CREATE TABLE resource (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键，全局唯一资源ID',
    title           VARCHAR(200)    NOT NULL COMMENT '资源名称',
    category        VARCHAR(50)     NOT NULL COMMENT '资源分类：DESKTOP_APP, WEB_APP, AI_NEWS, VIDEO_COURSE, WEB_TOOL',
    type            VARCHAR(20)     NOT NULL COMMENT '付费类型：FREE, PAID, VIP',
    original_price  DECIMAL(10,2)   DEFAULT 0.00 COMMENT '原价',
    current_price   DECIMAL(10,2)   DEFAULT 0.00 COMMENT '现价',
    free_start_time DATETIME        DEFAULT NULL COMMENT '限时免费开始时间',
    free_end_time   DATETIME        DEFAULT NULL COMMENT '限时免费结束时间',
    description     TEXT            DEFAULT NULL COMMENT '资源描述',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '1上架，0下架',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_category (category),
    INDEX idx_type (type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资源主表';

-- 8. 用户已购资源表
CREATE TABLE user_resource (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    user_id         BIGINT          NOT NULL COMMENT '用户ID，关联 user_profile.id',
    resource_id     BIGINT          NOT NULL COMMENT '资源ID，关联 resource.id',
    purchase_time   DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '购买时间',
    expire_time     DATETIME        DEFAULT NULL COMMENT '到期时间，NULL表示永久有效',
    UNIQUE KEY uk_user_resource (user_id, resource_id),
    INDEX idx_user_id (user_id),
    INDEX idx_resource_id (resource_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户已购资源记录表';

-- 9. 资源操作权限表
CREATE TABLE resource_permission (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    user_id         BIGINT          DEFAULT NULL COMMENT '用户ID（直接授权），关联 user_profile.id',
    role_id         BIGINT          DEFAULT NULL COMMENT '角色ID（角色授权），关联 role.id',
    resource_id     BIGINT          NOT NULL COMMENT '资源ID，关联 resource.id',
    action_code     VARCHAR(50)     NOT NULL COMMENT '操作代码：USE, MANAGE, VIEW, SHARE 等',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    CONSTRAINT chk_user_or_role CHECK (
        (user_id IS NOT NULL AND role_id IS NULL) OR
        (user_id IS NULL AND role_id IS NOT NULL)
    ),
    UNIQUE KEY uk_user_resource_action (user_id, resource_id, action_code),
    UNIQUE KEY uk_role_resource_action (role_id, resource_id, action_code),
    INDEX idx_resource_id (resource_id),
    INDEX idx_user_id (user_id),
    INDEX idx_role_id (role_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资源操作权限表';

-- 10. 会员套餐表 
CREATE TABLE membership_plan (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL COMMENT '套餐名称，如"月度会员"',
    duration_days   INT             NOT NULL COMMENT '有效天数，如30/90/365',
    original_price  DECIMAL(10,2)   NOT NULL COMMENT '原价',
    current_price   DECIMAL(10,2)   NOT NULL COMMENT '现价（可动态调整）',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '1启用，0禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员套餐表';

-- 11. 会员订单表
CREATE TABLE membership_order (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    user_id         BIGINT          NOT NULL COMMENT '用户ID，关联 user_profile.id',
    plan_id         BIGINT          NOT NULL COMMENT '套餐ID，关联 membership_plan.id',
    price_paid      DECIMAL(10,2)   NOT NULL COMMENT '实际支付金额',
    start_time      DATETIME        NOT NULL COMMENT '生效开始时间',
    end_time        DATETIME        NOT NULL COMMENT '生效结束时间',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '1有效，0退款/失效',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_user_id (user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会员购买记录表';

-- 12. 资源订单主表
CREATE TABLE resource_order (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键，内部订单ID',
    order_no        VARCHAR(32)     NOT NULL UNIQUE COMMENT '订单号',
    user_id         BIGINT          NOT NULL COMMENT '下单用户ID，关联 user_profile.id',
    total_price     DECIMAL(10,2)   NOT NULL COMMENT '订单总金额',
    pay_price       DECIMAL(10,2)   DEFAULT 0.00 COMMENT '实付金额',
    pay_method      VARCHAR(30)     DEFAULT NULL COMMENT '支付方式：ALIPAY, WECHAT, STRIPE 等',
    pay_time        DATETIME        DEFAULT NULL COMMENT '支付完成时间',
    status          TINYINT         NOT NULL DEFAULT 0 COMMENT '0待支付, 1已支付, 2已取消, 3已退款',
    refund_time     DATETIME        DEFAULT NULL COMMENT '退款时间',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_user_id (user_id),
    INDEX idx_status (status),
    INDEX idx_order_no (order_no)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资源订单主表';

-- 13. 资源订单明细表
CREATE TABLE resource_order_item (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    order_id        BIGINT          NOT NULL COMMENT '订单ID，关联 resource_order.id',
    resource_id     BIGINT          NOT NULL COMMENT '购买的资源ID，关联 resource.id',
    resource_title  VARCHAR(200)    NOT NULL COMMENT '资源名称快照',
    price           DECIMAL(10,2)   NOT NULL COMMENT '购买时的单价',
    quantity        INT             NOT NULL DEFAULT 1 COMMENT '数量',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    INDEX idx_order_id (order_id),
    INDEX idx_resource_id (resource_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资源订单明细表';


-- =============================================
-- 四、通用文件实体模块（4张）
-- =============================================

-- 14. 图片文件表
CREATE TABLE file_image (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    url             VARCHAR(500)    NOT NULL COMMENT '图片访问URL',
    hash            CHAR(64)        NOT NULL COMMENT 'SHA-256哈希值，用于去重',
    file_name       VARCHAR(255)    DEFAULT NULL COMMENT '文件名',
    file_size       BIGINT          DEFAULT NULL COMMENT '文件大小（字节）',
    width           INT             DEFAULT NULL COMMENT '宽度（像素）',
    height          INT             DEFAULT NULL COMMENT '高度（像素）',
    mime_type       VARCHAR(50)     DEFAULT NULL COMMENT 'MIME类型，如 image/png',
    source          VARCHAR(50)     NOT NULL DEFAULT 'LOCAL' COMMENT '图片来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方URL',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_hash (hash),
    INDEX idx_source (source),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='图片文件表';

-- 15. 文档文件表
CREATE TABLE file_document (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    url             VARCHAR(500)    NOT NULL COMMENT '文件访问URL',
    hash            CHAR(64)        NOT NULL COMMENT 'SHA-256哈希值，用于去重',
    file_name       VARCHAR(255)    DEFAULT NULL COMMENT '文件名',
    file_size       BIGINT          DEFAULT NULL COMMENT '文件大小（字节）',
    doc_type        VARCHAR(30)     NOT NULL DEFAULT 'MARKDOWN' COMMENT '文档类型：MARKDOWN, PDF, HTML, TXT',
    mime_type       VARCHAR(50)     DEFAULT NULL COMMENT 'MIME类型',
    source          VARCHAR(50)     NOT NULL DEFAULT 'LOCAL' COMMENT '文件来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方链接',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_hash (hash),
    INDEX idx_doc_type (doc_type),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='文档文件表';

-- 16. 应用文件表
CREATE TABLE file_app (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    url             VARCHAR(500)    NOT NULL COMMENT '文件访问URL',
    hash            CHAR(64)        NOT NULL COMMENT 'SHA-256哈希值，用于去重',
    file_name       VARCHAR(255)    DEFAULT NULL COMMENT '文件名',
    file_ext        VARCHAR(20)     DEFAULT NULL COMMENT '文件后缀，如 .exe, .dmg, .zip',
    file_size       BIGINT          DEFAULT NULL COMMENT '文件大小（字节）',
    file_version    VARCHAR(30)     DEFAULT NULL COMMENT '文件版本号，如 1.2.0',
    mime_type       VARCHAR(50)     DEFAULT NULL COMMENT 'MIME类型，如 application/zip',
    source          VARCHAR(50)     NOT NULL DEFAULT 'LOCAL' COMMENT '文件来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方链接',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_hash (hash),
    INDEX idx_file_ext (file_ext),
    INDEX idx_file_version (file_version),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用文件表';

-- 17. 视频文件表
CREATE TABLE file_video (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    url             VARCHAR(500)    NOT NULL COMMENT '文件访问URL',
    hash            CHAR(64)        NOT NULL COMMENT 'SHA-256哈希值，用于去重',
    file_name       VARCHAR(255)    DEFAULT NULL COMMENT '文件名',
    file_ext        VARCHAR(20)     DEFAULT NULL COMMENT '文件后缀，如 .mp4, .mov, .avi',
    file_size       BIGINT          DEFAULT NULL COMMENT '文件大小（字节）',
    duration        INT             DEFAULT NULL COMMENT '视频时长（秒）',
    bitrate         INT             DEFAULT NULL COMMENT '码率（kbps）',
    resolution      VARCHAR(20)     DEFAULT NULL COMMENT '分辨率，如 1920x1080',
    mime_type       VARCHAR(50)     DEFAULT NULL COMMENT 'MIME类型，如 video/mp4',
    source          VARCHAR(50)     NOT NULL DEFAULT 'LOCAL' COMMENT '文件来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方链接',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    UNIQUE KEY uk_hash (hash),
    INDEX idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频文件表';


-- =============================================
-- 五、资讯模块（9张）
-- =============================================

-- 18. 资讯表
CREATE TABLE news (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    resource_id     BIGINT          NOT NULL UNIQUE COMMENT '关联 resource.id',
    title           VARCHAR(200)    NOT NULL COMMENT '标题',
    author_id       BIGINT          NOT NULL COMMENT '作者用户ID，关联 user_profile.id',
    category_id     BIGINT          DEFAULT NULL COMMENT '分类ID，关联 news_category.id',
    summary         VARCHAR(500)    DEFAULT NULL COMMENT '摘要',
    content         LONGTEXT        DEFAULT NULL COMMENT '内联Markdown正文',
    source          VARCHAR(100)    DEFAULT NULL COMMENT '来源名称',
    source_url      VARCHAR(500)    DEFAULT NULL COMMENT '来源链接',
    reading_time    INT             DEFAULT NULL COMMENT '预估阅读时长（分钟）',
    is_recommended  TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否推荐',
    is_pinned       TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否置顶',
    allow_comment   TINYINT(1)      NOT NULL DEFAULT 1 COMMENT '是否允许评论',
    rating_score    DECIMAL(3,2)    NOT NULL DEFAULT 0.00 COMMENT '平均评分（0.00~5.00）',
    rating_count    INT             NOT NULL DEFAULT 0 COMMENT '评分人数',
    views           BIGINT          NOT NULL DEFAULT 0 COMMENT '浏览数',
    likes           BIGINT          NOT NULL DEFAULT 0 COMMENT '点赞数',
    favorites       BIGINT          NOT NULL DEFAULT 0 COMMENT '收藏数',
    comments_count  INT             NOT NULL DEFAULT 0 COMMENT '评论数',
    shares          BIGINT          NOT NULL DEFAULT 0 COMMENT '分享数',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1已发布，0草稿，2已下线',
    publish_date    DATETIME        DEFAULT NULL COMMENT '发布时间',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_resource (resource_id),
    INDEX idx_author (author_id),
    INDEX idx_category (category_id),
    INDEX idx_status (status),
    INDEX idx_publish_date (publish_date),
    INDEX idx_recommended (is_recommended, status, publish_date),
    INDEX idx_pinned (is_pinned, status, publish_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯表';

-- 19. 资讯分类表
CREATE TABLE news_category (
    id          BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name        VARCHAR(50)  NOT NULL UNIQUE COMMENT '分类名称（如 AI资讯、技术前沿）',
    description VARCHAR(200) DEFAULT NULL COMMENT '分类描述',
    sort_order  INT          DEFAULT 0 COMMENT '排序权重',
    status      TINYINT      NOT NULL DEFAULT 1 COMMENT '1启用，0禁用',
    created_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯分类表';

-- 20. 资讯标签表
CREATE TABLE news_tag (
    id          BIGINT       NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name        VARCHAR(50)  NOT NULL UNIQUE COMMENT '标签名称',
    description VARCHAR(200) DEFAULT NULL COMMENT '标签描述',
    created_time DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯标签表';

-- 21. 资讯标签关联表
CREATE TABLE news_tag_rel (
    id          BIGINT NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    news_id     BIGINT NOT NULL COMMENT '资讯ID，关联 news.id',
    tag_id      BIGINT NOT NULL COMMENT '标签ID，关联 news_tag.id',
    UNIQUE KEY uk_news_tag (news_id, tag_id),
    INDEX idx_tag_id (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯标签关联表';

-- 22. 资讯图片关联表
CREATE TABLE news_image_rel (
    id          BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    news_id     BIGINT      NOT NULL COMMENT '资讯ID，关联 news.id',
    image_id    BIGINT      NOT NULL COMMENT '图片ID，关联 file_image.id',
    purpose     VARCHAR(20) NOT NULL DEFAULT 'COVER' COMMENT '关联目的：COVER-封面, ILLUSTRATION-插图',
    created_time DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_news_image (news_id, image_id, purpose),
    INDEX idx_image (image_id),
    INDEX idx_news (news_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯图片关联表';

-- 23. 资讯文档关联表
CREATE TABLE news_document_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    news_id         BIGINT          NOT NULL COMMENT '资讯ID，关联 news.id',
    doc_file_id     BIGINT          NOT NULL COMMENT '文档文件ID，关联 file_document.id',
    purpose         VARCHAR(30)     NOT NULL DEFAULT 'CONTENT' COMMENT '关联目的：CONTENT-正文, ATTACHMENT-附件',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_news_doc_purpose (news_id, doc_file_id, purpose),
    INDEX idx_doc_file (doc_file_id),
    INDEX idx_news (news_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯文档关联表';

-- 24. 资讯评论表
CREATE TABLE news_comment (
    id                BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    news_id           BIGINT      NOT NULL COMMENT '资讯ID，关联 news.id',
    user_id           BIGINT      NOT NULL COMMENT '评论用户ID，关联 user_profile.id',
    parent_id         BIGINT      DEFAULT NULL COMMENT '父评论ID，关联 news_comment.id',
    reply_to_user_id  BIGINT      DEFAULT NULL COMMENT '被回复用户ID',
    reply_to_user_name VARCHAR(50) DEFAULT NULL COMMENT '被回复用户昵称',
    content           TEXT        NOT NULL COMMENT '评论内容',
    likes             INT         NOT NULL DEFAULT 0 COMMENT '点赞数',
    dislikes          INT         NOT NULL DEFAULT 0 COMMENT '踩数',
    status            TINYINT     NOT NULL DEFAULT 1 COMMENT '1正常，0隐藏/删除',
    created_time      DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_news_status (news_id, status),
    INDEX idx_user (user_id),
    INDEX idx_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯评论表';

-- 25. 资讯评论图片关联表
CREATE TABLE news_comment_image_rel (
    id          BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    comment_id  BIGINT      NOT NULL COMMENT '评论ID，关联 news_comment.id',
    image_id    BIGINT      NOT NULL COMMENT '图片ID，关联 file_image.id',
    created_time DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_comment_image (comment_id, image_id),
    INDEX idx_image (image_id),
    INDEX idx_comment (comment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='资讯评论图片关联表';


-- =============================================
-- 六、应用模块（9张）
-- =============================================

-- 26. 应用表
CREATE TABLE app (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    resource_id     BIGINT          NOT NULL UNIQUE COMMENT '关联 resource.id',
    name            VARCHAR(100)    NOT NULL COMMENT '应用名称',
    description     VARCHAR(500)    DEFAULT NULL COMMENT '应用描述（简短）',
    sub_title       VARCHAR(200)    DEFAULT NULL COMMENT '副标题/宣传语',
    icon_image_id   BIGINT          DEFAULT NULL COMMENT '应用图标图片ID，关联 file_image.id',
    category_id     BIGINT          DEFAULT NULL COMMENT '应用分类ID，关联 app_category.id',
    author_id       BIGINT          DEFAULT NULL COMMENT '上传者/作者用户ID，关联 user_profile.id',
    developer       VARCHAR(200)    DEFAULT NULL COMMENT '开发人员（名称或逗号分隔多人）',
    file_size       BIGINT          DEFAULT NULL COMMENT '安装包大小（字节）',
    version         VARCHAR(30)     DEFAULT NULL COMMENT '当前版本号',
    app_type        VARCHAR(30)     NOT NULL DEFAULT 'DESKTOP' COMMENT '应用类型：DESKTOP, WEB, MOBILE',
    platform        VARCHAR(100)    DEFAULT NULL COMMENT '支持平台，逗号分隔',
    min_requirements TEXT          DEFAULT NULL COMMENT '最低配置要求',
    install_guide   TEXT            DEFAULT NULL COMMENT '安装说明',
    changelog       TEXT            DEFAULT NULL COMMENT '更新日志',
    github_url      VARCHAR(500)    DEFAULT NULL COMMENT 'GitHub 仓库地址',
    gitee_url       VARCHAR(500)    DEFAULT NULL COMMENT 'Gitee 仓库地址',
    other_repo_url  VARCHAR(500)    DEFAULT NULL COMMENT '其他仓库链接',
    doc_content     TEXT            DEFAULT NULL COMMENT '应用文档内容（内联Markdown）',
    license_type    VARCHAR(30)     DEFAULT 'COMMERCIAL' COMMENT '授权类型',
    is_recommended  TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否推荐',
    is_top          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否置顶',
    is_new          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否最新',
    sort_order      INT             DEFAULT 0 COMMENT '排序权重',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_resource (resource_id),
    INDEX idx_category (category_id),
    INDEX idx_author (author_id),
    INDEX idx_app_type (app_type),
    INDEX idx_status (status),
    INDEX idx_recommended (is_recommended, status),
    INDEX idx_top (is_top, status),
    INDEX idx_new (is_new, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用表';

-- 27. 应用分类表
CREATE TABLE app_category (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL UNIQUE COMMENT '分类名称（如系统工具、教学工具、AI工具）',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '分类描述',
    icon            VARCHAR(255)    DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
    sort_order      INT             DEFAULT 0 COMMENT '排序权重',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用分类表';

-- 28. 应用标签表
CREATE TABLE app_tag (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL UNIQUE COMMENT '标签名称',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '标签描述',
    icon            VARCHAR(255)    DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用标签表';

-- 29. 应用标签关联表
CREATE TABLE app_tag_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    app_id          BIGINT          NOT NULL COMMENT '应用ID，关联 app.id',
    tag_id          BIGINT          NOT NULL COMMENT '标签ID，关联 app_tag.id',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_app_tag (app_id, tag_id),
    INDEX idx_tag_id (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用标签关联表';

-- 30. 应用Banner表
CREATE TABLE app_banner (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    app_id          BIGINT          NOT NULL COMMENT '应用ID，关联 app.id',
    title           VARCHAR(200)    DEFAULT NULL COMMENT 'Banner标题',
    description     VARCHAR(500)    DEFAULT NULL COMMENT 'Banner描述',
    image_id        BIGINT          DEFAULT NULL COMMENT 'Banner图片ID，关联 file_image.id',
    sort_order      INT             DEFAULT 0 COMMENT '排序顺序',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_app (app_id),
    INDEX idx_image (image_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用Banner表';

-- 31. 应用功能亮点表
CREATE TABLE app_pictorial (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    app_id          BIGINT          NOT NULL COMMENT '应用ID，关联 app.id',
    title           VARCHAR(200)    NOT NULL COMMENT '亮点标题',
    description     VARCHAR(500)    DEFAULT NULL COMMENT '亮点描述',
    animation       VARCHAR(30)     DEFAULT NULL COMMENT '动画类型：fadeRight, fadeUp, fadeLeft, zoomIn',
    sort_order      INT             DEFAULT 0 COMMENT '排序顺序',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
    INDEX idx_app (app_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用功能亮点表';

-- 32. 应用功能亮点图片关联表
CREATE TABLE app_pictorial_image_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    pictorial_id    BIGINT          NOT NULL COMMENT '亮点ID，关联 app_pictorial.id',
    image_id        BIGINT          NOT NULL COMMENT '图片ID，关联 file_image.id',
    sort_order      INT             DEFAULT 0 COMMENT '排序顺序',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_pictorial_image (pictorial_id, image_id),
    INDEX idx_image (image_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用功能亮点图片关联表';

-- 33. 应用文件关联表
CREATE TABLE app_file_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    app_id          BIGINT          NOT NULL COMMENT '应用ID，关联 app.id',
    file_id         BIGINT          NOT NULL COMMENT '安装包文件ID，关联 file_app.id',
    purpose         VARCHAR(30)     NOT NULL DEFAULT 'INSTALLER' COMMENT '用途：INSTALLER-主安装包, PATCH-补丁包, OFFLINE_DATA-离线数据包, DEPENDENCY-依赖包',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_app_file_purpose (app_id, file_id, purpose),
    INDEX idx_file (file_id),
    INDEX idx_app (app_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用文件关联表';

-- 34. 应用文档关联表
CREATE TABLE app_document_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    app_id          BIGINT          NOT NULL COMMENT '应用ID，关联 app.id',
    doc_file_id     BIGINT          NOT NULL COMMENT '文档文件ID，关联 file_document.id',
    purpose         VARCHAR(30)     NOT NULL DEFAULT 'MANUAL' COMMENT '用途：MANUAL-使用手册, CHANGELOG-更新日志, FAQ-常见问题, API_DOC-接口文档',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_app_doc_purpose (app_id, doc_file_id, purpose),
    INDEX idx_doc_file (doc_file_id),
    INDEX idx_app (app_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='应用文档关联表';


-- =============================================
-- 七、视频模块（9张）
-- =============================================

-- 35. 视频表
CREATE TABLE video (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    resource_id     BIGINT          NOT NULL UNIQUE COMMENT '关联 resource.id',
    title           VARCHAR(200)    NOT NULL COMMENT '视频标题',
    summary         VARCHAR(500)    DEFAULT NULL COMMENT '视频摘要（列表展示用）',
    description     VARCHAR(500)    DEFAULT NULL COMMENT '视频描述',
    author_id       BIGINT          NOT NULL COMMENT '作者用户ID，关联 user_profile.id',
    category_id     BIGINT          DEFAULT NULL COMMENT '视频分类ID，关联 video_category.id',
    duration        INT             DEFAULT NULL COMMENT '视频时长（秒）',
    doc_content     TEXT            DEFAULT NULL COMMENT '视频介绍文档内容（内联Markdown）',
    is_hot          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否热门：0否，1是',
    is_recommended  TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否推荐：0否，1是',
    is_new          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否最新：0否，1是',
    is_top          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
    repost_allow    TINYINT(1)      NOT NULL DEFAULT 1 COMMENT '是否允许转载：0否，1是',
    sort_order      INT             DEFAULT 0 COMMENT '排序权重（越大越靠前）',
    rating_score    DECIMAL(3,2)    NOT NULL DEFAULT 0.00 COMMENT '平均评分（0.00~5.00）',
    rating_count    INT             NOT NULL DEFAULT 0 COMMENT '评分人数',
    play_count      BIGINT          NOT NULL DEFAULT 0 COMMENT '播放次数',
    like_count      BIGINT          NOT NULL DEFAULT 0 COMMENT '点赞数',
    favorite_count  BIGINT          NOT NULL DEFAULT 0 COMMENT '收藏数',
    comment_count   INT             NOT NULL DEFAULT 0 COMMENT '评论数',
    share_count     BIGINT          NOT NULL DEFAULT 0 COMMENT '分享数',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
    publish_time    DATETIME        DEFAULT NULL COMMENT '发布时间',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_resource (resource_id),
    INDEX idx_author (author_id),
    INDEX idx_category (category_id),
    INDEX idx_status (status),
    INDEX idx_hot (is_hot, status),
    INDEX idx_recommended (is_recommended, status),
    INDEX idx_new (is_new, status),
    INDEX idx_top (is_top, status),
    INDEX idx_publish_time (publish_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频表';

-- 36. 视频分类表
CREATE TABLE video_category (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL UNIQUE COMMENT '分类名称（如 AI教程、前端开发）',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '分类描述',
    icon            VARCHAR(255)    DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
    sort_order      INT             DEFAULT 0 COMMENT '排序权重',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频分类表';

-- 37. 视频标签表
CREATE TABLE video_tag (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL UNIQUE COMMENT '标签名称',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '标签描述',
    icon            VARCHAR(255)    DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频标签表';

-- 38. 视频标签关联表
CREATE TABLE video_tag_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    video_id        BIGINT          NOT NULL COMMENT '视频ID，关联 video.id',
    tag_id          BIGINT          NOT NULL COMMENT '标签ID，关联 video_tag.id',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_video_tag (video_id, tag_id),
    INDEX idx_tag (tag_id),
    INDEX idx_video (video_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频标签关联表';

-- 39. 视频封面图片关联表
CREATE TABLE video_cover_image_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    video_id        BIGINT          NOT NULL COMMENT '视频ID，关联 video.id',
    image_id        BIGINT          NOT NULL COMMENT '封面图片ID，关联 file_image.id',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_video_cover (video_id, image_id),
    INDEX idx_image (image_id),
    INDEX idx_video (video_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频封面图片关联表';

-- 40. 视频文件关联表
CREATE TABLE video_file_rel (
    id              BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    video_id        BIGINT      NOT NULL COMMENT '视频ID，关联 video.id',
    file_id         BIGINT      NOT NULL COMMENT '视频文件ID，关联 file_video.id',
    purpose         VARCHAR(30) NOT NULL DEFAULT 'MAIN' COMMENT '关联目的：MAIN-主视频, PREVIEW-预览片段, SUBTITLE-字幕',
    created_time    DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_video_file_purpose (video_id, file_id, purpose),
    INDEX idx_file (file_id),
    INDEX idx_video (video_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频文件关联表';

-- 41. 视频文档关联表
CREATE TABLE video_document_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    video_id        BIGINT          NOT NULL COMMENT '视频ID，关联 video.id',
    doc_file_id     BIGINT          NOT NULL COMMENT '文档文件ID，关联 file_document.id',
    purpose         VARCHAR(30)     NOT NULL DEFAULT 'INTRODUCTION' COMMENT '关联目的：INTRODUCTION-视频介绍, SCRIPT-视频脚本, SUBTITLE-字幕文件',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
    UNIQUE KEY uk_video_doc_purpose (video_id, doc_file_id, purpose),
    INDEX idx_doc_file (doc_file_id),
    INDEX idx_video (video_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频文档关联表';

-- 42. 视频评论表
CREATE TABLE video_comment (
    id                BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    video_id          BIGINT      NOT NULL COMMENT '视频ID，关联 video.id',
    user_id           BIGINT      NOT NULL COMMENT '评论用户ID，关联 user_profile.id',
    parent_id         BIGINT      DEFAULT NULL COMMENT '父评论ID，支持回复，关联 video_comment.id',
    reply_to_user_id  BIGINT      DEFAULT NULL COMMENT '被回复用户ID',
    reply_to_user_name VARCHAR(50) DEFAULT NULL COMMENT '被回复用户昵称',
    content           TEXT        NOT NULL COMMENT '评论内容',
    likes             INT         NOT NULL DEFAULT 0 COMMENT '点赞数',
    dislikes          INT         NOT NULL DEFAULT 0 COMMENT '踩数',
    status            TINYINT     NOT NULL DEFAULT 1 COMMENT '1正常，0隐藏/删除',
    created_time      DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_video_status (video_id, status),
    INDEX idx_user (user_id),
    INDEX idx_parent (parent_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频评论表';

-- 43. 视频评论图片关联表
CREATE TABLE video_comment_image_rel (
    id          BIGINT      NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    comment_id  BIGINT      NOT NULL COMMENT '评论ID，关联 video_comment.id',
    image_id    BIGINT      NOT NULL COMMENT '图片ID，关联 file_image.id',
    created_time DATETIME   NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_vc_image (comment_id, image_id),
    INDEX idx_image (image_id),
    INDEX idx_comment (comment_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='视频评论图片关联表';


-- =============================================
-- 八、网站工具模块（6张）
-- =============================================

-- 44. 网站工具表
CREATE TABLE web (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    resource_id     BIGINT          NOT NULL UNIQUE COMMENT '关联 resource.id',
    name            VARCHAR(100)    NOT NULL COMMENT '工具名称',
    description     VARCHAR(500)    DEFAULT NULL COMMENT '工具描述（简短）',
    sub_title       VARCHAR(200)    DEFAULT NULL COMMENT '副标题/宣传语',
    category_id     BIGINT          DEFAULT NULL COMMENT '分类ID，关联 web_category.id',
    url             VARCHAR(500)    NOT NULL COMMENT '工具访问地址',
    doc_content     TEXT            DEFAULT NULL COMMENT '工具文档内容（内联Markdown）',
    is_recommended  TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否推荐：0否，1是',
    is_top          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
    is_new          TINYINT(1)      NOT NULL DEFAULT 0 COMMENT '是否最新：0否，1是',
    sort_order      INT             DEFAULT 0 COMMENT '排序权重（越大越靠前）',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_resource (resource_id),
    INDEX idx_category (category_id),
    INDEX idx_status (status),
    INDEX idx_recommended (is_recommended, status),
    INDEX idx_top (is_top, status),
    INDEX idx_new (is_new, status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='网站工具表';

-- 45. 网站分类表
CREATE TABLE web_category (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL UNIQUE COMMENT '分类名称（如格式转换、图片处理、文本工具）',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '分类描述',
    icon            VARCHAR(255)    DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
    sort_order      INT             DEFAULT 0 COMMENT '排序权重',
    status          TINYINT         NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='网站分类表';

-- 46. 网站标签表
CREATE TABLE web_tag (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    name            VARCHAR(50)     NOT NULL UNIQUE COMMENT '标签名称',
    description     VARCHAR(200)    DEFAULT NULL COMMENT '标签描述',
    icon            VARCHAR(255)    DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_time    DATETIME        DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='网站标签表';

-- 47. 网站标签关联表
CREATE TABLE web_tag_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    web_id          BIGINT          NOT NULL COMMENT '工具ID，关联 web.id',
    tag_id          BIGINT          NOT NULL COMMENT '标签ID，关联 web_tag.id',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_web_tag (web_id, tag_id),
    INDEX idx_tag (tag_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='网站标签关联表';

-- 48. 网站图片关联表
CREATE TABLE web_image_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    web_id          BIGINT          NOT NULL COMMENT '工具ID，关联 web.id',
    image_id        BIGINT          NOT NULL COMMENT '图片ID，关联 file_image.id',
    purpose         VARCHAR(30)     NOT NULL DEFAULT 'SCREENSHOT' COMMENT '关联目的：ICON-图标, SCREENSHOT-截图',
    sort_order      INT             DEFAULT 0 COMMENT '排序（截图可排序）',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_web_image_purpose (web_id, image_id, purpose),
    INDEX idx_image (image_id),
    INDEX idx_web (web_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='网站图片关联表';

-- 49. 网站文档关联表
CREATE TABLE web_document_rel (
    id              BIGINT          NOT NULL AUTO_INCREMENT PRIMARY KEY COMMENT '主键',
    web_id          BIGINT          NOT NULL COMMENT '工具ID，关联 web.id',
    doc_file_id     BIGINT          NOT NULL COMMENT '文档文件ID，关联 file_document.id',
    purpose         VARCHAR(30)     NOT NULL DEFAULT 'MANUAL' COMMENT '关联目的：MANUAL-使用手册, FAQ-常见问题',
    created_time    DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_web_doc_purpose (web_id, doc_file_id, purpose),
    INDEX idx_doc_file (doc_file_id),
    INDEX idx_web (web_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='网站文档关联表';