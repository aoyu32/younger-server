package com.younger.ys.cache;

import java.time.Duration;

/**
 * @ClassName： CacheService
 * @Author: aoyu
 * @Date: 2026-10-16 23:10
 * @Description: 缓存统一门面，业务代码一律通过本接口读写缓存，屏蔽底层客户端差异并统一降级行为
 */

public interface CacheService {

    /**
     * 读缓存。
     *
     * @param key 缓存键，格式：模块:业务:标识
     * @param type 值类型
     * @param <T> 值类型
     * @return 命中时返回缓存值；未命中或 Redis 异常降级时返回 null
     */
    <T> T get(String key, Class<T> type);

    /**
     * 写缓存，必须显式携带过期时间。
     *
     * @param key 缓存键
     * @param value 缓存值
     * @param ttl 过期时间
     */
    void put(String key, Object value, Duration ttl);

    /**
     * 键不存在时写入，用于简单互斥场景。
     *
     * @param key 缓存键
     * @param value 缓存值
     * @param ttl 过期时间
     * @return true-写入成功；false-键已存在；null-Redis 异常已降级
     */
    Boolean putIfAbsent(String key, Object value, Duration ttl);

    /**
     * 计数自增，键首次创建时设置过期时间。
     *
     * @param key 计数键
     * @param delta 步长，不可为 0
     * @param ttl 过期时间
     * @return 自增后的计数值；Redis 异常已降级时返回 null
     */
    Long increment(String key, long delta, Duration ttl);

    /**
     * 删除缓存，用于数据变更后失效。
     *
     * @param keys 缓存键，可多个
     */
    void delete(String... keys);

    /**
     * 判断键是否存在，不做值反序列化，用于幂等标记等存在性语义。
     *
     * @param key 缓存键
     * @return true-存在；false-不存在或键为 null；Redis 异常已降级时返回 null
     */
    Boolean hasKey(String key);

    /**
     * 键续期，用于滑动窗口、临时状态延寿等场景。
     *
     * @param key 缓存键
     * @param ttl 新的过期时间
     * @return true-续期成功；false-键不存在或键为 null；Redis 异常已降级时返回 null
     */
    Boolean expire(String key, Duration ttl);
}
