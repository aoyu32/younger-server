-- ============================================================================
-- Flyway 迁移脚本  V1.1.6  user_login_log 增加 login_type 列
--
-- 内容：登录方式与身份提供方分离
--   1. provider 保留身份提供方语义（LOCAL/PHONE/WECHAT，对齐 user_auth.provider）
--   2. 新增 login_type 记录详细登录方式（5 种）与注册入口（REGISTER 事件）
--
-- 说明：
--   1. V1.1.1 的 provider 注释把"身份提供方"与"登录方式"两维混写
--      （'LOCAL-用户名密码, WECHAT-微信, PHONE-手机验证码'），
--      本脚本用 MODIFY 纠正其注释为纯身份提供方语义
--   2. LOGIN/LOGOUT 等事件 login_type 记录登录方式；
--      REGISTER 事件记录注册入口（用户名注册→USERNAME_PASSWORD，
--      邮箱注册→EMAIL_PASSWORD，手机验证码注册→PHONE_SMS_CODE，
--      扫码隐式注册→WECHAT_SCAN）
-- ============================================================================
SET NAMES utf8mb4;

ALTER TABLE `user_login_log`
    MODIFY COLUMN `provider` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '身份提供方：LOCAL-本地身份(用户名/邮箱), PHONE-手机号身份, WECHAT-微信身份（对齐 user_auth.provider）',
    ADD COLUMN `login_type` varchar(30) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '登录方式：USERNAME_PASSWORD-用户名+密码, EMAIL_PASSWORD-邮箱+密码, PHONE_PASSWORD-手机号+密码, PHONE_SMS_CODE-手机号+验证码, WECHAT_SCAN-微信扫码；REGISTER 事件记录注册入口' AFTER `provider`,
    ADD INDEX `idx_login_type_created`(`login_type` ASC, `created_time` ASC) USING BTREE;

SET FOREIGN_KEY_CHECKS = 1;
