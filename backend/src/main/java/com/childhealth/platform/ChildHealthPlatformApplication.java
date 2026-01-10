package com.childhealth.platform;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.scheduling.annotation.EnableScheduling;

/**
 * 儿童健康科普平台启动类
 * @author Child Health Platform Team
 */
@SpringBootApplication
@MapperScan("com.childhealth.platform.mapper")
@EnableScheduling
public class ChildHealthPlatformApplication {

    public static void main(String[] args) {
        SpringApplication.run(ChildHealthPlatformApplication.class, args);
        System.out.println("\n========================================");
        System.out.println("儿童健康科普平台启动成功！");
        System.out.println("访问地址: http://localhost:8080/api");
        System.out.println("API文档: http://localhost:8080/api/swagger-ui/");
        System.out.println("========================================\n");
    }
}

