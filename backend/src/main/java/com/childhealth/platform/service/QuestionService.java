package com.childhealth.platform.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Answer;
import com.childhealth.platform.entity.Question;

/**
 * 问题服务接口
 * @author Child Health Platform Team
 */
public interface QuestionService {
    
    /**
     * 创建问题
     */
    Question createQuestion(Question question);
    
    /**
     * 更新问题
     */
    boolean updateQuestion(Question question);
    
    /**
     * 删除问题
     */
    boolean deleteQuestion(Long id);
    
    /**
     * 根据ID查询问题详情
     */
    Question getById(Long id);
    
    /**
     * 分页查询问题
     */
    IPage<Question> getQuestionPage(Integer current, Integer size, String keyword, String status);
    
    /**
     * 增加浏览量
     */
    void incrementViewCount(Long id);
    
    /**
     * 创建回答
     */
    Answer createAnswer(Answer answer);
    
    /**
     * 设置最佳答案
     */
    boolean setBestAnswer(Long answerId);
    
    /**
     * 关闭问题
     */
    boolean closeQuestion(Long id);
}

