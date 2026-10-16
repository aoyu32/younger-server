-- ============================================================================
-- Flyway 迁移脚本  V1.1.5  soft_delete_dict_rbac
--
-- 内容：字典/分类/标签/RBAC 表加软删除字段，并把「名称/编码」唯一键调整为 (唯一列, deleted)
--       （membership_plan + 4 分类 + 4 标签 + role + permission，共 11 张）
--
-- 说明：
--   1. deleted：0 未删除，非 0 为删除时刻的 Unix 秒时间戳（由 MP 逻辑删除写入）
--   2. 唯一键统一为 (唯一列, deleted)：活跃记录之间互斥，已删记录之间由时间戳区分，同名记录可反复删/建
--   3. 唯一键变更为 INPLACE 操作，无法走 INSTANT，大表请在低峰期执行
--   4. membership_plan 无唯一键，仅加字段
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

ALTER TABLE `membership_plan`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

ALTER TABLE `news_category`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `app_category`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `video_category`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `web_category`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `news_tag`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `app_tag`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `video_tag`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `web_tag`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `name`,
    ADD UNIQUE KEY `uk_name_deleted` (`name`, `deleted`);

ALTER TABLE `role`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `role_code`,
    ADD UNIQUE KEY `uk_role_code_deleted` (`role_code`, `deleted`);

ALTER TABLE `permission`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）',
    DROP INDEX `perm_code`,
    ADD UNIQUE KEY `uk_perm_code_deleted` (`perm_code`, `deleted`);

SET FOREIGN_KEY_CHECKS = 1;
