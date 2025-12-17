package com.childhealth.platform.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.CorsRegistry;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.io.File;
import java.nio.file.Paths;

/**
 * Web MVC 配置
 * @author Child Health Platform Team
 */
@Configuration
public class WebMvcConfig implements WebMvcConfigurer {
    
    @Override
    public void addCorsMappings(CorsRegistry registry) {
        registry.addMapping("/**")
                .allowedOriginPatterns("*")
                .allowedMethods("GET", "POST", "PUT", "DELETE", "OPTIONS")
                .allowedHeaders("*")
                .allowCredentials(true)
                .maxAge(3600);
    }
    
    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        // 获取项目根目录
        String projectRoot = System.getProperty("user.dir");
        String uploadPath = Paths.get(projectRoot, "uploads").toString();
        
        // 转换为file:/// URL格式（跨平台兼容）
        String fileUrl;
        if (uploadPath.contains(":")) {
            // Windows: file:///C:/path/to/uploads/
            fileUrl = "file:///" + uploadPath.replace("\\", "/") + "/";
        } else {
            // Linux/Mac: file:///path/to/uploads/
            fileUrl = "file://" + uploadPath + "/";
        }
        
        registry.addResourceHandler("/uploads/**")
                .addResourceLocations(fileUrl);
        
        System.out.println("静态资源映射配置:");
        System.out.println("  访问路径: /uploads/**");
        System.out.println("  本地目录: " + uploadPath);
        System.out.println("  文件URL: " + fileUrl);
    }
}

