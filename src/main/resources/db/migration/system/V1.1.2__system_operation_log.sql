-- ============================================================================
-- Flyway 迁移脚本  V1.1.2  system_operation_log
--
-- 内容：后台操作日志表（管理端增删改查审计，由 @OperationLog 注解 + AOP 写入）
--
-- 说明：
--   1. 已应用后禁止修改，后续变更请新增更高版本号脚本（全局递增）
--   2. 仅记录管理后台操作，C 端用户行为不写入本表
--   3. request_params 落库前必须脱敏（密码/token/手机号），error_stack 仅失败时记录
--   4. operator_name 为昵称快照而非关联查询：操作人注销后历史日志仍需可追溯
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for system_operation_log
-- ----------------------------
CREATE TABLE `system_operation_log`  (
  `id` bigint NOT NULL COMMENT '主键',
  `title` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '操作标题，如 用户管理-修改用户',
  `biz_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '业务类型：UPDATE_USER/DELETE_ORDER，与 @OperationLog 注解对应',
  `method` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '被拦截方法全限定名，便于定位代码',
  `request_method` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'GET / POST / PUT / DELETE',
  `request_url` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '请求路径',
  `request_params` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '请求参数（脱敏后JSON）',
  `response_code` int NULL DEFAULT NULL COMMENT 'HTTP 状态码',
  `response_msg` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '响应摘要，失败时存错误信息',
  `error_stack` text CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL COMMENT '异常堆栈，仅失败时记录',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人 user_profile.id',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '操作人昵称快照',
  `ip` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '操作IP',
  `location` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT 'IP归属地',
  `cost_ms` bigint NULL DEFAULT NULL COMMENT '接口耗时（毫秒）',
  `status` tinyint NOT NULL COMMENT '1成功，0失败',
  `created_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发生时间',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_biz_created`(`biz_type` ASC, `created_time` ASC) USING BTREE,
  INDEX `idx_operator_created`(`operator_id` ASC, `created_time` ASC) USING BTREE,
  INDEX `idx_title_created`(`title` ASC, `created_time` ASC) USING BTREE,
  INDEX `idx_status_created`(`status` ASC, `created_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '后台操作日志表' ROW_FORMAT = Dynamic;

SET FOREIGN_KEY_CHECKS = 1;
