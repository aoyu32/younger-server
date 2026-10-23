package com.younger.ys.module.captcha.controller;

import cn.dev33.satoken.annotation.SaIgnore;
import com.anji.captcha.model.common.ResponseModel;
import com.anji.captcha.model.vo.CaptchaVO;
import com.anji.captcha.service.CaptchaService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.responses.ApiResponse;
import io.swagger.v3.oas.annotations.tags.Tag;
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

@Tag(name = "公共模块/验证码", description = "行为验证码生成与前端校验")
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
    @Operation(summary = "生成验证码",
            description = "captchaType 支持 blockPuzzle（滑块拼图）与 clickWord（文字点选），返回 Base64 图片与 token")
    @ApiResponse(responseCode = "200", description = "repCode=0000 成功，repData 携带验证码图片与 token")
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
    @Operation(summary = "校验验证码",
            description = "提交 token 与 pointJson，校验通过返回 captchaVerification，注册/登录时回传后端二次验证")
    @ApiResponse(responseCode = "200", description = "repCode=0000 校验通过，repData.captchaVerification 为一次性凭证")
    @PostMapping("/check")
    public ResponseModel check(@RequestBody CaptchaVO captchaVO) {
        return captchaService.check(captchaVO);
    }
}
