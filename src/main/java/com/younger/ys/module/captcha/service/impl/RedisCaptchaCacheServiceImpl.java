package com.younger.ys.module.captcha.service.impl;

import com.anji.captcha.properties.AjCaptchaProperties;
import com.anji.captcha.service.CaptchaCacheService;
import org.springframework.data.redis.core.StringRedisTemplate;

import java.time.Duration;

/**
 * @ClassName： RedisCaptchaCacheServiceImpl
 * @Author: aoyu
 * @Date: 2026-10-16 23:40
 * @Description: AJ-Captcha 的 Redis 缓存实现（官方 1.4.0 仅提供内存实现），按其 CaptchaCacheService 契约直连 StringRedisTemplate
 */

public class RedisCaptchaCacheServiceImpl implements CaptchaCacheService {

    private final StringRedisTemplate stringRedisTemplate;

    public RedisCaptchaCacheServiceImpl(StringRedisTemplate stringRedisTemplate) {
        this.stringRedisTemplate = stringRedisTemplate;
    }

    /**
     * 写入验证码数据并设置过期秒数。
     *
     * @param key 缓存键
     * @param value 缓存值
     * @param expiresSecond 过期秒数
     */
    @Override
    public void set(String key, String value, long expiresSecond) {
        stringRedisTemplate.opsForValue().set(key, value, Duration.ofSeconds(expiresSecond));
    }

    /**
     * 判断键是否存在。
     *
     * @param key 缓存键
     * @return 存在返回 true
     */
    @Override
    public boolean exists(String key) {
        return Boolean.TRUE.equals(stringRedisTemplate.hasKey(key));
    }

    /**
     * 删除键。
     *
     * @param key 缓存键
     */
    @Override
    public void delete(String key) {
        stringRedisTemplate.delete(key);
    }

    /**
     * 读取键值。
     *
     * @param key 缓存键
     * @return 键值，不存在返回 null
     */
    @Override
    public String get(String key) {
        return stringRedisTemplate.opsForValue().get(key);
    }

    /**
     * 缓存类型标识，与 cache-type: redis 对应，作为工厂注册键。
     *
     * @return redis
     */
    @Override
    public String type() {
        return AjCaptchaProperties.StorageType.redis.name();
    }
}
