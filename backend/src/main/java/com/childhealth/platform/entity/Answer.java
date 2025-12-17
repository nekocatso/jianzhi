package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

/**
 * 回答实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("answers")
public class Answer extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private Long questionId;
    
    private Long doctorId;
    
    private String content;
    
    private Integer likeCount;
    
    private Integer isBest;
    
    private Integer status;
    
    @TableField(exist = false)
    private User doctor;
}

