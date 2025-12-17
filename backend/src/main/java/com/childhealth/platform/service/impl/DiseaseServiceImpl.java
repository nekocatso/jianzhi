package com.childhealth.platform.service.impl;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Disease;
import com.childhealth.platform.mapper.DiseaseMapper;
import com.childhealth.platform.service.DiseaseService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.util.List;

/**
 * 疾病服务实现
 * @author Child Health Platform Team
 */
@Service
public class DiseaseServiceImpl implements DiseaseService {
    
    @Autowired
    private DiseaseMapper diseaseMapper;
    
    @Override
    public Disease createDisease(Disease disease) {
        disease.setViewCount(0);
        disease.setStatus(1);
        diseaseMapper.insert(disease);
        return disease;
    }
    
    @Override
    public boolean updateDisease(Disease disease) {
        return diseaseMapper.updateById(disease) > 0;
    }
    
    @Override
    public boolean deleteDisease(Long id) {
        return diseaseMapper.deleteById(id) > 0;
    }
    
    @Override
    public Disease getById(Long id) {
        return diseaseMapper.selectDetailById(id);
    }
    
    @Override
    public IPage<Disease> getDiseasePage(Integer current, Integer size, String keyword, Long categoryId) {
        Page<Disease> page = new Page<>(current, size);
        return diseaseMapper.selectPageWithCategory(page, keyword, categoryId);
    }
    
    @Override
    public IPage<Disease> getAdminDiseasePage(Integer current, Integer size, String keyword, Long categoryId) {
        Page<Disease> page = new Page<>(current, size);
        return diseaseMapper.selectAdminPageWithCategory(page, keyword, categoryId);
    }
    
    @Override
    public List<Disease> getDiseasesBySymptoms(List<Long> symptomIds) {
        return diseaseMapper.selectBySymptoms(symptomIds);
    }
    
    @Override
    public void incrementViewCount(Long id) {
        Disease disease = diseaseMapper.selectById(id);
        if (disease != null) {
            disease.setViewCount(disease.getViewCount() + 1);
            diseaseMapper.updateById(disease);
        }
    }
}

