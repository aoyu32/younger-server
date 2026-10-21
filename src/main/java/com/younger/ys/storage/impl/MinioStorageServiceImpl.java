package com.younger.ys.storage.impl;

import com.younger.ys.properties.StorageProperties;
import com.younger.ys.constant.StorageConstant;
import com.younger.ys.storage.FileStorageService;
import com.younger.ys.storage.dto.StorageFileDTO;
import com.younger.ys.storage.dto.StorageUploadDTO;
import io.minio.BucketExistsArgs;
import io.minio.GetObjectArgs;
import io.minio.GetObjectResponse;
import io.minio.GetPresignedObjectUrlArgs;
import io.minio.MakeBucketArgs;
import io.minio.Method;
import io.minio.MinioClient;
import io.minio.PutObjectArgs;
import io.minio.RemoveObjectArgs;
import io.minio.StatObjectArgs;
import io.minio.SetBucketPolicyArgs;
import io.minio.errors.ErrorResponseException;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.stereotype.Service;

import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.DigestOutputStream;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Duration;
import java.util.HexFormat;
import java.util.stream.Collectors;

/**
 * @ClassName： MinioStorageServiceImpl
 * @Author: aoyu
 * @Date: 2026-10-19 17:00
 * @Description: 基于 MinIO（S3 兼容）的对象存储适配器：内容寻址键 + 私有桶 + 预签名访问，异常一律 fail-fast 上抛
 */

@Slf4j
@Service
@ConditionalOnProperty(name = "storage.type", havingValue = "minio", matchIfMissing = true)
public class MinioStorageServiceImpl implements FileStorageService {

    private final MinioClient minioClient;

    private final String endpoint;

    private final String bucket;

    /**
     * 适配器初始化，启动期探活并确保桶存在。
     *
     * @param minioClient MinIO 客户端
     * @param storageProperties 存储配置属性
     */
    public MinioStorageServiceImpl(MinioClient minioClient, StorageProperties storageProperties) {
        this.minioClient = minioClient;
        this.endpoint = storageProperties.getMinio().getEndpoint();
        this.bucket = storageProperties.getMinio().getBucket();
        ensureBucket();
    }

    /**
     * 中转上传：落临时文件计算哈希，生成内容寻址键后写入存储。
     *
     * @param storageUploadDTO 上传入参
     * @return 上传结果
     */
    @Override
    public StorageFileDTO upload(StorageUploadDTO storageUploadDTO) {
        validatePrefix(storageUploadDTO.getPrefix());
        Path tempFile = null;
        try {
            tempFile = Files.createTempFile(StorageConstant.TEMP_FILE_PREFIX, StorageConstant.TEMP_FILE_SUFFIX);
            MessageDigest digest = MessageDigest.getInstance(StorageConstant.HASH_ALGORITHM);
            long size;
            try (InputStream source = storageUploadDTO.getInputStream();
                 DigestOutputStream target = new DigestOutputStream(Files.newOutputStream(tempFile), digest)) {
                size = source.transferTo(target);
            }
            String hash = HexFormat.of().formatHex(digest.digest());
            String objectKey = storageUploadDTO.getPrefix() + StorageConstant.KEY_SEPARATOR + hash
                    + extOf(storageUploadDTO.getOriginalFileName());
            try (InputStream storedFile = Files.newInputStream(tempFile)) {
                minioClient.putObject(PutObjectArgs.builder()
                        .bucket(bucket)
                        .object(objectKey)
                        .stream(storedFile, size, -1)
                        .contentType(storageUploadDTO.getContentType())
                        .build());
            }
            log.info("文件上传成功, objectKey={}, size={}, contentType={}", objectKey, size, storageUploadDTO.getContentType());
            return buildResult(objectKey, hash, storageUploadDTO, size);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(StorageConstant.MSG_DIGEST_UNAVAILABLE, e);
        } catch (Exception e) {
            throw new IllegalStateException(StorageConstant.MSG_UPLOAD_FAILED + storageUploadDTO.getPrefix(), e);
        } finally {
            cleanTemp(tempFile);
        }
    }

    /**
     * 下载对象原始流。
     *
     * @param objectKey 对象键
     * @return 对象内容流
     */
    @Override
    public InputStream download(String objectKey) {
        validateObjectKey(objectKey);
        try {
            GetObjectResponse response = minioClient.getObject(GetObjectArgs.builder()
                    .bucket(bucket)
                    .object(objectKey)
                    .build());
            log.info("存储对象下载, objectKey={}", objectKey);
            return response;
        } catch (Exception e) {
            throw new IllegalStateException(StorageConstant.MSG_DOWNLOAD_FAILED + objectKey, e);
        }
    }

    /**
     * 预签名 GET 地址。
     *
     * @param objectKey 对象键
     * @param ttl 签名有效期
     * @return 预签名 URL
     */
    @Override
    public String presignGet(String objectKey, Duration ttl) {
        return presignUrl(Method.GET, objectKey, ttl);
    }

    /**
     * 预签名 PUT 地址。
     *
     * @param objectKey 对象键
     * @param ttl 签名有效期
     * @return 预签名 URL
     */
    @Override
    public String presignPut(String objectKey, Duration ttl) {
        return presignUrl(Method.PUT, objectKey, ttl);
    }

    /**
     * 生成公开资源的稳定访问地址，仅放行公开前缀（清单见 StorageConstant.PUBLIC_KEY_PREFIXES）。
     *
     * @param objectKey 对象键
     * @return 稳定公开地址
     */
    @Override
    public String publicUrl(String objectKey) {
        validateObjectKey(objectKey);
        if (!isPublicPrefix(objectKey)) {
            throw new IllegalArgumentException(StorageConstant.MSG_PUBLIC_PREFIX_ILLEGAL + objectKey);
        }
        return String.format(StorageConstant.PUBLIC_URL_TEMPLATE, endpoint, bucket, objectKey);
    }

    /**
     * 删除单个对象。
     *
     * @param objectKey 对象键
     */
    @Override
    public void delete(String objectKey) {
        validateObjectKey(objectKey);
        try {
            minioClient.removeObject(RemoveObjectArgs.builder()
                    .bucket(bucket)
                    .object(objectKey)
                    .build());
            log.info("存储对象已删除, objectKey={}", objectKey);
        } catch (Exception e) {
            throw new IllegalStateException(StorageConstant.MSG_DELETE_FAILED + objectKey, e);
        }
    }

    /**
     * 对象是否存在，NoSuchKey 返回 false，其余异常上抛。
     *
     * @param objectKey 对象键
     * @return 存在返回 true
     */
    @Override
    public boolean exists(String objectKey) {
        validateObjectKey(objectKey);
        try {
            return minioClient.statObject(StatObjectArgs.builder()
                    .bucket(bucket)
                    .object(objectKey)
                    .build()) != null;
        } catch (ErrorResponseException e) {
            if (StorageConstant.S3_ERROR_NO_SUCH_KEY.equals(e.errorResponse().code())) {
                return false;
            }
            throw new IllegalStateException(StorageConstant.MSG_EXISTS_FAILED + objectKey, e);
        } catch (Exception e) {
            throw new IllegalStateException(StorageConstant.MSG_EXISTS_FAILED + objectKey, e);
        }
    }

    /**
     * 生成预签名地址。
     *
     * @param method HTTP 方法（GET 下载 / PUT 直传）
     * @param objectKey 对象键
     * @param ttl 签名有效期
     * @return 预签名 URL
     */
    private String presignUrl(Method method, String objectKey, Duration ttl) {
        validateObjectKey(objectKey);
        if (ttl == null || ttl.isNegative() || ttl.isZero()) {
            throw new IllegalArgumentException(StorageConstant.MSG_PRESIGN_TTL_ILLEGAL);
        }
        try {
            return minioClient.getPresignedObjectUrl(GetPresignedObjectUrlArgs.builder()
                    .method(method)
                    .bucket(bucket)
                    .object(objectKey)
                    .expiry((int) ttl.toSeconds())
                    .build());
        } catch (Exception e) {
            throw new IllegalStateException(StorageConstant.MSG_PRESIGN_FAILED + objectKey, e);
        }
    }

    /**
     * 组装落库元数据结果。
     */
    private StorageFileDTO buildResult(String objectKey, String hash, StorageUploadDTO uploadDTO, long size) {
        StorageFileDTO result = new StorageFileDTO();
        result.setObjectKey(objectKey);
        result.setHash(hash);
        result.setOriginalFileName(uploadDTO.getOriginalFileName());
        result.setContentType(uploadDTO.getContentType());
        result.setSize(size);
        return result;
    }

    /**
     * 提取合法扩展名（.ext），不合法或缺失时返回空串。
     */
    private String extOf(String originalFileName) {
        if (originalFileName == null) {
            return "";
        }
        int dotIndex = originalFileName.lastIndexOf(StorageConstant.EXT_SEPARATOR);
        if (dotIndex < 0 || dotIndex == originalFileName.length() - 1) {
            return "";
        }
        String ext = originalFileName.substring(dotIndex + 1).toLowerCase();
        if (!StorageConstant.EXT_PATTERN.matcher(ext).matches()) {
            return "";
        }
        return StorageConstant.EXT_SEPARATOR + ext;
    }

    /**
     * 校验业务键前缀。
     */
    private void validatePrefix(String prefix) {
        if (prefix == null || !StorageConstant.PREFIX_PATTERN.matcher(prefix).matches()) {
            throw new IllegalArgumentException(StorageConstant.MSG_PREFIX_ILLEGAL + prefix);
        }
    }

    /**
     * 校验对象键非空。
     */
    private void validateObjectKey(String objectKey) {
        if (objectKey == null || objectKey.isBlank()) {
            throw new IllegalArgumentException(StorageConstant.MSG_OBJECT_KEY_BLANK);
        }
    }

    /**
     * 清理上传临时文件，失败仅告警不中断。
     */
    private void cleanTemp(Path tempFile) {
        if (tempFile == null) {
            return;
        }
        try {
            Files.deleteIfExists(tempFile);
        } catch (Exception e) {
            log.warn("上传临时文件清理失败, tempFile={}", tempFile, e);
        }
    }

    /**
     * 启动期探活并确保桶存在（生产环境由运维预建，此处仅作容错），并按公开前缀清单同步桶策略。
     */
    private void ensureBucket() {
        try {
            boolean bucketExists = minioClient.bucketExists(BucketExistsArgs.builder().bucket(bucket).build());
            if (!bucketExists) {
                minioClient.makeBucket(MakeBucketArgs.builder().bucket(bucket).build());
                log.info("MinIO 桶不存在, 已自动创建, bucket={}", bucket);
            }
            applyBucketPolicy();
        } catch (Exception e) {
            log.error("MinIO 初始化失败, bucket={}", bucket, e);
            throw new IllegalStateException(StorageConstant.MSG_MINIO_INIT_FAILED + bucket, e);
        }
    }

    /**
     * 按公开前缀清单同步桶策略（单源即常量清单，控制台手工改的放行会被启动期覆盖回清单口径）。
     */
    private void applyBucketPolicy() {
        String resources = StorageConstant.PUBLIC_KEY_PREFIXES.stream()
                .map(prefix -> String.format(StorageConstant.PUBLIC_POLICY_RESOURCE_TEMPLATE, bucket, prefix))
                .collect(Collectors.joining(","));
        String policy = String.format(StorageConstant.PUBLIC_POLICY_TEMPLATE, resources);
        minioClient.setBucketPolicy(SetBucketPolicyArgs.builder().bucket(bucket).config(policy).build());
        log.info("桶公开读策略已按公开前缀清单同步, bucket={}, publicPrefixes={}", bucket, StorageConstant.PUBLIC_KEY_PREFIXES);
    }

    /**
     * 判断对象键是否位于公开访问前缀（防止前缀字符串误匹配，如 comment 与 commentary）。
     */
    private boolean isPublicPrefix(String objectKey) {
        return StorageConstant.PUBLIC_KEY_PREFIXES.stream().anyMatch(prefix ->
                objectKey.equals(prefix) || objectKey.startsWith(prefix + StorageConstant.KEY_SEPARATOR));
    }
}
