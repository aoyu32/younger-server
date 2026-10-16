package com.younger.ys.module.captcha.controller;

import cn.dev33.satoken.annotation.SaIgnore;
import com.anji.captcha.model.common.ResponseModel;
import com.anji.captcha.model.vo.CaptchaVO;
import com.anji.captcha.service.CaptchaService;
import jakarta.annotation.Resource;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * @ClassName： CaptchaController
 * @Author: aoyu
 * @Date: 2026-10-16 23:40
 * @Description: 行为验证码端点（响应格式为 aj-captcha 前端组件协议的 repCode 信封）
 */

@RestController
@RequestMapping("/captcha")
@SaIgnore
public class CaptchaController {

    @Resource
    private CaptchaService captchaService;

    /**
     * 生成验证码。
     *
     * @param captchaVO 生成入参（captchaType）
     * @return repData 携带原图与滑块图的 Base64 编码
     */
    @PostMapping("/generate")
    public ResponseModel generate(@RequestBody CaptchaVO captchaVO) {
        return captchaService.get(captchaVO);
    }

    /**
     * 前端校验，通过后签发二次验证 token（captchaVerification，有效期短，登录时回传校验）。
     *
     * @param captchaVO 校验入参（token 与滑动坐标令牌）
     * @return 校验结果
     */
    @PostMapping("/check")
    public ResponseModel check(@RequestBody CaptchaVO captchaVO) {
        return captchaService.check(captchaVO);
    }
}
