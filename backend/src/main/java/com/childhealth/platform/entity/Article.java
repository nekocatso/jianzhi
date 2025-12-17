package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.TableField;
import com.baomidou.mybatisplus.annotation.TableName;
import com.childhealth.platform.common.BaseEntity;
import com.fasterxml.jackson.annotation.JsonFormat;
import lombok.Data;
import lombok.EqualsAndHashCode;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 文章实体
 * @author Child Health Platform Team
 */
@Data
@EqualsAndHashCode(callSuper = true)
@TableName("articles")
public class Article extends BaseEntity {
    
    private static final long serialVersionUID = 1L;
    
    private String title;
    
    private String summary;
    
    private String content;
    
    private String type;
    
    private Long categoryId;
    
    private Long diseaseId;
    
    private Long authorId;
    
    private String thumbnail;
    
    private String videoUrl;
    
    private Integer isFeatured;
    
    private Integer isTop;
    
    private Integer viewCount;
    
    private Integer likeCount;
    
    private Integer favoriteCount;
    
    private Integer commentCount;
    
    private String status;
    
    private Long auditBy;
    
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime auditAt;
    
    private String auditRemarks;
    
    @JsonFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime publishedAt;
    
    @TableField(exist = false)
    private Category category;
    
    @TableField(exist = false)
    private Disease disease;
    
    @TableField(exist = false)
    private User author;
    
    @TableField(exist = false)
    private User auditor;
    
    @TableField(exist = false)
    private List<Tag> tags;
}

