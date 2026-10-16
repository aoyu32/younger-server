-- ============================================================================
-- Flyway 迁移脚本  V1.1.1  user_login_log
--
-- 内容：用户登录日志表（账号安全事件：注册/登录/登出/改密/换绑）
--
-- 说明：
--   1. 已应用后禁止修改，后续变更请新增更高版本号脚本（全局递增）
--   2. 二级索引全部带 created_time：日志查询模式固定为「某用户/标识 + 时间段」
--   3. identifier 存原文不脱敏：安全追溯需精确匹配；脱敏只针对日志文件输出
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for user_login_log
-- ----------------------------
CREATE TABLE `user_login_log`  (
  `id` bigint NOT NULL COMMENT '主键',
  `user_id` bigint NULL DEFAULT NULL COMMENT '用户ID（user_profile.id）；登录失败且账号不存在时为空',
  `provider` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录方式：LOCAL-用户名密码, WECHAT-微信, PHONE-手机验证码',
  `identifier` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录标识原文：用户名/邮箱/手机号/openid',
  `event_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '事件类型：REGISTER-注册, LOGIN-登录, LOGOUT-登出, UPDATE_CREDENTIAL-修改密码, BIND_PHONE-绑定手机',
  `status` tinyint NOT NULL COMMENT '1成功，0失败',
  `fail_reason` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '失败原因：密码错误/账号禁用/验证码过期/账号不存在',
  `ip` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '登录IP，长度兼容IPv6',
  `location` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'IP归属地，如 广东 深圳',
  `device` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '设备摘要，如 Chrome 131 / Windows 10',
  `user_agent` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '原始 User-Agent，排障用',
  `client_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '客户端类型：WEB / ANDROID / IOS',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '事件发生时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_user_created`(`user_id` ASC, `created_time` ASC) USING BTREE,
  INDEX `idx_identifier_created`(`identifier` ASC, `created_time` ASC) USING BTREE,
  INDEX `idx_ip_created`(`ip` ASC, `created_time` ASC) USING BTREE,
  INDEX `idx_status_created`(`status` ASC, `created_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '用户登录日志表' ROW_FORMAT = Dynamic;

SET FOREIGN_KEY_CHECKS = 1;
