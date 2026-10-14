-- ============================================================================
-- Flyway 迁移脚本  V1.0.7  news
--
-- 内容：资讯模块（news 主表及分类/标签/图片/文档/评论关联表）
--
-- 说明：
--   1. 结构整理自 Navicat 导出（2026-10-14）
--   2. 已应用的脚本禁止修改，后续变更请新增更高版本号脚本（全局递增）
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for news
-- ----------------------------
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
-- Table structure for news_tag
-- ----------------------------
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
CREATE TABLE `news_tag_rel`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `news_id` bigint NOT NULL COMMENT '资讯ID，关联 news.id',
  `tag_id` bigint NOT NULL COMMENT '标签ID，关联 news_tag.id',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_news_tag`(`news_id` ASC, `tag_id` ASC) USING BTREE,
  INDEX `idx_tag_id`(`tag_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '资讯标签关联表' ROW_FORMAT = Dynamic;

-- ----------------------------
-- Table structure for news_image_rel
-- ----------------------------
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
-- Table structure for news_document_rel
-- ----------------------------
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
-- Table structure for news_comment
-- ----------------------------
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

SET FOREIGN_KEY_CHECKS = 1;
