package com.younger.ys.utils;

import com.younger.ys.constant.ClientConstant;
import jakarta.servlet.http.HttpServletRequest;

import java.util.Locale;

/**
 * @ClassName： ClientUtil
 * @Author: aoyu
 * @Date: 2026-10-22 12:30
 * @Description: 客户端类型工具，按 User-Agent 判定 Web/Android/iOS，供注册来源与登录日志使用
 */

public final class ClientUtil {

    /** User-Agent 头部名 */
    private static final String HEADER_USER_AGENT = "User-Agent";

    /** Android 标识 */
    private static final String MARKER_ANDROID = "android";

    /** iOS 标识 */
    private static final String MARKER_IOS = "iphone";

    /** iPad 标识 */
    private static final String MARKER_IPAD = "ipad";

    /** iPod 标识 */
    private static final String MARKER_IPOD = "ipod";

    /**
     * 工具类，禁止实例化。
     */
    private ClientUtil() {
    }

    /**
     * 获取当前请求的客户端类型。
     *
     * @return WEB / ANDROID / IOS；无请求或无法识别时按 WEB 处理
     */
    public static String clientType() {
        HttpServletRequest request = IpUtil.currentRequest();
        if (request == null) {
            return ClientConstant.CLIENT_TYPE_WEB;
        }
        String userAgent = request.getHeader(HEADER_USER_AGENT);
        if (userAgent == null || userAgent.isBlank()) {
            return ClientConstant.CLIENT_TYPE_WEB;
        }
        String lowerCaseAgent = userAgent.toLowerCase(Locale.ROOT);
        if (lowerCaseAgent.contains(MARKER_ANDROID)) {
            return ClientConstant.CLIENT_TYPE_ANDROID;
        }
        if (lowerCaseAgent.contains(MARKER_IOS)
                || lowerCaseAgent.contains(MARKER_IPAD)
                || lowerCaseAgent.contains(MARKER_IPOD)) {
            return ClientConstant.CLIENT_TYPE_IOS;
        }
        return ClientConstant.CLIENT_TYPE_WEB;
    }

    /**
     * 获取当前请求的注册来源。
     *
     * @return web / android / ios；无请求或无法识别时按 web 处理
     */
    public static String registerSource() {
        return switch (clientType()) {
            case ClientConstant.CLIENT_TYPE_ANDROID -> ClientConstant.REGISTER_SOURCE_ANDROID;
            case ClientConstant.CLIENT_TYPE_IOS -> ClientConstant.REGISTER_SOURCE_IOS;
            default -> ClientConstant.REGISTER_SOURCE_WEB;
        };
    }
}
