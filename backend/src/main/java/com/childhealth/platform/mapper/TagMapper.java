package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.Tag;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 标签 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface TagMapper extends BaseMapper<Tag> {
    
    /**
     * 根据文章ID查询标签
     */
    List<Tag> selectByArticleId(@Param("articleId") Long articleId);
    
    /**
     * 查询热门标签
     */
    List<Tag> selectHotTags(@Param("limit") Integer limit);
}

