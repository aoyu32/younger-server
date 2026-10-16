package com.younger.ys.enumeration;

/**
 * @ClassName： ResultCode
 * @Author: aoyu
 * @Date: 2026-06-07 16:28
 * @Description: 返回状态码枚举
 */
public enum ResultCode {

    SUCCESS(200, "success"),
    ERROR(500, "error"),
    PARAM_ERROR(400, "参数校验失败"),
    UNAUTHORIZED(401, "未登录或登录已失效"),
    FORBIDDEN(403, "无权限访问");

    private final int code;
    private final String defaultMessage;

    ResultCode(int code, String defaultMessage) {
        this.code = code;
        this.defaultMessage = defaultMessage;
    }

    public int getCode() {
        return code;
    }

    public String getDefaultMessage() {
        return defaultMessage;
    }
}