package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Article;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 文章 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface ArticleMapper extends BaseMapper<Article> {
    
    /**
     * 分页查询文章（含关联信息）
     */
    IPage<Article> selectPageWithInfo(Page<?> page, 
                                      @Param("keyword") String keyword, 
                                      @Param("type") String type,
                                      @Param("categoryId") Long categoryId,
                                      @Param("status") String status);
    
    /**
     * 根据ID查询文章详情（含关联信息）
     */
    Article selectDetailById(@Param("id") Long id);
    
    /**
     * 查询推荐文章
     */
    List<Article> selectFeaturedArticles(@Param("limit") Integer limit);
    
    /**
     * 查询热门文章
     */
    List<Article> selectHotArticles(@Param("limit") Integer limit);
    
    /**
     * 根据用户浏览历史推荐文章
     */
    List<Article> selectRecommendedByHistory(@Param("userId") Long userId, @Param("limit") Integer limit);
}

