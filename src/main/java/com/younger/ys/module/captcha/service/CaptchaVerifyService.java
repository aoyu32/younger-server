package com.younger.ys.module.captcha.service;

/**
 * @InterfaceName： CaptchaVerifyService
 * @Author: aoyu
 * @Date: 2026-10-23 10:20
 * @Description: 行为验证码校验业务接口，供其他模块调用，实现收敛在 captcha 模块内部
 */

public interface CaptchaVerifyService {

    /**
     * 校验行为验证码的二次验证凭证。
     *
     * @param captchaVerification 前端校验通过后返回的凭证
     */
    void verify(String captchaVerification);
}
