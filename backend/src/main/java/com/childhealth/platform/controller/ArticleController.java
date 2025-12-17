package com.childhealth.platform.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.childhealth.platform.common.PageResult;
import com.childhealth.platform.common.Result;
import com.childhealth.platform.entity.Article;
import com.childhealth.platform.entity.VisitLog;
import com.childhealth.platform.mapper.VisitLogMapper;
import com.childhealth.platform.service.ArticleService;
import com.childhealth.platform.util.JwtUtil;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import java.util.List;
import java.util.Map;

/**
 * 文章控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/article")
@CrossOrigin
public class ArticleController {
    
    @Autowired
    private ArticleService articleService;
    
    @Autowired
    private VisitLogMapper visitLogMapper;
    
    @Autowired
    private JwtUtil jwtUtil;
    
    /**
     * 分页查询文章
     */
    @GetMapping("/page")
    public Result<PageResult<Article>> getArticlePage(
            @RequestParam(defaultValue = "1") Integer current,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String type,
            @RequestParam(required = false) Long categoryId,
            @RequestParam(required = false) String status) {
        IPage<Article> page = articleService.getArticlePage(current, size, keyword, type, categoryId, status);
        PageResult<Article> result = new PageResult<>(page.getRecords(), page.getTotal(), page.getCurrent(), page.getSize());
        return Result.success(result);
    }
    
    /**
     * 根据ID查询文章详情
     */
    @GetMapping("/{id}")
    public Result<Article> getArticleById(@PathVariable Long id, HttpServletRequest request) {
        Article article = articleService.getById(id);
        if (article != null) {
            articleService.incrementViewCount(id);
            
            // 记录访问日志
            try {
                VisitLog visitLog = new VisitLog();
                visitLog.setTargetType("ARTICLE");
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
            
            return Result.success(article);
        }
        return Result.error("文章不存在");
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
     * 创建文章
     */
    @PostMapping
    public Result<Article> createArticle(@RequestBody Article article, HttpServletRequest request) {
        // 从token中获取当前用户ID作为作者ID
        Long userId = getUserIdFromToken(request);
        if (userId == null) {
            return Result.error("请先登录");
        }
        article.setAuthorId(userId);
        
        Article created = articleService.createArticle(article);
        return Result.success("创建成功", created);
    }
    
    /**
     * 更新文章
     */
    @PutMapping("/{id}")
    public Result<Void> updateArticle(@PathVariable Long id, @RequestBody Article article, HttpServletRequest request) {
        // 验证用户是否登录
        Long userId = getUserIdFromToken(request);
        if (userId == null) {
            return Result.error("请先登录");
        }
        
        article.setId(id);
        // 保持原作者ID不变，只有首次创建时设置author_id
        boolean success = articleService.updateArticle(article);
        return success ? Result.success("更新成功", null) : Result.error("更新失败");
    }
    
    /**
     * 删除文章
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteArticle(@PathVariable Long id) {
        boolean success = articleService.deleteArticle(id);
        return success ? Result.success("删除成功", null) : Result.error("删除失败");
    }
    
    /**
     * 审核文章
     */
    @PostMapping("/audit/{id}")
    public Result<Void> auditArticle(@PathVariable Long id, @RequestBody Map<String, Object> data) {
        String status = data.get("status").toString();
        String remarks = data.get("remarks") != null ? data.get("remarks").toString() : "";
        Long auditorId = Long.parseLong(data.get("auditorId").toString());
        
        boolean success = articleService.auditArticle(id, status, remarks, auditorId);
        return success ? Result.success("审核成功", null) : Result.error("审核失败");
    }
    
    /**
     * 发布文章
     */
    @PostMapping("/publish/{id}")
    public Result<Void> publishArticle(@PathVariable Long id) {
        boolean success = articleService.publishArticle(id);
        return success ? Result.success("发布成功", null) : Result.error("发布失败");
    }
    
    /**
     * 切换推荐状态
     */
    @PostMapping("/toggle-featured/{id}")
    public Result<Void> toggleFeatured(@PathVariable Long id) {
        boolean success = articleService.toggleFeatured(id);
        return success ? Result.success("操作成功", null) : Result.error("操作失败");
    }
    
    /**
     * 切换置顶状态
     */
    @PostMapping("/toggle-top/{id}")
    public Result<Void> toggleTop(@PathVariable Long id) {
        boolean success = articleService.toggleTop(id);
        return success ? Result.success("操作成功", null) : Result.error("操作失败");
    }
    
    /**
     * 获取推荐文章
     */
    @GetMapping("/featured")
    public Result<List<Article>> getFeaturedArticles(@RequestParam(defaultValue = "10") Integer limit) {
        List<Article> articles = articleService.getFeaturedArticles(limit);
        return Result.success(articles);
    }
    
    /**
     * 获取热门文章
     */
    @GetMapping("/hot")
    public Result<List<Article>> getHotArticles(@RequestParam(defaultValue = "10") Integer limit) {
        List<Article> articles = articleService.getHotArticles(limit);
        return Result.success(articles);
    }
    
    /**
     * 获取推荐文章（基于用户历史）
     */
    @GetMapping("/recommended")
    public Result<List<Article>> getRecommendedArticles(
            @RequestParam Long userId,
            @RequestParam(defaultValue = "10") Integer limit) {
        List<Article> articles = articleService.getRecommendedArticles(userId, limit);
        return Result.success(articles);
    }
}

