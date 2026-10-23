package com.younger.ys.utils;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

/**
 * @ClassName： IpUtil
 * @Author: aoyu
 * @Date: 2026-10-22 12:30
 * @Description: 客户端 IP 工具，按反向代理头部优先的顺序取真实 IP，取不到时返回 null
 */

public final class IpUtil {

    /** 转发代理真实 IP 头部 */
    private static final String HEADER_X_FORWARDED_FOR = "X-Forwarded-For";

    /** Nginx 真实 IP 头部 */
    private static final String HEADER_X_REAL_IP = "X-Real-IP";

    /** 代理未透传真实 IP 时的占位值 */
    private static final String UNKNOWN = "unknown";

    /**
     * 工具类，禁止实例化。
     */
    private IpUtil() {
    }

    /**
     * 获取当前请求的客户端 IP。
     *
     * @return 客户端 IP；当前线程无 HTTP 请求或取不到时返回 null
     */
    public static String clientIp() {
        HttpServletRequest request = currentRequest();
        if (request == null) {
            return null;
        }
        String forwardedFor = request.getHeader(HEADER_X_FORWARDED_FOR);
        if (forwardedFor != null && !forwardedFor.isBlank()) {
            for (String segment : forwardedFor.split(",")) {
                String candidate = segment.trim();
                if (!candidate.isEmpty() && !UNKNOWN.equalsIgnoreCase(candidate)) {
                    return candidate;
                }
            }
        }
        String realIp = request.getHeader(HEADER_X_REAL_IP);
        if (isUsable(realIp)) {
            return realIp.trim();
        }
        return request.getRemoteAddr();
    }

    /**
     * 获取当前请求对象。
     *
     * @return 当前请求；当前线程无 HTTP 请求时返回 null
     */
    public static HttpServletRequest currentRequest() {
        if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes) {
            return attributes.getRequest();
        }
        return null;
    }

    private static boolean isUsable(String headerValue) {
        return headerValue != null && !headerValue.isBlank() && !UNKNOWN.equalsIgnoreCase(headerValue.trim());
    }
}
