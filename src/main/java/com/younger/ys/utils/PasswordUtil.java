package com.younger.ys.utils;

import com.younger.ys.constant.PasswordConstant;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

import java.nio.charset.StandardCharsets;

/**
 * @ClassName： PasswordUtil
 * @Author: aoyu
 * @Date: 2026-10-21 15:52
 * @Description: 密码单向散列工具（BCrypt，每次散列自带随机盐），只提供散列与校验，不提供解密
 */

public final class PasswordUtil {

    /** BCrypt 强度：2^10 轮 */
    private static final int BCRYPT_STRENGTH = 10;

    /** BCrypt 编码器线程安全，全应用复用单例 */
    private static final BCryptPasswordEncoder ENCODER = new BCryptPasswordEncoder(BCRYPT_STRENGTH);

    /**
     * 工具类，禁止实例化。
     */
    private PasswordUtil() {
    }

    /**
     * 对明文密码做 BCrypt 散列。
     *
     * @param rawPassword 明文密码，不能为空且 UTF-8 编码不超过 72 字节
     * @return BCrypt 散列值，包含算法标识、强度与随机盐
     * @throws IllegalArgumentException 密码为空或超出 BCrypt 长度上限
     */
    public static String encode(String rawPassword) {
        validateRawPassword(rawPassword);
        return ENCODER.encode(rawPassword);
    }

    /**
     * 校验明文密码与散列值是否匹配。
     *
     * @param rawPassword 明文密码
     * @param encodedPassword 已落库的 BCrypt 散列值
     * @return 匹配返回 true；任一参数为空、散列格式非法或明文超出长度上限时返回 false
     */
    public static boolean matches(String rawPassword, String encodedPassword) {
        if (rawPassword == null || rawPassword.isBlank()
                || encodedPassword == null || encodedPassword.isBlank()) {
            return false;
        }
        if (rawPassword.getBytes(StandardCharsets.UTF_8).length > PasswordConstant.MAX_PASSWORD_BYTES) {
            return false;
        }
        return ENCODER.matches(rawPassword, encodedPassword);
    }

    /**
     * 校验明文密码合法性。
     *
     * @param rawPassword 明文密码
     * @throws IllegalArgumentException 密码为空或超出 BCrypt 长度上限
     */
    private static void validateRawPassword(String rawPassword) {
        if (rawPassword == null || rawPassword.isBlank()) {
            throw new IllegalArgumentException(PasswordConstant.MSG_PASSWORD_BLANK);
        }
        if (rawPassword.getBytes(StandardCharsets.UTF_8).length > PasswordConstant.MAX_PASSWORD_BYTES) {
            throw new IllegalArgumentException(PasswordConstant.MSG_PASSWORD_TOO_LONG);
        }
    }
}
