package com.childhealth.platform.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.childhealth.platform.common.PageResult;
import com.childhealth.platform.common.Result;
import com.childhealth.platform.entity.Answer;
import com.childhealth.platform.entity.Question;
import com.childhealth.platform.service.QuestionService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

/**
 * 问题控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/question")
@CrossOrigin
public class QuestionController {
    
    @Autowired
    private QuestionService questionService;
    
    /**
     * 分页查询问题
     */
    @GetMapping("/page")
    public Result<PageResult<Question>> getQuestionPage(
            @RequestParam(defaultValue = "1") Integer current,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String status) {
        IPage<Question> page = questionService.getQuestionPage(current, size, keyword, status);
        PageResult<Question> result = new PageResult<>(page.getRecords(), page.getTotal(), page.getCurrent(), page.getSize());
        return Result.success(result);
    }
    
    /**
     * 根据ID查询问题详情
     */
    @GetMapping("/{id}")
    public Result<Question> getQuestionById(@PathVariable Long id) {
        Question question = questionService.getById(id);
        if (question != null) {
            questionService.incrementViewCount(id);
            return Result.success(question);
        }
        return Result.error("问题不存在");
    }
    
    /**
     * 创建问题
     */
    @PostMapping
    public Result<Question> createQuestion(@RequestBody Question question) {
        Question created = questionService.createQuestion(question);
        return Result.success("提问成功", created);
    }
    
    /**
     * 更新问题
     */
    @PutMapping("/{id}")
    public Result<Void> updateQuestion(@PathVariable Long id, @RequestBody Question question) {
        question.setId(id);
        boolean success = questionService.updateQuestion(question);
        return success ? Result.success("更新成功", null) : Result.error("更新失败");
    }
    
    /**
     * 删除问题
     */
    @DeleteMapping("/{id}")
    public Result<Void> deleteQuestion(@PathVariable Long id) {
        boolean success = questionService.deleteQuestion(id);
        return success ? Result.success("删除成功", null) : Result.error("删除失败");
    }
    
    /**
     * 创建回答
     */
    @PostMapping("/answer")
    public Result<Answer> createAnswer(@RequestBody Answer answer) {
        Answer created = questionService.createAnswer(answer);
        return Result.success("回答成功", created);
    }
    
    /**
     * 设置最佳答案
     */
    @PostMapping("/answer/best/{id}")
    public Result<Void> setBestAnswer(@PathVariable Long id) {
        boolean success = questionService.setBestAnswer(id);
        return success ? Result.success("设置成功", null) : Result.error("设置失败");
    }
    
    /**
     * 关闭问题
     */
    @PostMapping("/close/{id}")
    public Result<Void> closeQuestion(@PathVariable Long id) {
        boolean success = questionService.closeQuestion(id);
        return success ? Result.success("关闭成功", null) : Result.error("关闭失败");
    }
}

