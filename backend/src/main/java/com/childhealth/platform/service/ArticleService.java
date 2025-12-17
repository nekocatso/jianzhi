package com.childhealth.platform.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Article;

import java.util.List;

/**
 * 文章服务接口
 * @author Child Health Platform Team
 */
public interface ArticleService {
    
    /**
     * 创建文章
     */
    Article createArticle(Article article);
    
    /**
     * 更新文章
     */
    boolean updateArticle(Article article);
    
    /**
     * 删除文章
     */
    boolean deleteArticle(Long id);
    
    /**
     * 根据ID查询文章详情
     */
    Article getById(Long id);
    
    /**
     * 分页查询文章
     */
    IPage<Article> getArticlePage(Integer current, Integer size, String keyword, String type, Long categoryId, String status);
    
    /**
     * 审核文章
     */
    boolean auditArticle(Long id, String status, String remarks, Long auditorId);
    
    /**
     * 发布文章
     */
    boolean publishArticle(Long id);
    
    /**
     * 增加浏览量
     */
    void incrementViewCount(Long id);
    
    /**
     * 获取推荐文章
     */
    List<Article> getFeaturedArticles(Integer limit);
    
    /**
     * 获取热门文章
     */
    List<Article> getHotArticles(Integer limit);
    
    /**
     * 根据用户浏览历史推荐文章
     */
    List<Article> getRecommendedArticles(Long userId, Integer limit);
    
    /**
     * 切换推荐状态
     */
    boolean toggleFeatured(Long id);
    
    /**
     * 切换置顶状态
     */
    boolean toggleTop(Long id);
}

