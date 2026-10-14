-- ============================================================================
-- Flyway 迁移脚本  V1.0.8  video
--
-- 内容：视频模块（video 主表及分类/标签/封面/文件/文档/评论关联表，含课程表）
--
-- 说明：
--   1. 结构整理自 Navicat 导出（2026-10-14）
--   2. 已应用的脚本禁止修改，后续变更请新增更高版本号脚本（全局递增）
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for video
-- ----------------------------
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
-- Table structure for video_tag
-- ----------------------------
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
-- Table structure for video_cover_image_rel
-- ----------------------------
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
-- Table structure for video_file_rel
-- ----------------------------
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
-- Table structure for video_document_rel
-- ----------------------------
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
-- Table structure for video_comment
-- ----------------------------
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
-- Table structure for video_chapter
-- ----------------------------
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
-- Table structure for video_course_item
-- ----------------------------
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

SET FOREIGN_KEY_CHECKS = 1;
