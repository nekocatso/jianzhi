package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.List;

/**
 * 问题实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("questions")
public class Question extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private Long userId;
    
    private String title;
    
    private String content;
    
    private Long diseaseId;
    
    private String childAge;
    
    private Integer isAnonymous;
    
    private String status;
    
    private Integer viewCount;
    
    @TableField(exist = false)
    private User user;
    
    @TableField(exist = false)
    private Disease disease;
    
    @TableField(exist = false)
    private List<Answer> answers;
}

