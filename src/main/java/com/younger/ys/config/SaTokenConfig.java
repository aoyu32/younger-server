package com.younger.ys.config;

import cn.dev33.satoken.interceptor.SaInterceptor;
import cn.dev33.satoken.router.SaRouter;
import cn.dev33.satoken.stp.StpUtil;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * @ClassName： SaTokenConfig
 * @Author: aoyu
 * @Date: 2026-10-16 12:10
 * @Description: Sa-Token 配置（全局认证鉴权拦截器）
 */
@Configuration
public class SaTokenConfig implements WebMvcConfigurer {

    /**
     * 免登录白名单
     */
    private static final String[] WHITE_LIST = {
            // 认证相关：登录、注册、验证码、短信
            "/auth/login",
            "/auth/register",
            "/auth/captcha",
            "/auth/sms",
            // 行为验证码（aj-captcha 前端组件协议端点）
            "/captcha/generate",
            "/captcha/check",
            // 接口文档
            "/doc.html",
            "/webjars/**",
            "/v3/api-docs/**",
            "/swagger-ui/**",
            "/swagger-resources/**",
            "/favicon.ico",
            // 健康检查与错误页
            "/actuator/**",
            "/error"
    };

    /**
     * 注册 Sa-Token 拦截器：默认拦截所有请求，白名单放行。
     *
     * @param registry 拦截器注册器
     */
    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new SaInterceptor(handle ->
                        SaRouter.match("/**")
                                .notMatch(WHITE_LIST)
                                .check(r -> StpUtil.checkLogin())))
                .addPathPatterns("/**");
    }
}
