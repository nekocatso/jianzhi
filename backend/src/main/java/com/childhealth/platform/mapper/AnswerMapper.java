package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.Answer;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 回答 Mapper
 * @author Child Health Platform Team
 */
@Mapper
public interface AnswerMapper extends BaseMapper<Answer> {
    
    /**
     * 根据问题ID查询回答列表（含医生信息）
     */
    List<Answer> selectByQuestionId(@Param("questionId") Long questionId);
}

