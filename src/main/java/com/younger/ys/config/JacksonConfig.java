package com.younger.ys.config;

import com.fasterxml.jackson.databind.ser.std.ToStringSerializer;
import org.springframework.boot.autoconfigure.jackson.Jackson2ObjectMapperBuilderCustomizer;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * @ClassName： JacksonConfig
 * @Author: aoyu
 * @Date: 2026-10-16 16:00
 * @Description: Jackson 全局配置，Long 一律序列化为字符串（雪花主键为 19 位，超出 JS 安全整数范围）
 */

@Configuration
public class JacksonConfig {

    /**
     * 注册 Long 的序列化配置。
     *
     * @return Jackson 构建器定制器
     */
    @Bean
    public Jackson2ObjectMapperBuilderCustomizer longToStringCustomizer() {
        return builder -> {
            builder.serializerByType(Long.class, ToStringSerializer.instance);
            builder.serializerByType(Long.TYPE, ToStringSerializer.instance);
        };
    }
}
