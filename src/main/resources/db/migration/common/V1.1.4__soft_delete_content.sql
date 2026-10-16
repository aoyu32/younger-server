-- ============================================================================
-- Flyway 迁移脚本  V1.1.4  soft_delete_content
--
-- 内容：内容主表加软删除字段（news / video_course / app / video / web）
--
-- 说明：
--   1. deleted：0 未删除，非 0 为删除时刻的 Unix 秒时间戳（由 MP 逻辑删除写入）
--   2. 这些表与 resource 一对一（resource_id 唯一），resource.id 自增不复用，不需要调整唯一键
--   3. 删除内容时同步软删其 resource（应用层保证），历史订单/已购记录不受影响
-- ============================================================================
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

ALTER TABLE `news`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

ALTER TABLE `video_course`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

ALTER TABLE `app`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

ALTER TABLE `video`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

ALTER TABLE `web`
    ADD COLUMN `deleted` BIGINT NOT NULL DEFAULT 0 COMMENT '删除标记：0未删除，非0为删除时的时间戳（Unix 秒）';

SET FOREIGN_KEY_CHECKS = 1;
