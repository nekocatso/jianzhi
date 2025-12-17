package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Disease;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 疾病 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface DiseaseMapper extends BaseMapper<Disease> {
    
    /**
     * 分页查询疾病（含分类信息）- 仅查询已上架
     */
    IPage<Disease> selectPageWithCategory(Page<?> page, @Param("keyword") String keyword, @Param("categoryId") Long categoryId);
    
    /**
     * 管理后台分页查询疾病（含分类信息）- 查询所有状态
     */
    IPage<Disease> selectAdminPageWithCategory(Page<?> page, @Param("keyword") String keyword, @Param("categoryId") Long categoryId);
    
    /**
     * 根据ID查询疾病详情（含关联信息）
     */
    Disease selectDetailById(@Param("id") Long id);
    
    /**
     * 根据症状查询相关疾病
     */
    List<Disease> selectBySymptoms(@Param("symptomIds") List<Long> symptomIds);
}

