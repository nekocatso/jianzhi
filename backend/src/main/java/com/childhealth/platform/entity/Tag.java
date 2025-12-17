package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 标签实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("tags")
public class Tag extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private String name;
    
    private Integer usageCount;
}

