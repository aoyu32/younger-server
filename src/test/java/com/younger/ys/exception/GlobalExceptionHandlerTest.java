package com.younger.ys.exception;

import com.younger.ys.enumeration.ResultCode;
import com.younger.ys.result.Result;
import org.junit.jupiter.api.Test;
import org.springframework.core.MethodParameter;
import org.springframework.validation.BeanPropertyBindingResult;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;

import java.lang.reflect.Method;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * @ClassName：GlobalExceptionHandlerTest
 * @Author: aoyu
 * @Date: 2026-10-15 15:28
 * @Description: 全局异常处理器单元测试（参数校验分支）
 */
class GlobalExceptionHandlerTest {

    /** 被测处理器 */
    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    /**
     * 校验失败应返回 400、首条错误信息和字段级明细。
     */
    @Test
    void handleMethodArgumentNotValidException_返回参数错误与字段明细() throws NoSuchMethodException {
        BeanPropertyBindingResult bindingResult = new BeanPropertyBindingResult(new Object(), "userLoginDTO");
        bindingResult.addError(new FieldError("userLoginDTO", "username", "用户名不能为空"));
        bindingResult.addError(new FieldError("userLoginDTO", "password", "密码不能为空"));

        Method method = getClass().getDeclaredMethod("dummy", String.class);
        MethodArgumentNotValidException exception =
                new MethodArgumentNotValidException(new MethodParameter(method, 0), bindingResult);

        Result<Map<String, String>> result = handler.handleMethodArgumentNotValidException(exception);

        assertEquals(ResultCode.PARAM_ERROR.getCode(), result.getCode(), "状态码应为 400");
        assertEquals("用户名不能为空", result.getMessage(), "message 应为首条错误信息");
        assertEquals("用户名不能为空", result.getData().get("username"));
        assertEquals("密码不能为空", result.getData().get("password"));
    }

    private void dummy(String param) {
    }
}
