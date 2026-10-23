package com.younger.ys.constant;

/**
 * @ClassName： CaptchaConstant
 * @Author: aoyu
 * @Date: 2026-10-23 17:20
 * @Description: 行为验证码跨模块共享常量（请求校验提示与校验失败提示）
 */

public final class CaptchaConstant {

    /**
     * 常量类，禁止实例化。
     */
    private CaptchaConstant() {
    }

    /** 滑块验证凭证为空提示 */
    public static final String MSG_CAPTCHA_VERIFICATION_BLANK = "请先完成滑块验证";

    /** 滑块验证凭证无效或已过期提示 */
    public static final String MSG_CAPTCHA_VERIFICATION_FAILED = "滑块验证已失效，请重新验证";
}
