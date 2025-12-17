package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.util.List;

/**
 * 疾病分类实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("categories")
public class Category extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private String name;
    
    private Long parentId;
    
    private String description;
    
    private String icon;
    
    private Integer sortOrder;
    
    private Integer status;
    
    @TableField(exist = false)
    private List<Category> children;
}

