package com.younger.ys.cache.impl;

import com.younger.ys.cache.CacheService;
import com.younger.ys.constant.CacheConstant;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DataAccessException;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.time.Duration;
import java.util.Arrays;
import java.util.Objects;

/**
 * @ClassName： RedisCacheServiceImpl
 * @Author: aoyu
 * @Date: 2026-10-16 23:10
 * @Description: 基于 RedisTemplate 的缓存门面实现，Redis 异常统一降级为 WARN 日志，不向上抛出
 */

@Slf4j
@Service
public class RedisCacheServiceImpl implements CacheService {

    private final RedisTemplate<String, Object> redisTemplate;

    public RedisCacheServiceImpl(RedisTemplate<String, Object> redisTemplate) {
        this.redisTemplate = redisTemplate;
    }

    /**
     * 读缓存，命中与否均不影响主流程。
     *
     * @param key 缓存键
     * @param type 值类型
     * @param <T> 值类型
     * @return 命中值或 null
     */
    @Override
    public <T> T get(String key, Class<T> type) {
        validateKey(key);
        try {
            return type.cast(redisTemplate.opsForValue().get(key));
        } catch (DataAccessException e) {
            log.warn("读缓存失败, 已降级返回 null, key={}, type={}", key, type.getName(), e);
            return null;
        }
    }

    /**
     * 写缓存，失败仅记录日志。
     *
     * @param key 缓存键
     * @param value 缓存值
     * @param ttl 过期时间
     */
    @Override
    public void put(String key, Object value, Duration ttl) {
        validateKey(key);
        Objects.requireNonNull(value, CacheConstant.MSG_CACHE_VALUE_BLANK);
        Objects.requireNonNull(ttl, CacheConstant.MSG_TTL_BLANK);
        try {
            redisTemplate.opsForValue().set(key, value, ttl);
        } catch (DataAccessException e) {
            log.warn("写缓存失败, 已忽略, key={}", key, e);
        }
    }

    /**
     * 互斥写入，返回 null 表示 Redis 异常、互斥语义不可保证。
     *
     * @param key 缓存键
     * @param value 缓存值
     * @param ttl 过期时间
     * @return true-写入成功；false-键已存在；null-已降级
     */
    @Override
    public Boolean putIfAbsent(String key, Object value, Duration ttl) {
        validateKey(key);
        Objects.requireNonNull(value, CacheConstant.MSG_CACHE_VALUE_BLANK);
        Objects.requireNonNull(ttl, CacheConstant.MSG_TTL_BLANK);
        try {
            return redisTemplate.opsForValue().setIfAbsent(key, value, ttl);
        } catch (DataAccessException e) {
            log.warn("互斥写入失败, 已降级返回 null, key={}", key, e);
            return null;
        }
    }

    /**
     * 计数自增，仅首次写入补设过期时间。
     *
     * @param key 计数键
     * @param delta 步长
     * @param ttl 过期时间
     * @return 自增后的值或 null
     */
    @Override
    public Long increment(String key, long delta, Duration ttl) {
        validateKey(key);
        Objects.requireNonNull(ttl, CacheConstant.MSG_TTL_BLANK);
        if (delta == 0) {
            throw new IllegalArgumentException(CacheConstant.MSG_DELTA_ILLEGAL);
        }
        try {
            Long value = redisTemplate.opsForValue().increment(key, delta);
            // 返回值等于步长即首次写入，此时补设过期时间
            if (value != null && value == delta) {
                redisTemplate.expire(key, ttl);
            }
            return value;
        } catch (DataAccessException e) {
            log.warn("计数自增失败, 已降级返回 null, key={}", key, e);
            return null;
        }
    }

    /**
     * 删除缓存，失败仅记录日志。
     *
     * @param keys 缓存键
     */
    @Override
    public void delete(String... keys) {
        for (String key : keys) {
            validateKey(key);
        }
        try {
            redisTemplate.delete(Arrays.asList(keys));
        } catch (DataAccessException e) {
            log.warn("删除缓存失败, 已忽略, keys={}", Arrays.toString(keys), e);
        }
    }

    /**
     * 判断键是否存在。
     *
     * @param key 缓存键
     * @return true-存在；false-不存在或键为 null；降级时返回 null
     */
    @Override
    public Boolean hasKey(String key) {
        validateKey(key);
        try {
            return redisTemplate.hasKey(key);
        } catch (DataAccessException e) {
            log.warn("键存在性检查失败, 已降级返回 null, key={}", key, e);
            return null;
        }
    }

    /**
     * 键续期。
     *
     * @param key 缓存键
     * @param ttl 新的过期时间
     * @return true-成功；false-键不存在；降级时返回 null
     */
    @Override
    public Boolean expire(String key, Duration ttl) {
        validateKey(key);
        try {
            return redisTemplate.expire(key, ttl);
        } catch (DataAccessException e) {
            log.warn("键续期失败, 已降级返回 null, key={}", key, e);
            return null;
        }
    }

    private static void validateKey(String key) {
        if (key == null || key.isBlank()) {
            throw new IllegalArgumentException(CacheConstant.MSG_CACHE_KEY_BLANK);
        }
    }
}
