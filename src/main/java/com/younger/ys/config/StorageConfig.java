package com.younger.ys.config;

import com.younger.ys.properties.StorageProperties;
import io.minio.MinioClient;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * @ClassName： StorageConfig
 * @Author: aoyu
 * @Date: 2026-10-19 17:00
 * @Description: 对象存储装配：绑定 StorageProperties，按 storage.type 条件装载 MinIO 客户端
 */

@Configuration
@EnableConfigurationProperties(StorageProperties.class)
@ConditionalOnProperty(name = "storage.type", havingValue = "minio", matchIfMissing = true)
public class StorageConfig {

    /**
     * MinIO 客户端（线程安全，全应用单例复用）。
     *
     * @param storageProperties 存储配置属性
     * @return MinIO 客户端
     */
    @Bean
    public MinioClient minioClient(StorageProperties storageProperties) {
        StorageProperties.Minio minio = storageProperties.getMinio();
        return MinioClient.builder()
                .endpoint(minio.getEndpoint())
                .credentials(minio.getAccessKey(), minio.getSecretKey())
                .build();
    }
}
