package com.childhealth.platform.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

/**
 * 用户活动日志实体
 * @author Child Health Platform Team
 */
@Data
@TableName("user_activity_logs")
public class UserActivityLog {
    
    /**
     * 主键ID
     */
    @TableId(type = IdType.AUTO)
    private Long id;
    
    /**
     * 用户ID
     */
    private Long userId;
    
    /**
     * 活动类型（LOGIN-登录, VIEW-查看, COMMENT-评论, LIKE-点赞）
     */
    private String activityType;
    
    /**
     * 目标类型
     */
    private String targetType;
    
    /**
     * 目标ID
     */
    private Long targetId;
    
    /**
     * 活动时间
     */
    private LocalDateTime createdAt;
}

