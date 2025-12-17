package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 浏览历史实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("view_history")
public class ViewHistory extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private Long userId;
    
    private String targetType;
    
    private Long targetId;
    
    private Integer viewDuration;
}

