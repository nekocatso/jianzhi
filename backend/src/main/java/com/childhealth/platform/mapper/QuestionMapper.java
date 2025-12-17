package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Question;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/**
 * 问题 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface QuestionMapper extends BaseMapper<Question> {
    
    /**
     * 分页查询问题（含关联信息）
     */
    IPage<Question> selectPageWithInfo(Page<?> page, 
                                       @Param("keyword") String keyword,
                                       @Param("status") String status);
    
    /**
     * 根据ID查询问题详情（含关联信息）
     */
    Question selectDetailById(@Param("id") Long id);
}

