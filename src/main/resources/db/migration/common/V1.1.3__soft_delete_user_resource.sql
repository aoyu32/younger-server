-- ============================================================================
-- Flyway 迁移脚本  V1.1.3  soft_delete_user_resource
--
-- 内容：用户与资源核心表加软删除字段（user_profile / resource）
--
-- 说明：
--   1. deleted：0 未删除，非 0 为删除时刻的 Unix 秒时间戳（由 MP 逻辑删除写入）
--   2. ADD COLUMN 均追加在表末尾（不带 AFTER），MySQL 8.0 可走 INSTANT 算法不重建表
--   3. 这两张表无唯一键，不需要调整唯一键
--   4. 软删除表清单与排除规则见 docs/开发规范.md「七、数据访问规范」
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

ALTER TABLE `user_profile`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

ALTER TABLE `resource`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

SET FOREIGN_KEY_CHECKS = 1;
