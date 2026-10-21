package com.younger.ys.properties;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * @ClassName： StorageProperties
 * @Author: aoyu
 * @Date: 2026-10-19 17:00
 * @Description: 对象存储配置属性（storage.*），配合 StorageConfig 按厂商条件装配
 */

@Data
@ConfigurationProperties(prefix = "storage")
public class StorageProperties {

    /** 适配器类型，现有实现 minio（与各实现类 @ConditionalOnProperty 对应） */
    private String type;

    /** MinIO 适配器参数 */

    private Minio minio = new Minio();

    /**
     * @ClassName： Minio
     * @Author: aoyu
     * @Date: 2026-10-19 17:00
     * @Description: MinIO 适配器连接参数
     */

    @Data
    public static class Minio {

        /** 连接端点，含协议（如 http://localhost:9000） */
        private String endpoint;

        /** 访问 Access Key */
        private String accessKey;

        /** 访问 Secret Key */
        private String secretKey;

        /** 存储桶名称 */
        private String bucket;
    }
}
