package com.childhealth.platform.controller;

import com.childhealth.platform.common.Result;
import com.childhealth.platform.mapper.VisitLogMapper;
import com.childhealth.platform.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 浏览历史控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/history")
@CrossOrigin
public class HistoryController {
    
    @Autowired
    private VisitLogMapper visitLogMapper;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    /**
     * 获取用户浏览历史
     */
    @GetMapping("/list")
    public Result<Map<String, Object>> getUserHistory(
            @RequestParam(required = false) String targetType,
            HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            List<Map<String, Object>> history = visitLogMapper.selectUserHistory(userId, targetType);
            Map<String, Object> data = new HashMap<>();
            data.put("list", history);
            return Result.success(data);
        } catch (Exception e) {
            return Result.error("获取浏览历史失败：" + e.getMessage());
        }
    }
    
    /**
     * 清空浏览历史
     */
    @DeleteMapping("/clear")
    public Result<Void> clearHistory(
            @RequestParam(required = false) String targetType,
            HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            visitLogMapper.deleteUserHistory(userId, targetType);
            return Result.success("清空成功", null);
        } catch (Exception e) {
            return Result.error("清空失败：" + e.getMessage());
        }
    }
    
    /**
     * 删除单条历史记录
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteHistory(@PathVariable Long id, HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            visitLogMapper.deleteById(id);
            return Result.success("删除成功", null);
        } catch (Exception e) {
            return Result.error("删除失败：" + e.getMessage());
        }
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
            System.err.println("获取用户ID失败: " + e.getMessage());
        }
        return null;
    }
}

