package com.younger.ys.config;

import com.github.xiaoymin.knife4j.spring.configuration.Knife4jProperties;
import com.github.xiaoymin.knife4j.spring.configuration.Knife4jSetting;
import com.github.xiaoymin.knife4j.spring.extension.Knife4jOpenApiCustomizer;
import com.github.xiaoymin.knife4j.spring.extension.OpenApiExtensionResolver;
import io.swagger.v3.oas.models.OpenAPI;
import org.springdoc.core.properties.SpringDocConfigProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.util.HashMap;
import java.util.Map;

/**
 * @ClassName： Knife4jConfig
 * @Author: aoyu
 * @Date: 2026-10-23 16:20
 * @Description: Knife4j 装配，以兼容 springdoc 2.8 的自定义器替换官方实现（官方实现依赖旧版 getGroupConfigs 返回类型）
 */

@Configuration
@EnableConfigurationProperties(Knife4jProperties.class)
public class Knife4jConfig {

    /**
     * 注册兼容 springdoc 2.8 的 Knife4j 自定义器，自动配置中的同名 Bean 会因类型已存在而跳过。
     *
     * @param knife4jProperties Knife4j 配置
     * @param springDocConfigProperties springdoc 配置
     * @return Knife4j 自定义器
     */
    @Bean
    public Knife4jOpenApiCustomizer springDocCompatibleKnife4jOpenApiCustomizer(
            Knife4jProperties knife4jProperties, SpringDocConfigProperties springDocConfigProperties) {
        return new SpringDocCompatibleCustomizer(knife4jProperties, springDocConfigProperties);
    }

    /**
     * @ClassName： SpringDocCompatibleCustomizer
     * @Author: aoyu
     * @Date: 2026-10-23 16:20
     * @Description: 保留 Knife4j 的 x-setting 与 x-markdownFiles 扩展，跳过依赖旧版 getGroupConfigs 的标签排序
     */

    private static class SpringDocCompatibleCustomizer extends Knife4jOpenApiCustomizer {

        private final Knife4jProperties knife4jProperties;

        SpringDocCompatibleCustomizer(Knife4jProperties knife4jProperties, SpringDocConfigProperties properties) {
            super(knife4jProperties, properties);
            this.knife4jProperties = knife4jProperties;
        }

        /**
         * 向 OpenAPI 文档写入 Knife4j 扩展信息。
         *
         * @param openApi OpenAPI 文档
         */
        @Override
        public void customise(OpenAPI openApi) {
            if (!knife4jProperties.isEnable()) {
                return;
            }
            Knife4jSetting setting = knife4jProperties.getSetting();
            OpenApiExtensionResolver resolver = new OpenApiExtensionResolver(setting, knife4jProperties.getDocuments());
            resolver.start();
            Map<String, Object> extensions = new HashMap<>();
            extensions.put("x-setting", setting);
            extensions.put("x-markdownFiles", resolver.getMarkdownFiles());
            openApi.addExtension("x-openapi", extensions);
        }
    }
}
