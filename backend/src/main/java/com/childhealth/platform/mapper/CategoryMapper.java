package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.Category;
import org.apache.ibatis.annotations.Mapper;

import java.util.List;

/**
 * 分类 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface CategoryMapper extends BaseMapper<Category> {
    
    /**
     * 查询所有启用的分类
     */
    List<Category> selectAllEnabled();
    
    /**
     * 查询分类树
     */
    List<Category> selectCategoryTree();
}

