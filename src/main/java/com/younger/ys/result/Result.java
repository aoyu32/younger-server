package com.younger.ys.result;

import com.younger.ys.enumeration.ResultCode;

import java.io.Serializable;

/**
 * @ClassName： Result
 * @Author: aoyu
 * @Date: 2026-10-15 13:34
 * @Description: 通用返回结果封装
 */

public class Result<T> implements Serializable {
    private static final long serialVersionUID = 1L;

    private int code;
    private String message;
    private T data;

    public Result() {}

    public Result(ResultCode resultCode, String message, T data) {
        this.code = resultCode.getCode();
        this.message = message;
        this.data = data;
    }

    public static <T> Result<T> ok() {
        return new Result<>(ResultCode.SUCCESS, ResultCode.SUCCESS.getDefaultMessage(), null);
    }

    public static <T> Result<T> ok(T data) {
        return new Result<>(ResultCode.SUCCESS, ResultCode.SUCCESS.getDefaultMessage(), data);
    }

    public static <T> Result<T> of(ResultCode resultCode, String message, T data) {
        return new Result<>(resultCode, message, data);
    }

    public static <T> Result<T> fail(String message) {
        return new Result<>(ResultCode.ERROR, message, null);
    }

    public static <T> Result<T> fail(ResultCode resultCode, String message) {
        return new Result<>(resultCode, message, null);
    }

    public int getCode() {
        return code;
    }

    public void setCode(int code) {
        this.code = code;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public T getData() {
        return data;
    }

    public void setData(T data) {
        this.data = data;
    }
}