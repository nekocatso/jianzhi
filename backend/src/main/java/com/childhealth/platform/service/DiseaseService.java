package com.childhealth.platform.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Disease;

import java.util.List;

/**
 * 疾病服务接口
 * @author Child Health Platform Team
 */
public interface DiseaseService {
    
    /**
     * 创建疾病
     */
    Disease createDisease(Disease disease);
    
    /**
     * 更新疾病
     */
    boolean updateDisease(Disease disease);
    
    /**
     * 删除疾病
     */
    boolean deleteDisease(Long id);
    
    /**
     * 根据ID查询疾病详情
     */
    Disease getById(Long id);
    
    /**
     * 分页查询疾病（仅已上架）
     */
    IPage<Disease> getDiseasePage(Integer current, Integer size, String keyword, Long categoryId);
    
    /**
     * 管理后台分页查询疾病（所有状态）
     */
    IPage<Disease> getAdminDiseasePage(Integer current, Integer size, String keyword, Long categoryId);
    
    /**
     * 根据症状查询相关疾病
     */
    List<Disease> getDiseasesBySymptoms(List<Long> symptomIds);
    
    /**
     * 增加浏览量
     */
    void incrementViewCount(Long id);
}

