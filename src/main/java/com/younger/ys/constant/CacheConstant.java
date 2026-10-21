package com.younger.ys.constant;

/**
 * @ClassName： CacheConstant
 * @Author: aoyu
 * @Date: 2026-10-19 18:30
 * @Description: 缓存门面通用常量（参数校验提示），供缓存门面实现及业务侧统一引用
 */

public final class CacheConstant {

    /**
     * 常量类，禁止实例化。
     */
    private CacheConstant() {
    }

    /** 缓存键为空提示 */
    public static final String MSG_CACHE_KEY_BLANK = "缓存键不可为空";

    /** 缓存值为空提示 */
    public static final String MSG_CACHE_VALUE_BLANK = "缓存值不可为空";

    /** 过期时间为空提示 */
    public static final String MSG_TTL_BLANK = "过期时间不可为空";

    /** 计数步长非法提示 */
    public static final String MSG_DELTA_ILLEGAL = "计数步长不可为 0";
}
