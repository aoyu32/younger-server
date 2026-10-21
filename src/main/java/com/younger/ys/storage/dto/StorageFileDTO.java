package com.younger.ys.storage.dto;

import lombok.Data;

/**
 * @ClassName： StorageFileDTO
 * @Author: aoyu
 * @Date: 2026-10-19 17:00
 * @Description: 对象存储上传结果（落库元数据来源），数据库只存 objectKey，访问地址一律动态预签名生成
 */

@Data
public class StorageFileDTO {

    /** 对象键：业务前缀/SHA-256哈希.ext，落库唯一存储标识 */
    private String objectKey;

    /** 内容哈希（SHA-256 小写十六进制），与云存储文件表 hash 字段对应 */
    private String hash;

    /** 原始文件名 */
    private String originalFileName;

    /** 内容类型 */
    private String contentType;

    /** 文件字节数 */
    private long size;
}
