package com.younger.ys.exception;

import com.younger.ys.enumeration.ResultCode;
import com.younger.ys.result.Result;
import lombok.extern.slf4j.Slf4j;
import org.springframework.validation.BindException;
import org.springframework.validation.FieldError;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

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
	 * 参数校验异常处理（@Valid 标注的 @RequestBody 入参校验失败）。
	 * 业务拒绝类错误按 WARN 记录；message 取首条错误信息，字段级明细放入 data。
	 *
	 * @param e 参数校验异常
	 * @return 400 参数错误响应，data 为「字段名 → 错误信息」映射
	 */
	@ExceptionHandler(MethodArgumentNotValidException.class)
	public Result<Map<String, String>> handleMethodArgumentNotValidException(MethodArgumentNotValidException e) {
		List<FieldError> fieldErrors = e.getBindingResult().getFieldErrors();
		String message = firstErrorMessage(fieldErrors);
		log.warn("参数校验失败：{}", message);
		return Result.of(ResultCode.PARAM_ERROR, message, toFieldErrorMap(fieldErrors));
	}

	/**
	 * 参数校验异常处理（表单/查询参数绑定与校验失败，如 @Validated 标注的 XxxQuery）。
	 *
	 * @param e 参数绑定异常
	 * @return 400 参数错误响应，data 为「字段名 → 错误信息」映射
	 */
	@ExceptionHandler(BindException.class)
	public Result<Map<String, String>> handleBindException(BindException e) {
		List<FieldError> fieldErrors = e.getBindingResult().getFieldErrors();
		String message = firstErrorMessage(fieldErrors);
		log.warn("参数校验失败：{}", message);
		return Result.of(ResultCode.PARAM_ERROR, message, toFieldErrorMap(fieldErrors));
	}

	/**
	 * 取首条校验错误信息，无明细时使用默认文案。
	 *
	 * @param fieldErrors 字段错误列表
	 * @return 错误信息
	 */
	private String firstErrorMessage(List<FieldError> fieldErrors) {
		return fieldErrors.isEmpty() ? ResultCode.PARAM_ERROR.getDefaultMessage() : fieldErrors.get(0).getDefaultMessage();
	}

	/**
	 * 将字段级校验错误转换为「字段名 → 错误信息」映射，同一字段多条错误取第一条。
	 *
	 * @param fieldErrors 字段错误列表
	 * @return 字段错误映射，保持字段顺序便于前端按序提示
	 */
	private Map<String, String> toFieldErrorMap(List<FieldError> fieldErrors) {
		return fieldErrors.stream()
				.collect(Collectors.toMap(FieldError::getField, FieldError::getDefaultMessage, (a, b) -> a, LinkedHashMap::new));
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
