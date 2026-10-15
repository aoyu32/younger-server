package com.younger.ys.exception;

import com.younger.ys.enumeration.ResultCode;
import com.younger.ys.result.Result;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

/**
 * @ClassName： GlobalExceptionHandler
 * @Author: aoyu
 * @Date: 2026-10-15 13:34
 * @Description: 全局异常处理
 */

@Slf4j
@RestControllerAdvice
public class GlobalExceptionHandler {

	/**
	 * 业务异常处理
	 */
	@ExceptionHandler(BusinessException.class)
	public Result<?> handleBusinessException(BusinessException e) {
		log.warn("业务异常：{}", e.getMessage());
		return Result.fail(e.getResultCode(), e.getMessage());
	}

	/**
	 * 兜底异常处理
	 */
	@ExceptionHandler(Exception.class)
	public Result<?> handleException(Exception e) {
		log.error("系统异常：", e);
		return Result.fail(ResultCode.ERROR, "系统繁忙，请稍后再试");
	}

}
