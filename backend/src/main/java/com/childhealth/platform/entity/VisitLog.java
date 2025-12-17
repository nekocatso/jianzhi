package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 访问日志实体
 * @author Child Health Platform Team
 */
@Data
@TableName("visit_logs")
public class VisitLog {
    
    /**
     * 主键ID
     */
    @TableId(type = IdType.AUTO)
    private Long id;
    
    /**
     * 用户ID（未登录为NULL）
     */
    private Long userId;
    
    /**
     * 访问目标类型（ARTICLE-文章, DISEASE-疾病）
     */
    private String targetType;
    
    /**
     * 目标ID
     */
    private Long targetId;
    
    /**
     * IP地址
     */
    private String ip;
    
    /**
     * 访问时间
     */
    private LocalDateTime createdAt;
}

