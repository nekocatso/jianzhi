package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.List;

/**
 * 疾病信息实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("diseases")
public class Disease extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private String name;
    
    private Long categoryId;
    
    private String alias;
    
    private String description;
    
    private String symptoms;
    
    private String causes;
    
    private String prevention;
    
    private String treatment;
    
    private String complications;
    
    private String prognosis;
    
    private String ageRange;
    
    private String severity;
    
    private Integer isContagious;
    
    private String incubationPeriod;
    
    private String thumbnail;
    
    private Integer viewCount;
    
    private Integer status;
    
    private Long createdBy;
    
    @TableField(exist = false)
    private Category category;
    
    @TableField(exist = false)
    private User creator;
    
    @TableField(exist = false)
    private List<Symptom> symptomList;
}

