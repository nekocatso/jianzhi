package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 症状实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("symptoms")
public class Symptom extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private String name;
    
    private String description;
    
    private String severity;
}

