-- ============================================================================
-- Flyway 迁移脚本  V1.0.6  app
--
-- 内容：应用模块（app 主表及分类/标签/横幅/亮点/文件/文档关联表）
--
-- 说明：
--   1. 结构整理自 Navicat 导出（2026-10-14）
--   2. 已应用的脚本禁止修改，后续变更请新增更高版本号脚本（全局递增）
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for app
-- ----------------------------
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
-- Table structure for app_category
-- ----------------------------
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
-- Table structure for app_tag
-- ----------------------------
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
-- Table structure for app_banner
-- ----------------------------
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
-- Table structure for app_pictorial
-- ----------------------------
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
-- Table structure for app_file_rel
-- ----------------------------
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
-- Table structure for app_document_rel
-- ----------------------------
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

SET FOREIGN_KEY_CHECKS = 1;
