package com.childhealth.platform.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Article;
import com.childhealth.platform.mapper.ArticleMapper;
import com.childhealth.platform.service.ArticleService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 文章服务实现
 * @author Child Health Platform Team
 */
@Service
public class ArticleServiceImpl implements ArticleService {
    
    @Autowired
    private ArticleMapper articleMapper;
    
    @Override
    @Transactional
    public Article createArticle(Article article) {
        article.setViewCount(0);
        article.setLikeCount(0);
        article.setFavoriteCount(0);
        article.setCommentCount(0);
        article.setIsFeatured(0);
        article.setIsTop(0);
        
        if (article.getStatus() == null) {
            article.setStatus("DRAFT");
        }
        
        articleMapper.insert(article);
        return article;
    }
    
    @Override
    public boolean updateArticle(Article article) {
        return articleMapper.updateById(article) > 0;
    }
    
    @Override
    public boolean deleteArticle(Long id) {
        return articleMapper.deleteById(id) > 0;
    }
    
    @Override
    public Article getById(Long id) {
        return articleMapper.selectDetailById(id);
    }
    
    @Override
    public IPage<Article> getArticlePage(Integer current, Integer size, String keyword, String type, Long categoryId, String status) {
        Page<Article> page = new Page<>(current, size);
        return articleMapper.selectPageWithInfo(page, keyword, type, categoryId, status);
    }
    
    @Override
    @Transactional
    public boolean auditArticle(Long id, String status, String remarks, Long auditorId) {
        Article article = new Article();
        article.setId(id);
        article.setStatus(status);
        article.setAuditRemarks(remarks);
        article.setAuditBy(auditorId);
        article.setAuditAt(LocalDateTime.now());
        
        if ("PUBLISHED".equals(status)) {
            article.setPublishedAt(LocalDateTime.now());
        }
        
        return articleMapper.updateById(article) > 0;
    }
    
    @Override
    public boolean publishArticle(Long id) {
        Article article = new Article();
        article.setId(id);
        article.setStatus("PUBLISHED");
        article.setPublishedAt(LocalDateTime.now());
        return articleMapper.updateById(article) > 0;
    }
    
    @Override
    public void incrementViewCount(Long id) {
        Article article = articleMapper.selectById(id);
        if (article != null) {
            article.setViewCount(article.getViewCount() + 1);
            articleMapper.updateById(article);
        }
    }
    
    @Override
    public List<Article> getFeaturedArticles(Integer limit) {
        return articleMapper.selectFeaturedArticles(limit);
    }
    
    @Override
    public List<Article> getHotArticles(Integer limit) {
        return articleMapper.selectHotArticles(limit);
    }
    
    @Override
    public List<Article> getRecommendedArticles(Long userId, Integer limit) {
        return articleMapper.selectRecommendedByHistory(userId, limit);
    }
    
    @Override
    public boolean toggleFeatured(Long id) {
        Article article = articleMapper.selectById(id);
        if (article != null) {
            article.setIsFeatured(article.getIsFeatured() == 1 ? 0 : 1);
            return articleMapper.updateById(article) > 0;
        }
        return false;
    }
    
    @Override
    public boolean toggleTop(Long id) {
        Article article = articleMapper.selectById(id);
        if (article != null) {
            article.setIsTop(article.getIsTop() == 1 ? 0 : 1);
            return articleMapper.updateById(article) > 0;
        }
        return false;
    }
}

