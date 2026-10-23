package com.younger.ys.config;

import com.anji.captcha.config.AjCaptchaServiceAutoConfiguration;
import com.anji.captcha.properties.AjCaptchaProperties;
import com.anji.captcha.service.CaptchaCacheService;
import com.anji.captcha.service.CaptchaService;
import com.anji.captcha.service.impl.CaptchaServiceFactory;
import com.younger.ys.module.captcha.service.impl.RedisCaptchaCacheServiceImpl;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.data.redis.core.StringRedisTemplate;

/**
 * @ClassName： AjCaptchaConfig
 * @Author: aoyu
 * @Date: 2026-10-16 23:40
 * @Description: AJ-Captcha 显式装配（官方 starter 只有 Boot 2 的 spring.factories 入口），参数扁平化复用官方逻辑，Redis 缓存实现由本工程补齐
 */

@Configuration
@EnableConfigurationProperties(AjCaptchaProperties.class)
public class AjCaptchaConfig {

    /**
     * 注册验证码缓存实现并写入 AjCaptcha 工厂静态表。
     *
     * @param stringRedisTemplate 字符串值 Redis 模板
     * @return Redis 缓存实现
     */
    @Bean
    public CaptchaCacheService captchaCacheService(StringRedisTemplate stringRedisTemplate) {
        CaptchaCacheService captchaCacheService = new RedisCaptchaCacheServiceImpl(stringRedisTemplate);
        CaptchaServiceFactory.cacheService.put(captchaCacheService.type(), captchaCacheService);
        return captchaCacheService;
    }

    /**
     * 构建验证码服务；缓存注册早于服务初始化由参数注入顺序保证。
     *
     * @param properties AJ-Captcha 配置属性
     * @param captchaCacheService 缓存实现（仅作装配顺序锚点）
     * @return 验证码服务
     */
    @Bean
    public CaptchaService captchaService(AjCaptchaProperties properties, CaptchaCacheService captchaCacheService) {
        return new AjCaptchaServiceAutoConfiguration().captchaService(properties);
    }
}
