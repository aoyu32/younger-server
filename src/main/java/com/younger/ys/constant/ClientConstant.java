package com.younger.ys.constant;

/**
 * @ClassName： ClientConstant
 * @Author: aoyu
 * @Date: 2026-10-22 12:30
 * @Description: 客户端类型与注册来源常量（写入 user_login_log.client_type 与 user_profile.register_source）
 */

public final class ClientConstant {

    /**
     * 常量类，禁止实例化。
     */
    private ClientConstant() {
    }

    /** 客户端类型：Web 端 */
    public static final String CLIENT_TYPE_WEB = "WEB";

    /** 客户端类型：Android 端 */
    public static final String CLIENT_TYPE_ANDROID = "ANDROID";

    /** 客户端类型：iOS 端 */
    public static final String CLIENT_TYPE_IOS = "IOS";

    /** 注册来源：Web 端 */
    public static final String REGISTER_SOURCE_WEB = "web";

    /** 注册来源：Android 端 */
    public static final String REGISTER_SOURCE_ANDROID = "android";

    /** 注册来源：iOS 端 */
    public static final String REGISTER_SOURCE_IOS = "ios";
}
