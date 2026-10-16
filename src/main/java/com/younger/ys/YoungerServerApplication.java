package com.younger.ys;

import org.apache.ibatis.annotations.Mapper;
import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * @ClassName： YoungerServerApplication
 * @Author: aoyu
 * @Date: 2026-10-15 13:34
 * @Description: younger-server 应用启动类
 */

@SpringBootApplication
@MapperScan(basePackages = "com.younger.ys", annotationClass = Mapper.class)
public class YoungerServerApplication {

    /**
     * 启动 Spring Boot 应用。
     *
     * @param args 启动参数，可通过 --server.port 等覆盖配置文件中的值
     */
    public static void main(String[] args) {
        SpringApplication.run(YoungerServerApplication.class, args);
    }

}
