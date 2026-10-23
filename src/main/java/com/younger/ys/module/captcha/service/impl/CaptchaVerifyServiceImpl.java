package com.younger.ys.module.captcha.service.impl;

import com.anji.captcha.model.common.ResponseModel;
import com.anji.captcha.model.vo.CaptchaVO;
import com.anji.captcha.service.CaptchaService;
import com.younger.ys.constant.CaptchaConstant;
import com.younger.ys.enumeration.ResultCode;
import com.younger.ys.exception.BusinessException;
import com.younger.ys.module.captcha.service.CaptchaVerifyService;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

/**
 * @ClassName： CaptchaVerifyServiceImpl
 * @Author: aoyu
 * @Date: 2026-10-23 10:20
 * @Description: 基于 AJ-Captcha 的行为验证码校验实现，凭证一次性消费，失败按参数错误返回
 */

@Slf4j
@Service
public class CaptchaVerifyServiceImpl implements CaptchaVerifyService {

    private final CaptchaService captchaService;

    /**
     * 注入验证码服务。
     *
     * @param captchaService AJ-Captcha 服务
     */
    public CaptchaVerifyServiceImpl(CaptchaService captchaService) {
        this.captchaService = captchaService;
    }

    /**
     * 校验二次验证凭证。
     *
     * @param captchaVerification 前端校验通过后返回的凭证
     * @throws BusinessException 凭证为空、无效或已过期时抛出
     */
    @Override
    public void verify(String captchaVerification) {
        if (captchaVerification == null || captchaVerification.isBlank()) {
            throw new BusinessException(ResultCode.PARAM_ERROR, CaptchaConstant.MSG_CAPTCHA_VERIFICATION_BLANK);
        }
        CaptchaVO captchaVO = new CaptchaVO();
        captchaVO.setCaptchaVerification(captchaVerification);
        ResponseModel response = captchaService.verification(captchaVO);
        if (response == null || !response.isSuccess()) {
            log.warn("滑块验证校验失败, repCode={}, repMsg={}",
                    response == null ? null : response.getRepCode(),
                    response == null ? null : response.getRepMsg());
            throw new BusinessException(ResultCode.PARAM_ERROR, CaptchaConstant.MSG_CAPTCHA_VERIFICATION_FAILED);
        }
    }
}
