package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.Comment;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 评论 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface CommentMapper extends BaseMapper<Comment> {
    
    /**
     * 查询目标的评论列表（含用户信息）
     */
    List<Comment> selectByTarget(@Param("targetType") String targetType, 
                                  @Param("targetId") Long targetId);
}

