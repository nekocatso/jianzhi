package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.Symptom;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 症状 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface SymptomMapper extends BaseMapper<Symptom> {
    
    /**
     * 根据疾病ID查询症状
     */
    List<Symptom> selectByDiseaseId(@Param("diseaseId") Long diseaseId);
}

