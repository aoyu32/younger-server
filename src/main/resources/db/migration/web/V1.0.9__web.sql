-- ============================================================================
-- Flyway 迁移脚本  V1.0.9  web
--
-- 内容：网站工具模块（web 主表及分类/标签/图片/文档关联表）
--
-- 说明：
--   1. 结构整理自 Navicat 导出（2026-10-14）
--   2. 已应用的脚本禁止修改，后续变更请新增更高版本号脚本（全局递增）
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for web
-- ----------------------------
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
-- Table structure for web_tag
-- ----------------------------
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
CREATE TABLE `web_tag_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `web_id` bigint NOT NULL COMMENT '工具ID，关联 web.id',
  `tag_id` bigint NOT NULL COMMENT '标签ID，关联 web_tag.id',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_web_tag`(`web_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_tag`(`tag_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '网站标签关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for web_image_rel
-- ----------------------------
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
-- Table structure for web_document_rel
-- ----------------------------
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

SET FOREIGN_KEY_CHECKS = 1;
