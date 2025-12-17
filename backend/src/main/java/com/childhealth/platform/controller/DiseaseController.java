package com.childhealth.platform.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.childhealth.platform.common.PageResult;
import com.childhealth.platform.common.Result;
import com.childhealth.platform.entity.Disease;
import com.childhealth.platform.entity.VisitLog;
import com.childhealth.platform.mapper.VisitLogMapper;
import com.childhealth.platform.service.DiseaseService;
import com.childhealth.platform.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.util.List;

/**
 * 疾病控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/disease")
@CrossOrigin
public class DiseaseController {
    
    @Autowired
    private DiseaseService diseaseService;
    
    @Autowired
    private VisitLogMapper visitLogMapper;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    /**
     * 分页查询疾病（前台-仅已上架）
     */
    @GetMapping("/page")
    public Result<PageResult<Disease>> getDiseasePage(
            @RequestParam(defaultValue = "1") Integer current,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long categoryId) {
        IPage<Disease> page = diseaseService.getDiseasePage(current, size, keyword, categoryId);
        PageResult<Disease> result = new PageResult<>(page.getRecords(), page.getTotal(), page.getCurrent(), page.getSize());
        return Result.success(result);
    }
    
    /**
     * 管理后台分页查询疾病（所有状态）
     */
    @GetMapping("/admin/page")
    public Result<PageResult<Disease>> getAdminDiseasePage(
            @RequestParam(defaultValue = "1") Integer current,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) Long categoryId) {
        IPage<Disease> page = diseaseService.getAdminDiseasePage(current, size, keyword, categoryId);
        PageResult<Disease> result = new PageResult<>(page.getRecords(), page.getTotal(), page.getCurrent(), page.getSize());
        return Result.success(result);
    }
    
    /**
     * 根据ID查询疾病详情
     */
    @GetMapping("/{id}")
    public Result<Disease> getDiseaseById(@PathVariable Long id, HttpServletRequest request) {
        Disease disease = diseaseService.getById(id);
        if (disease != null) {
            diseaseService.incrementViewCount(id);
            
            // 记录访问日志
            try {
                VisitLog visitLog = new VisitLog();
                visitLog.setTargetType("DISEASE");
                visitLog.setTargetId(id);
                
                // 获取用户ID（如果已登录）
                Long userId = getUserIdFromToken(request);
                if (userId != null) {
                    visitLog.setUserId(userId);
                }
                
                // 获取IP地址
                String ip = getClientIp(request);
                visitLog.setIp(ip);
                
                visitLogMapper.insert(visitLog);
            } catch (Exception e) {
                // 日志记录失败不影响主流程
                System.err.println("记录访问日志失败: " + e.getMessage());
            }
            
            return Result.success(disease);
        }
        return Result.error("疾病信息不存在");
    }
    
    /**
     * 从token中获取用户ID
     */
    private Long getUserIdFromToken(HttpServletRequest request) {
        try {
            String token = request.getHeader("Authorization");
            if (token != null && token.startsWith("Bearer ")) {
                String actualToken = token.substring(7);
                return jwtUtil.getUserIdFromToken(actualToken);
            }
        } catch (Exception e) {
            // Token解析失败，返回null（未登录）
        }
        return null;
    }
    
    /**
     * 获取客户端IP地址
     */
    private String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("WL-Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        return ip;
    }
    
    /**
     * 创建疾病
     */
    @PostMapping
    public Result<Disease> createDisease(@RequestBody Disease disease) {
        Disease created = diseaseService.createDisease(disease);
        return Result.success("创建成功", created);
    }
    
    /**
     * 更新疾病
     */
    @PutMapping("/{id}")
    public Result<Void> updateDisease(@PathVariable Long id, @RequestBody Disease disease) {
        disease.setId(id);
        boolean success = diseaseService.updateDisease(disease);
        return success ? Result.success("更新成功", null) : Result.error("更新失败");
    }
    
    /**
     * 删除疾病
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteDisease(@PathVariable Long id) {
        boolean success = diseaseService.deleteDisease(id);
        return success ? Result.success("删除成功", null) : Result.error("删除失败");
    }
    
    /**
     * 根据症状查询相关疾病
     */
    @PostMapping("/by-symptoms")
    public Result<List<Disease>> getDiseasesBySymptoms(@RequestBody List<Long> symptomIds) {
        List<Disease> diseases = diseaseService.getDiseasesBySymptoms(symptomIds);
        return Result.success(diseases);
    }
}

