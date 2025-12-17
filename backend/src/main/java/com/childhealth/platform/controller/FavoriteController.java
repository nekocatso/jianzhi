package com.childhealth.platform.controller;

import com.childhealth.platform.common.Result;
import com.childhealth.platform.entity.Favorite;
import com.childhealth.platform.mapper.FavoriteMapper;
import com.childhealth.platform.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 收藏控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/favorite")
@CrossOrigin
public class FavoriteController {
    
    @Autowired
    private FavoriteMapper favoriteMapper;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    @Autowired
    private com.childhealth.platform.mapper.ArticleMapper articleMapper;
    
    @Autowired
    private com.childhealth.platform.mapper.DiseaseMapper diseaseMapper;
    
    /**
     * 检查是否已收藏
     */
    @GetMapping("/check")
    public Result<Map<String, Object>> checkFavorite(
            @RequestParam String targetType,
            @RequestParam Long targetId,
            HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            int count = favoriteMapper.checkFavorite(userId, targetType, targetId);
            Map<String, Object> data = new HashMap<>();
            data.put("isFavorited", count > 0);
            return Result.success(data);
        } catch (Exception e) {
            return Result.error("查询失败：" + e.getMessage());
        }
    }
    
    /**
     * 添加收藏
     */
    @PostMapping
    public Result<Void> addFavorite(@RequestBody Map<String, Object> params, HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            String targetType = params.get("targetType").toString();
            Long targetId = Long.parseLong(params.get("targetId").toString());
            
            // 检查是否已收藏
            int count = favoriteMapper.checkFavorite(userId, targetType, targetId);
            if (count > 0) {
                return Result.error("已经收藏过了");
            }
            
            Favorite favorite = new Favorite();
            favorite.setUserId(userId);
            favorite.setTargetType(targetType);
            favorite.setTargetId(targetId);
            
            favoriteMapper.insert(favorite);
            
            // 更新收藏计数
            updateFavoriteCount(targetType, targetId, 1);
            
            return Result.success("收藏成功", null);
        } catch (Exception e) {
            return Result.error("收藏失败：" + e.getMessage());
        }
    }
    
    /**
     * 取消收藏
     */
    @DeleteMapping
    public Result<Void> removeFavorite(
            @RequestParam String targetType,
            @RequestParam Long targetId,
            HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            int rows = favoriteMapper.deleteFavorite(userId, targetType, targetId);
            if (rows > 0) {
                // 更新收藏计数
                updateFavoriteCount(targetType, targetId, -1);
                return Result.success("取消收藏成功", null);
            } else {
                return Result.error("未找到收藏记录");
            }
        } catch (Exception e) {
            return Result.error("取消收藏失败：" + e.getMessage());
        }
    }
    
    /**
     * 获取用户收藏列表
     */
    @GetMapping("/list")
    public Result<Map<String, Object>> getUserFavorites(
            @RequestParam String targetType,
            HttpServletRequest request) {
        try {
            Long userId = getUserIdFromToken(request);
            if (userId == null) {
                return Result.error("请先登录");
            }
            
            List<Map<String, Object>> favorites = favoriteMapper.selectUserFavorites(userId, targetType);
            Map<String, Object> data = new HashMap<>();
            data.put("list", favorites);
            return Result.success(data);
        } catch (Exception e) {
            return Result.error("获取收藏列表失败：" + e.getMessage());
        }
    }
    
    /**
     * 更新收藏计数
     */
    private void updateFavoriteCount(String targetType, Long targetId, int delta) {
        try {
            if ("ARTICLE".equals(targetType)) {
                com.childhealth.platform.entity.Article article = articleMapper.selectById(targetId);
                if (article != null) {
                    int newCount = Math.max(0, (article.getFavoriteCount() != null ? article.getFavoriteCount() : 0) + delta);
                    article.setFavoriteCount(newCount);
                    articleMapper.updateById(article);
                }
            } else if ("DISEASE".equals(targetType)) {
                // 疾病收藏计数更新（如果需要的话）
                // Disease disease = diseaseMapper.selectById(targetId);
                // ...
            }
        } catch (Exception e) {
            System.err.println("更新收藏计数失败: " + e.getMessage());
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

