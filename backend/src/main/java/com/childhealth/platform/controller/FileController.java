package com.childhealth.platform.controller;

import com.childhealth.platform.common.Result;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

/**
 * 文件上传控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/file")
@CrossOrigin
public class FileController {
    
    /**
     * 文件上传
     */
    @PostMapping("/upload")
    public Result<Map<String, String>> upload(@RequestParam("file") MultipartFile file) {
        if (file.isEmpty()) {
            return Result.error("请选择要上传的文件");
        }
        
        try {
            // 获取项目根目录
            String projectRoot = System.getProperty("user.dir");
            
            // 按日期创建子目录: uploads/2025/11/03/
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy/MM/dd");
            String datePath = sdf.format(new Date());
            String uploadDir = "uploads" + File.separator + datePath;
            
            // 创建完整路径
            Path uploadPath = Paths.get(projectRoot, uploadDir);
            Files.createDirectories(uploadPath);
            
            // 生成唯一文件名
            String originalFilename = file.getOriginalFilename();
            String extension = "";
            if (originalFilename != null && originalFilename.contains(".")) {
                extension = originalFilename.substring(originalFilename.lastIndexOf("."));
            }
            String filename = UUID.randomUUID().toString() + extension;
            
            // 保存文件
            Path filePath = uploadPath.resolve(filename);
            file.transferTo(filePath.toFile());
            
            // 返回URL路径（使用正斜杠）
            String url = "/uploads/" + datePath.replace(File.separator, "/") + "/" + filename;
            
            Map<String, String> result = new HashMap<>();
            result.put("url", url);
            result.put("filename", originalFilename);
            
            System.out.println("文件上传成功: " + filePath.toString());
            System.out.println("访问URL: " + url);
            
            return Result.success("上传成功", result);
        } catch (IOException e) {
            e.printStackTrace();
            return Result.error("文件上传失败: " + e.getMessage());
        }
    }
}

