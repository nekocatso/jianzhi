package com.childhealth.platform.service.impl;

import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.Answer;
import com.childhealth.platform.entity.Question;
import com.childhealth.platform.mapper.AnswerMapper;
import com.childhealth.platform.mapper.QuestionMapper;
import com.childhealth.platform.service.QuestionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 问题服务实现
 * @author Child Health Platform Team
 */
@Service
public class QuestionServiceImpl implements QuestionService {
    
    @Autowired
    private QuestionMapper questionMapper;
    
    @Autowired
    private AnswerMapper answerMapper;
    
    @Override
    public Question createQuestion(Question question) {
        question.setStatus("PENDING");
        question.setViewCount(0);
        questionMapper.insert(question);
        return question;
    }
    
    @Override
    public boolean updateQuestion(Question question) {
        return questionMapper.updateById(question) > 0;
    }
    
    @Override
    public boolean deleteQuestion(Long id) {
        return questionMapper.deleteById(id) > 0;
    }
    
    @Override
    public Question getById(Long id) {
        Question question = questionMapper.selectDetailById(id);
        if (question != null) {
            // 加载答案列表（含医生信息）
            question.setAnswers(answerMapper.selectByQuestionId(id));
        }
        return question;
    }
    
    @Override
    public IPage<Question> getQuestionPage(Integer current, Integer size, String keyword, String status) {
        Page<Question> page = new Page<>(current, size);
        return questionMapper.selectPageWithInfo(page, keyword, status);
    }
    
    @Override
    public void incrementViewCount(Long id) {
        Question question = questionMapper.selectById(id);
        if (question != null) {
            question.setViewCount(question.getViewCount() + 1);
            questionMapper.updateById(question);
        }
    }
    
    @Override
    @Transactional
    public Answer createAnswer(Answer answer) {
        answer.setLikeCount(0);
        answer.setIsBest(0);
        answer.setStatus(1);
        answerMapper.insert(answer);
        
        // 更新问题状态为已回答
        Question question = new Question();
        question.setId(answer.getQuestionId());
        question.setStatus("ANSWERED");
        questionMapper.updateById(question);
        
        return answer;
    }
    
    @Override
    @Transactional
    public boolean setBestAnswer(Long answerId) {
        Answer answer = answerMapper.selectById(answerId);
        if (answer == null) {
            return false;
        }
        
        // 清除该问题的其他最佳答案
        LambdaUpdateWrapper<Answer> wrapper = new LambdaUpdateWrapper<>();
        wrapper.eq(Answer::getQuestionId, answer.getQuestionId())
               .set(Answer::getIsBest, 0);
        answerMapper.update(null, wrapper);
        
        // 设置当前答案为最佳答案
        answer.setIsBest(1);
        return answerMapper.updateById(answer) > 0;
    }
    
    @Override
    public boolean closeQuestion(Long id) {
        Question question = new Question();
        question.setId(id);
        question.setStatus("CLOSED");
        return questionMapper.updateById(question) > 0;
    }
}

