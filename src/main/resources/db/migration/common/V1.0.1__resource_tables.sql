-- ============================================================================
-- Flyway 迁移脚本  V1.0.1  resource_tables
--
-- 内容：资源与订单表（resource / user_resource / resource_permission / resource_order / resource_order_item）
--
-- 说明：
--   1. 结构整理自 Navicat 导出（2026-10-14）
--   2. 已应用的脚本禁止修改，后续变更请新增更高版本号脚本（全局递增）
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for resource
-- ----------------------------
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
-- Table structure for user_resource
-- ----------------------------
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
-- Table structure for resource_permission
-- ----------------------------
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
-- Table structure for resource_order
-- ----------------------------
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

SET FOREIGN_KEY_CHECKS = 1;
