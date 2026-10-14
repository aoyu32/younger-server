/*
 Navicat Premium Dump SQL

 Source Server         : aoyu-mysql
 Source Server Type    : MySQL
 Source Server Version : 80030 (8.0.30)
 Source Host           : localhost:3306
 Source Schema         : younger

 Target Server Type    : MySQL
 Target Server Version : 80030 (8.0.30)
 File Encoding         : 65001

 Date: 14/10/2026 11:05:27
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for app
-- ----------------------------
DROP TABLE IF EXISTS `app`;
CREATE TABLE `app`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `resource_id` bigint NOT NULL COMMENT '关联 resource.id',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '应用名称',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '应用描述（简短）',
  `sub_title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '副标题/宣传语',
  `icon_image_id` bigint NULL DEFAULT NULL COMMENT '应用图标图片ID，关联 file_image.id',
  `category_id` bigint NULL DEFAULT NULL COMMENT '应用分类ID，关联 app_category.id',
  `author_id` bigint NULL DEFAULT NULL COMMENT '上传者/作者用户ID，关联 user_profile.id',
  `developer` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '开发人员（名称或逗号分隔多人）',
  `file_size` bigint NULL DEFAULT NULL COMMENT '安装包大小（字节）',
  `version` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '当前版本号',
  `app_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'DESKTOP' COMMENT '应用类型：DESKTOP, WEB, MOBILE',
  `platform` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '支持平台，逗号分隔',
  `min_requirements` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '最低配置要求',
  `install_guide` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '安装说明',
  `changelog` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '更新日志',
  `github_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'GitHub 仓库地址',
  `gitee_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Gitee 仓库地址',
  `other_repo_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '其他仓库链接',
  `doc_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '应用文档内容（内联Markdown）',
  `license_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'COMMERCIAL' COMMENT '授权类型',
  `is_recommended` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否推荐',
  `is_top` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否置顶',
  `is_new` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否最新',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `resource_id`(`resource_id` ASC) USING BTREE,
  INDEX `idx_resource`(`resource_id` ASC) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_author`(`author_id` ASC) USING BTREE,
  INDEX `idx_app_type`(`app_type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_recommended`(`is_recommended` ASC, `status` ASC) USING BTREE,
  INDEX `idx_top`(`is_top` ASC, `status` ASC) USING BTREE,
  INDEX `idx_new`(`is_new` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_banner
-- ----------------------------
DROP TABLE IF EXISTS `app_banner`;
CREATE TABLE `app_banner`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `app_id` bigint NOT NULL COMMENT '应用ID，关联 app.id',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Banner标题',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'Banner描述',
  `image_id` bigint NULL DEFAULT NULL COMMENT 'Banner图片ID，关联 file_image.id',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_app`(`app_id` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用Banner表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_category
-- ----------------------------
DROP TABLE IF EXISTS `app_category`;
CREATE TABLE `app_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称（如系统工具、教学工具、AI工具）',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分类描述',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_document_rel
-- ----------------------------
DROP TABLE IF EXISTS `app_document_rel`;
CREATE TABLE `app_document_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `app_id` bigint NOT NULL COMMENT '应用ID，关联 app.id',
  `doc_file_id` bigint NOT NULL COMMENT '文档文件ID，关联 file_document.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MANUAL' COMMENT '用途：MANUAL-使用手册, CHANGELOG-更新日志, FAQ-常见问题, API_DOC-接口文档',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_app_doc_purpose`(`app_id` ASC, `doc_file_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_doc_file`(`doc_file_id` ASC) USING BTREE,
  INDEX `idx_app`(`app_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用文档关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_file_rel
-- ----------------------------
DROP TABLE IF EXISTS `app_file_rel`;
CREATE TABLE `app_file_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `app_id` bigint NOT NULL COMMENT '应用ID，关联 app.id',
  `file_id` bigint NOT NULL COMMENT '安装包文件ID，关联 file_app.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INSTALLER' COMMENT '用途：INSTALLER-主安装包, PATCH-补丁包, OFFLINE_DATA-离线数据包, DEPENDENCY-依赖包',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_app_file_purpose`(`app_id` ASC, `file_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_file`(`file_id` ASC) USING BTREE,
  INDEX `idx_app`(`app_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用文件关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_pictorial
-- ----------------------------
DROP TABLE IF EXISTS `app_pictorial`;
CREATE TABLE `app_pictorial`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `app_id` bigint NOT NULL COMMENT '应用ID，关联 app.id',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '亮点标题',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '亮点描述',
  `animation` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '动画类型：fadeRight, fadeUp, fadeLeft, zoomIn',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_app`(`app_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用功能亮点表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_pictorial_image_rel
-- ----------------------------
DROP TABLE IF EXISTS `app_pictorial_image_rel`;
CREATE TABLE `app_pictorial_image_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `pictorial_id` bigint NOT NULL COMMENT '亮点ID，关联 app_pictorial.id',
  `image_id` bigint NOT NULL COMMENT '图片ID，关联 file_image.id',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序顺序',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_pictorial_image`(`pictorial_id` ASC, `image_id` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用功能亮点图片关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_tag
-- ----------------------------
DROP TABLE IF EXISTS `app_tag`;
CREATE TABLE `app_tag`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标签名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '标签描述',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用标签表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for app_tag_rel
-- ----------------------------
DROP TABLE IF EXISTS `app_tag_rel`;
CREATE TABLE `app_tag_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `app_id` bigint NOT NULL COMMENT '应用ID，关联 app.id',
  `tag_id` bigint NOT NULL COMMENT '标签ID，关联 app_tag.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_app_tag`(`app_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_tag_id`(`tag_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用标签关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for file_app
-- ----------------------------
DROP TABLE IF EXISTS `file_app`;
CREATE TABLE `file_app`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '文件访问URL',
  `hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SHA-256哈希值，用于去重',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件名',
  `file_ext` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件后缀，如 .exe, .dmg, .zip',
  `file_size` bigint NULL DEFAULT NULL COMMENT '文件大小（字节）',
  `file_version` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件版本号，如 1.2.0',
  `mime_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'MIME类型，如 application/zip',
  `source` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LOCAL' COMMENT '文件来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方链接',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_hash`(`hash` ASC) USING BTREE,
  INDEX `idx_file_ext`(`file_ext` ASC) USING BTREE,
  INDEX `idx_file_version`(`file_version` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '应用文件表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for file_document
-- ----------------------------
DROP TABLE IF EXISTS `file_document`;
CREATE TABLE `file_document`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '文件访问URL',
  `hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SHA-256哈希值，用于去重',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件名',
  `file_size` bigint NULL DEFAULT NULL COMMENT '文件大小（字节）',
  `doc_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MARKDOWN' COMMENT '文档类型：MARKDOWN, PDF, HTML, TXT',
  `mime_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'MIME类型',
  `source` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LOCAL' COMMENT '文件来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方链接',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_hash`(`hash` ASC) USING BTREE,
  INDEX `idx_doc_type`(`doc_type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '文档文件表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for file_image
-- ----------------------------
DROP TABLE IF EXISTS `file_image`;
CREATE TABLE `file_image`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '图片访问URL',
  `hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SHA-256哈希值，用于去重',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件名',
  `file_size` bigint NULL DEFAULT NULL COMMENT '文件大小（字节）',
  `width` int NULL DEFAULT NULL COMMENT '宽度（像素）',
  `height` int NULL DEFAULT NULL COMMENT '高度（像素）',
  `mime_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'MIME类型，如 image/png',
  `source` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LOCAL' COMMENT '图片来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方URL',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_hash`(`hash` ASC) USING BTREE,
  INDEX `idx_source`(`source` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '图片文件表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for file_video
-- ----------------------------
DROP TABLE IF EXISTS `file_video`;
CREATE TABLE `file_video`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '文件访问URL',
  `hash` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT 'SHA-256哈希值，用于去重',
  `file_name` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件名',
  `file_ext` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '文件后缀，如 .mp4, .mov, .avi',
  `file_size` bigint NULL DEFAULT NULL COMMENT '文件大小（字节）',
  `duration` int NULL DEFAULT NULL COMMENT '视频时长（秒）',
  `bitrate` int NULL DEFAULT NULL COMMENT '码率（kbps）',
  `resolution` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分辨率，如 1920x1080',
  `mime_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'MIME类型，如 video/mp4',
  `source` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'LOCAL' COMMENT '文件来源：LOCAL-本地/对象存储，THIRD_PARTY_URL-第三方链接',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1-启用，0-禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_hash`(`hash` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频文件表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for membership_order
-- ----------------------------
DROP TABLE IF EXISTS `membership_order`;
CREATE TABLE `membership_order`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID，关联 user_profile.id',
  `plan_id` bigint NOT NULL COMMENT '套餐ID，关联 membership_plan.id',
  `price_paid` decimal(10, 2) NOT NULL COMMENT '实际支付金额',
  `start_time` datetime NOT NULL COMMENT '生效开始时间',
  `end_time` datetime NOT NULL COMMENT '生效结束时间',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1有效，0退款/失效',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '会员购买记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for membership_plan
-- ----------------------------
DROP TABLE IF EXISTS `membership_plan`;
CREATE TABLE `membership_plan`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '套餐名称，如\"月度会员\"',
  `duration_days` int NOT NULL COMMENT '有效天数，如30/90/365',
  `original_price` decimal(10, 2) NOT NULL COMMENT '原价',
  `current_price` decimal(10, 2) NOT NULL COMMENT '现价（可动态调整）',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '会员套餐表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news
-- ----------------------------
DROP TABLE IF EXISTS `news`;
CREATE TABLE `news`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `resource_id` bigint NOT NULL COMMENT '关联 resource.id',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标题',
  `author_id` bigint NOT NULL COMMENT '作者用户ID，关联 user_profile.id',
  `category_id` bigint NULL DEFAULT NULL COMMENT '分类ID，关联 news_category.id',
  `summary` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '摘要',
  `content` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '内联Markdown正文',
  `source` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '来源名称',
  `source_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '来源链接',
  `reading_time` int NULL DEFAULT NULL COMMENT '预估阅读时长（分钟）',
  `is_recommended` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否推荐',
  `is_pinned` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否置顶',
  `allow_comment` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否允许评论',
  `rating_score` decimal(3, 2) NOT NULL DEFAULT 0.00 COMMENT '平均评分（0.00~5.00）',
  `rating_count` int NOT NULL DEFAULT 0 COMMENT '评分人数',
  `views` bigint NOT NULL DEFAULT 0 COMMENT '浏览数',
  `likes` bigint NOT NULL DEFAULT 0 COMMENT '点赞数',
  `favorites` bigint NOT NULL DEFAULT 0 COMMENT '收藏数',
  `comments_count` int NOT NULL DEFAULT 0 COMMENT '评论数',
  `shares` bigint NOT NULL DEFAULT 0 COMMENT '分享数',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1已发布，0草稿，2已下线',
  `publish_date` datetime NULL DEFAULT NULL COMMENT '发布时间',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `resource_id`(`resource_id` ASC) USING BTREE,
  INDEX `idx_resource`(`resource_id` ASC) USING BTREE,
  INDEX `idx_author`(`author_id` ASC) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_publish_date`(`publish_date` ASC) USING BTREE,
  INDEX `idx_recommended`(`is_recommended` ASC, `status` ASC, `publish_date` ASC) USING BTREE,
  INDEX `idx_pinned`(`is_pinned` ASC, `status` ASC, `publish_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_category
-- ----------------------------
DROP TABLE IF EXISTS `news_category`;
CREATE TABLE `news_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称（如 AI资讯、技术前沿）',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分类描述',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_comment
-- ----------------------------
DROP TABLE IF EXISTS `news_comment`;
CREATE TABLE `news_comment`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `news_id` bigint NOT NULL COMMENT '资讯ID，关联 news.id',
  `user_id` bigint NOT NULL COMMENT '评论用户ID，关联 user_profile.id',
  `parent_id` bigint NULL DEFAULT NULL COMMENT '父评论ID，关联 news_comment.id',
  `reply_to_user_id` bigint NULL DEFAULT NULL COMMENT '被回复用户ID',
  `reply_to_user_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '被回复用户昵称',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '评论内容',
  `likes` int NOT NULL DEFAULT 0 COMMENT '点赞数',
  `dislikes` int NOT NULL DEFAULT 0 COMMENT '踩数',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1正常，0隐藏/删除',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_news_status`(`news_id` ASC, `status` ASC) USING BTREE,
  INDEX `idx_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯评论表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_comment_image_rel
-- ----------------------------
DROP TABLE IF EXISTS `news_comment_image_rel`;
CREATE TABLE `news_comment_image_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `comment_id` bigint NOT NULL COMMENT '评论ID，关联 news_comment.id',
  `image_id` bigint NOT NULL COMMENT '图片ID，关联 file_image.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_comment_image`(`comment_id` ASC, `image_id` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE,
  INDEX `idx_comment`(`comment_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯评论图片关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_document_rel
-- ----------------------------
DROP TABLE IF EXISTS `news_document_rel`;
CREATE TABLE `news_document_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `news_id` bigint NOT NULL COMMENT '资讯ID，关联 news.id',
  `doc_file_id` bigint NOT NULL COMMENT '文档文件ID，关联 file_document.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CONTENT' COMMENT '关联目的：CONTENT-正文, ATTACHMENT-附件',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_news_doc_purpose`(`news_id` ASC, `doc_file_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_doc_file`(`doc_file_id` ASC) USING BTREE,
  INDEX `idx_news`(`news_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯文档关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_image_rel
-- ----------------------------
DROP TABLE IF EXISTS `news_image_rel`;
CREATE TABLE `news_image_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `news_id` bigint NOT NULL COMMENT '资讯ID，关联 news.id',
  `image_id` bigint NOT NULL COMMENT '图片ID，关联 file_image.id',
  `purpose` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'COVER' COMMENT '关联目的：COVER-封面, ILLUSTRATION-插图',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_news_image`(`news_id` ASC, `image_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE,
  INDEX `idx_news`(`news_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯图片关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_tag
-- ----------------------------
DROP TABLE IF EXISTS `news_tag`;
CREATE TABLE `news_tag`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标签名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '标签描述',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯标签表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_tag_rel
-- ----------------------------
DROP TABLE IF EXISTS `news_tag_rel`;
CREATE TABLE `news_tag_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `news_id` bigint NOT NULL COMMENT '资讯ID，关联 news.id',
  `tag_id` bigint NOT NULL COMMENT '标签ID，关联 news_tag.id',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_news_tag`(`news_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_tag_id`(`tag_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯标签关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for permission
-- ----------------------------
DROP TABLE IF EXISTS `permission`;
CREATE TABLE `permission`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `perm_code` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '权限标识：如 user:list, video:upload, resource:manage',
  `perm_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '权限名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '权限描述',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `perm_code`(`perm_code` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '权限标识表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for resource
-- ----------------------------
DROP TABLE IF EXISTS `resource`;
CREATE TABLE `resource`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，全局唯一资源ID',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '资源名称',
  `category` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '资源分类：DESKTOP_APP, WEB_APP, AI_NEWS, VIDEO_COURSE, WEB_TOOL',
  `type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '付费类型：FREE, PAID, VIP',
  `sellable` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否可单独付费：1可单买，0不可单独付费（只能跟随组付费）',
  `original_price` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '原价',
  `current_price` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '现价',
  `free_start_time` datetime NULL DEFAULT NULL COMMENT '限时免费开始时间',
  `free_end_time` datetime NULL DEFAULT NULL COMMENT '限时免费结束时间',
  `description` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '资源描述',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1上架，0下架',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category`(`category` ASC) USING BTREE,
  INDEX `idx_type`(`type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_sellable`(`sellable` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资源主表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for resource_order
-- ----------------------------
DROP TABLE IF EXISTS `resource_order`;
CREATE TABLE `resource_order`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键，内部订单ID',
  `order_no` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订单号',
  `user_id` bigint NOT NULL COMMENT '下单用户ID，关联 user_profile.id',
  `total_price` decimal(10, 2) NOT NULL COMMENT '订单总金额',
  `pay_price` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '实付金额',
  `pay_method` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '支付方式：ALIPAY, WECHAT, STRIPE 等',
  `pay_time` datetime NULL DEFAULT NULL COMMENT '支付完成时间',
  `status` tinyint NOT NULL DEFAULT 0 COMMENT '0待支付, 1已支付, 2已取消, 3已退款',
  `refund_time` datetime NULL DEFAULT NULL COMMENT '退款时间',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `order_no`(`order_no` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_order_no`(`order_no` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资源订单主表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for resource_order_item
-- ----------------------------
DROP TABLE IF EXISTS `resource_order_item`;
CREATE TABLE `resource_order_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `order_id` bigint NOT NULL COMMENT '订单ID，关联 resource_order.id',
  `resource_id` bigint NOT NULL COMMENT '购买的资源ID，关联 resource.id',
  `resource_title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '资源名称快照',
  `price` decimal(10, 2) NOT NULL COMMENT '购买时的单价',
  `quantity` int NOT NULL DEFAULT 1 COMMENT '数量',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order_id`(`order_id` ASC) USING BTREE,
  INDEX `idx_resource_id`(`resource_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资源订单明细表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for resource_permission
-- ----------------------------
DROP TABLE IF EXISTS `resource_permission`;
CREATE TABLE `resource_permission`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NULL DEFAULT NULL COMMENT '用户ID（直接授权），关联 user_profile.id',
  `role_id` bigint NULL DEFAULT NULL COMMENT '角色ID（角色授权），关联 role.id',
  `resource_id` bigint NOT NULL COMMENT '资源ID，关联 resource.id',
  `action_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作代码：USE, MANAGE, VIEW, SHARE 等',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_resource_action`(`user_id` ASC, `resource_id` ASC, `action_code` ASC) USING BTREE,
  UNIQUE INDEX `uk_role_resource_action`(`role_id` ASC, `resource_id` ASC, `action_code` ASC) USING BTREE,
  INDEX `idx_resource_id`(`resource_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_role_id`(`role_id` ASC) USING BTREE,
  CONSTRAINT `chk_user_or_role` CHECK (((`user_id` is not null) and (`role_id` is null)) or ((`user_id` is null) and (`role_id` is not null)))
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资源操作权限表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for role
-- ----------------------------
DROP TABLE IF EXISTS `role`;
CREATE TABLE `role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `role_code` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '角色标识：ROLE_USER, ROLE_MEMBER, ROLE_ADMIN, ROLE_SUPER_ADMIN',
  `role_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '角色名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '角色描述',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '0禁用，1启用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `role_code`(`role_code` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '角色表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for role_permission_rel
-- ----------------------------
DROP TABLE IF EXISTS `role_permission_rel`;
CREATE TABLE `role_permission_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `role_id` bigint NOT NULL COMMENT '角色ID，关联 role.id',
  `permission_id` bigint NOT NULL COMMENT '权限ID，关联 permission.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '授予时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_role_permission`(`role_id` ASC, `permission_id` ASC) USING BTREE,
  INDEX `idx_permission_id`(`permission_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '角色权限关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for user_auth
-- ----------------------------
DROP TABLE IF EXISTS `user_auth`;
CREATE TABLE `user_auth`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '关联 user_profile.id',
  `provider` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录方式：LOCAL / WECHAT / PHONE',
  `identifier` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录标识：用户名/邮箱/手机号/openid',
  `credential` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '凭证：密码哈希，第三方登录为空',
  `union_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '微信unionid，多端统一',
  `extra` json NULL COMMENT '扩展信息：第三方原始用户信息',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1正常，0禁用',
  `last_login_time` datetime NULL DEFAULT NULL COMMENT '最后登录时间',
  `last_login_ip` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '最后登录IP',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_provider_identifier`(`provider` ASC, `identifier` ASC) USING BTREE,
  UNIQUE INDEX `uk_union_id`(`union_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户认证信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for user_profile
-- ----------------------------
DROP TABLE IF EXISTS `user_profile`;
CREATE TABLE `user_profile`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户唯一ID',
  `nickname` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '昵称',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '真实姓名',
  `avatar` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '头像URL',
  `cover_image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '个人主页背景图URL',
  `gender` tinyint NULL DEFAULT 0 COMMENT '0:未知, 1:男, 2:女',
  `birthday` date NULL DEFAULT NULL COMMENT '出生日期',
  `bio` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '个人简介',
  `country` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '国家',
  `province` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '省份/州',
  `city` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '城市',
  `website` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '个人网站',
  `social_links` json NULL COMMENT '社交链接 JSON',
  `profession` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '职业',
  `interests` json NULL COMMENT '兴趣标签 JSON',
  `language` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT 'zh-CN' COMMENT '界面语言偏好',
  `privacy_level` tinyint NULL DEFAULT 0 COMMENT '资料公开程度: 0全部可见,1仅会员可见,2仅自己可见',
  `register_ip` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '注册时IP',
  `register_source` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '注册来源: web,android,ios,invite',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_nickname`(`nickname` ASC) USING BTREE,
  INDEX `idx_city`(`city` ASC) USING BTREE,
  INDEX `idx_profession`(`profession` ASC) USING BTREE,
  INDEX `idx_created_time`(`created_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户元信息表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for user_resource
-- ----------------------------
DROP TABLE IF EXISTS `user_resource`;
CREATE TABLE `user_resource`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID，关联 user_profile.id',
  `resource_id` bigint NOT NULL COMMENT '资源ID，关联 resource.id',
  `purchase_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '购买时间',
  `expire_time` datetime NULL DEFAULT NULL COMMENT '到期时间，NULL表示永久有效',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_resource`(`user_id` ASC, `resource_id` ASC) USING BTREE,
  INDEX `idx_user_id`(`user_id` ASC) USING BTREE,
  INDEX `idx_resource_id`(`resource_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户已购资源记录表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for user_role_rel
-- ----------------------------
DROP TABLE IF EXISTS `user_role_rel`;
CREATE TABLE `user_role_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `user_id` bigint NOT NULL COMMENT '用户ID，关联 user_profile.id',
  `role_id` bigint NOT NULL COMMENT '角色ID，关联 role.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '授予时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_user_role`(`user_id` ASC, `role_id` ASC) USING BTREE,
  INDEX `idx_role_id`(`role_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户角色关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video
-- ----------------------------
DROP TABLE IF EXISTS `video`;
CREATE TABLE `video`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `resource_id` bigint NOT NULL COMMENT '关联 resource.id',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '视频标题',
  `summary` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '视频摘要（列表展示用）',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '视频描述',
  `author_id` bigint NOT NULL COMMENT '作者用户ID，关联 user_profile.id',
  `category_id` bigint NULL DEFAULT NULL COMMENT '视频分类ID，关联 video_category.id',
  `duration` int NULL DEFAULT NULL COMMENT '视频时长（秒）',
  `trial_seconds` int NOT NULL DEFAULT 0 COMMENT '试看秒数：0：不试看，>0：前N秒免费',
  `doc_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '视频介绍文档内容（内联Markdown）',
  `is_hot` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否热门：0否，1是',
  `is_recommended` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否推荐：0否，1是',
  `is_new` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否最新：0否，1是',
  `is_top` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
  `repost_allow` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否允许转载：0否，1是',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重（越大越靠前）',
  `rating_score` decimal(3, 2) NOT NULL DEFAULT 0.00 COMMENT '平均评分（0.00~5.00）',
  `rating_count` int NOT NULL DEFAULT 0 COMMENT '评分人数',
  `play_count` bigint NOT NULL DEFAULT 0 COMMENT '播放次数',
  `like_count` bigint NOT NULL DEFAULT 0 COMMENT '点赞数',
  `favorite_count` bigint NOT NULL DEFAULT 0 COMMENT '收藏数',
  `comment_count` int NOT NULL DEFAULT 0 COMMENT '评论数',
  `share_count` bigint NOT NULL DEFAULT 0 COMMENT '分享数',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
  `publish_time` datetime NULL DEFAULT NULL COMMENT '发布时间',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `resource_id`(`resource_id` ASC) USING BTREE,
  INDEX `idx_resource`(`resource_id` ASC) USING BTREE,
  INDEX `idx_author`(`author_id` ASC) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_hot`(`is_hot` ASC, `status` ASC) USING BTREE,
  INDEX `idx_recommended`(`is_recommended` ASC, `status` ASC) USING BTREE,
  INDEX `idx_new`(`is_new` ASC, `status` ASC) USING BTREE,
  INDEX `idx_top`(`is_top` ASC, `status` ASC) USING BTREE,
  INDEX `idx_publish_time`(`publish_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_category
-- ----------------------------
DROP TABLE IF EXISTS `video_category`;
CREATE TABLE `video_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称（如 AI教程、前端开发）',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分类描述',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_chapter
-- ----------------------------
DROP TABLE IF EXISTS `video_chapter`;
CREATE TABLE `video_chapter`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `course_id` bigint NOT NULL COMMENT '关联 video_course.id',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '章节名，如\"第一章 基础入门\"',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '章节描述',
  `sort_order` int NOT NULL DEFAULT 0 COMMENT '章节排序',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_course`(`course_id` ASC, `sort_order` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '课程章节表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for video_comment
-- ----------------------------
DROP TABLE IF EXISTS `video_comment`;
CREATE TABLE `video_comment`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `video_id` bigint NOT NULL COMMENT '视频ID，关联 video.id',
  `user_id` bigint NOT NULL COMMENT '评论用户ID，关联 user_profile.id',
  `parent_id` bigint NULL DEFAULT NULL COMMENT '父评论ID，支持回复，关联 video_comment.id',
  `reply_to_user_id` bigint NULL DEFAULT NULL COMMENT '被回复用户ID',
  `reply_to_user_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '被回复用户昵称',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '评论内容',
  `likes` int NOT NULL DEFAULT 0 COMMENT '点赞数',
  `dislikes` int NOT NULL DEFAULT 0 COMMENT '踩数',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '1正常，0隐藏/删除',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_video_status`(`video_id` ASC, `status` ASC) USING BTREE,
  INDEX `idx_user`(`user_id` ASC) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频评论表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_comment_image_rel
-- ----------------------------
DROP TABLE IF EXISTS `video_comment_image_rel`;
CREATE TABLE `video_comment_image_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `comment_id` bigint NOT NULL COMMENT '评论ID，关联 video_comment.id',
  `image_id` bigint NOT NULL COMMENT '图片ID，关联 file_image.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_vc_image`(`comment_id` ASC, `image_id` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE,
  INDEX `idx_comment`(`comment_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频评论图片关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_course
-- ----------------------------
DROP TABLE IF EXISTS `video_course`;
CREATE TABLE `video_course`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `resource_id` bigint NOT NULL COMMENT '关联 resource.id，承载整课收费',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '课程标题',
  `sub_title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '副标题/宣传语',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '课程简介',
  `cover_image_id` bigint NULL DEFAULT NULL COMMENT '封面图，关联 file_image.id',
  `author_id` bigint NULL DEFAULT NULL COMMENT '作者/讲师，关联 user_profile.id',
  `category_id` bigint NULL DEFAULT NULL COMMENT '课程分类ID，关联 video_category.id',
  `total_duration` int NOT NULL DEFAULT 0 COMMENT '总时长（秒）',
  `video_count` int NOT NULL DEFAULT 0 COMMENT '视频数',
  `is_sequential` tinyint(1) NOT NULL DEFAULT 1 COMMENT '是否按顺序观看：1是，0否',
  `is_recommended` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否推荐：0否，1是',
  `is_top` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
  `is_new` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否最新：0否，1是',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重（越大越靠前）',
  `rating_score` decimal(3, 2) NOT NULL DEFAULT 0.00 COMMENT '平均评分',
  `rating_count` int NOT NULL DEFAULT 0 COMMENT '评分人数',
  `learn_count` bigint NOT NULL DEFAULT 0 COMMENT '学习人数',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
  `publish_time` datetime NULL DEFAULT NULL COMMENT '发布时间',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_resource`(`resource_id` ASC) USING BTREE,
  INDEX `idx_resource`(`resource_id` ASC) USING BTREE,
  INDEX `idx_author`(`author_id` ASC) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_recommended`(`is_recommended` ASC, `status` ASC) USING BTREE,
  INDEX `idx_top`(`is_top` ASC, `status` ASC) USING BTREE,
  INDEX `idx_new`(`is_new` ASC, `status` ASC) USING BTREE,
  INDEX `idx_publish_time`(`publish_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频课程表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for video_course_item
-- ----------------------------
DROP TABLE IF EXISTS `video_course_item`;
CREATE TABLE `video_course_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `chapter_id` bigint NOT NULL COMMENT '关联 video_chapter.id',
  `video_id` bigint NOT NULL COMMENT '关联 video.id',
  `sort_order` int NOT NULL DEFAULT 0 COMMENT '章节内排序，即\"第几集\"',
  `access_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INHERIT' COMMENT '课程内访问策略：INHERIT-继承课程, FREE-免费, PAID-单独收费, VIP-会员免费',
  `price` decimal(10, 2) NULL DEFAULT NULL COMMENT '单独定价，仅 PAID 时有效',
  `trial_seconds` int NOT NULL DEFAULT 0 COMMENT '课程内试看秒数：0=不试看，>0=前N秒免费',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_chapter_video`(`chapter_id` ASC, `video_id` ASC) USING BTREE,
  INDEX `idx_video`(`video_id` ASC) USING BTREE,
  INDEX `idx_chapter`(`chapter_id` ASC, `sort_order` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '章节视频关联表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Table structure for video_cover_image_rel
-- ----------------------------
DROP TABLE IF EXISTS `video_cover_image_rel`;
CREATE TABLE `video_cover_image_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `video_id` bigint NOT NULL COMMENT '视频ID，关联 video.id',
  `image_id` bigint NOT NULL COMMENT '封面图片ID，关联 file_image.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_video_cover`(`video_id` ASC, `image_id` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE,
  INDEX `idx_video`(`video_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频封面图片关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_document_rel
-- ----------------------------
DROP TABLE IF EXISTS `video_document_rel`;
CREATE TABLE `video_document_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `video_id` bigint NOT NULL COMMENT '视频ID，关联 video.id',
  `doc_file_id` bigint NOT NULL COMMENT '文档文件ID，关联 file_document.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'INTRODUCTION' COMMENT '关联目的：INTRODUCTION-视频介绍, SCRIPT-视频脚本, SUBTITLE-字幕文件',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_video_doc_purpose`(`video_id` ASC, `doc_file_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_doc_file`(`doc_file_id` ASC) USING BTREE,
  INDEX `idx_video`(`video_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频文档关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_file_rel
-- ----------------------------
DROP TABLE IF EXISTS `video_file_rel`;
CREATE TABLE `video_file_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `video_id` bigint NOT NULL COMMENT '视频ID，关联 video.id',
  `file_id` bigint NOT NULL COMMENT '视频文件ID，关联 file_video.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MAIN' COMMENT '关联目的：MAIN-主视频, PREVIEW-预览片段, SUBTITLE-字幕',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_video_file_purpose`(`video_id` ASC, `file_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_file`(`file_id` ASC) USING BTREE,
  INDEX `idx_video`(`video_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频文件关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_tag
-- ----------------------------
DROP TABLE IF EXISTS `video_tag`;
CREATE TABLE `video_tag`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标签名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '标签描述',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频标签表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for video_tag_rel
-- ----------------------------
DROP TABLE IF EXISTS `video_tag_rel`;
CREATE TABLE `video_tag_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `video_id` bigint NOT NULL COMMENT '视频ID，关联 video.id',
  `tag_id` bigint NOT NULL COMMENT '标签ID，关联 video_tag.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_video_tag`(`video_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_tag`(`tag_id` ASC) USING BTREE,
  INDEX `idx_video`(`video_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '视频标签关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web
-- ----------------------------
DROP TABLE IF EXISTS `web`;
CREATE TABLE `web`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `resource_id` bigint NOT NULL COMMENT '关联 resource.id',
  `name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '工具名称',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '工具描述（简短）',
  `sub_title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '副标题/宣传语',
  `category_id` bigint NULL DEFAULT NULL COMMENT '分类ID，关联 web_category.id',
  `url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '工具访问地址',
  `doc_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '工具文档内容（内联Markdown）',
  `is_recommended` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否推荐：0否，1是',
  `is_top` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
  `is_new` tinyint(1) NOT NULL DEFAULT 0 COMMENT '是否最新：0否，1是',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重（越大越靠前）',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1上架，0下架',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `resource_id`(`resource_id` ASC) USING BTREE,
  INDEX `idx_resource`(`resource_id` ASC) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_recommended`(`is_recommended` ASC, `status` ASC) USING BTREE,
  INDEX `idx_top`(`is_top` ASC, `status` ASC) USING BTREE,
  INDEX `idx_new`(`is_new` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站工具表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web_category
-- ----------------------------
DROP TABLE IF EXISTS `web_category`;
CREATE TABLE `web_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '分类名称（如格式转换、图片处理、文本工具）',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '分类描述',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序权重',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：1启用，0禁用',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站分类表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web_document_rel
-- ----------------------------
DROP TABLE IF EXISTS `web_document_rel`;
CREATE TABLE `web_document_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `web_id` bigint NOT NULL COMMENT '工具ID，关联 web.id',
  `doc_file_id` bigint NOT NULL COMMENT '文档文件ID，关联 file_document.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'MANUAL' COMMENT '关联目的：MANUAL-使用手册, FAQ-常见问题',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_web_doc_purpose`(`web_id` ASC, `doc_file_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_doc_file`(`doc_file_id` ASC) USING BTREE,
  INDEX `idx_web`(`web_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站文档关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web_image_rel
-- ----------------------------
DROP TABLE IF EXISTS `web_image_rel`;
CREATE TABLE `web_image_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `web_id` bigint NOT NULL COMMENT '工具ID，关联 web.id',
  `image_id` bigint NOT NULL COMMENT '图片ID，关联 file_image.id',
  `purpose` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'SCREENSHOT' COMMENT '关联目的：ICON-图标, SCREENSHOT-截图',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序（截图可排序）',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_web_image_purpose`(`web_id` ASC, `image_id` ASC, `purpose` ASC) USING BTREE,
  INDEX `idx_image`(`image_id` ASC) USING BTREE,
  INDEX `idx_web`(`web_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站图片关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web_tag
-- ----------------------------
DROP TABLE IF EXISTS `web_tag`;
CREATE TABLE `web_tag`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '标签名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '标签描述',
  `icon` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '图标（CSS类名或图片URL）',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_time` datetime NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `name`(`name` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站标签表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web_tag_rel
-- ----------------------------
DROP TABLE IF EXISTS `web_tag_rel`;
CREATE TABLE `web_tag_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `web_id` bigint NOT NULL COMMENT '工具ID，关联 web.id',
  `tag_id` bigint NOT NULL COMMENT '标签ID，关联 web_tag.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_web_tag`(`web_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_tag`(`tag_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站标签关联表' ROW_FORMAT = Dynamic;

SET FOREIGN_KEY_CHECKS = 1;
