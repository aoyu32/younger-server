package com.younger.ys.storage.dto;

import lombok.Data;

import java.io.InputStream;

/**
 * @ClassName： StorageUploadDTO
 * @Author: aoyu
 * @Date: 2026-10-19 17:00
 * @Description: 对象存储中转上传入参，文件流由存储门面统一消费并关闭
 */

@Data
public class StorageUploadDTO {

    /** 业务键前缀：小写蛇形，段间 - 连接、/ 分层（如 user/avatar），对象键 = 前缀 + 内容哈希 */
    private String prefix;

    /** 原始文件名，仅用于提取扩展名与落库展示 */
    private String originalFileName;

    /** 文件内容类型 */
    private String contentType;

    /** 文件流，由存储门面负责关闭 */
    private InputStream inputStream;
}
