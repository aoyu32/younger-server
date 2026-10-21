package com.younger.ys.storage;

import com.younger.ys.storage.dto.StorageFileDTO;
import com.younger.ys.storage.dto.StorageUploadDTO;

import java.io.InputStream;
import java.time.Duration;

/**
 * @ClassName： FileStorageService
 * @Author: aoyu
 * @Date: 2026-10-19 17:00
 * @Description: 对象存储统一门面（防腐层）：业务只依赖本接口，厂商 SDK 类型被各适配器实现收敛在 storage/impl 内
 */

public interface FileStorageService {

    /**
     * 服务端中转上传：按内容哈希生成对象键并写入存储，入参文件流由实现负责关闭；异常直接向调用方抛出（fail-fast，不降级）。
     *
     * @param storageUploadDTO 上传入参（业务键前缀 + 原始文件信息 + 文件流）
     * @return 上传结果（对象键、哈希、大小等落库元数据）
     */
    StorageFileDTO upload(StorageUploadDTO storageUploadDTO);

    /**
     * 下载对象原始流，调用方负责关闭。
     *
     * @param objectKey 对象键
     * @return 对象内容流
     */
    InputStream download(String objectKey);

    /**
     * 生成预签名访问地址（GET），有效期最长 7 天（S3 协议上限）。
     *
     * @param objectKey 对象键
     * @param ttl 签名有效期
     * @return 预签名 URL
     */
    String presignGet(String objectKey, Duration ttl);

    /**
     * 生成预签名直传地址（PUT），客户端持地址直传大文件，有效期上限同上。
     *
     * @param objectKey 对象键
     * @param ttl 签名有效期
     * @return 预签名 URL
     */
    String presignPut(String objectKey, Duration ttl);

    /**
     * 生成公开资源的稳定访问地址（不签名、无时效），仅放行公开前缀（清单见 StorageConstant.PUBLIC_KEY_PREFIXES）；
     * 付费/敏感内容必须走 presignGet；将来接入 CDN 仅调整本方法实现，业务无感知。
     *
     * @param objectKey 对象键
     * @return 稳定公开地址
     */
    String publicUrl(String objectKey);

    /**
     * 删除单个对象（对象删除由业务在引用计数归零后调用）。
     *
     * @param objectKey 对象键
     */
    void delete(String objectKey);

    /**
     * 对象是否存在。
     *
     * @param objectKey 对象键
     * @return 存在返回 true
     */
    boolean exists(String objectKey);
}
