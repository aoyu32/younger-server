package com.younger.ys.exception;

import com.younger.ys.enumeration.ResultCode;
import lombok.Getter;

/**
 * 业务异常（自定义）
 */
@Getter
public class BusinessException extends RuntimeException {

    private final ResultCode resultCode;

    public BusinessException(String message) {
        super(message);
        this.resultCode = ResultCode.ERROR;
    }

    public BusinessException(ResultCode resultCode, String message) {
        super(message);
        this.resultCode = resultCode;
    }

    public int getCode() {
        return resultCode.getCode();
    }
}