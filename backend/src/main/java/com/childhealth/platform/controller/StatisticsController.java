package com.childhealth.platform.controller;

import com.childhealth.platform.common.Result;
import com.childhealth.platform.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 统计控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/statistics")
@CrossOrigin
public class StatisticsController {
    
    @Autowired
    private StatisticsService statisticsService;
    
    /**
     * 获取总体统计数据
     */
    @GetMapping("/overview")
    public Result<Map<String, Object>> getOverview() {
        System.out.println("====== 统计API被调用 ======");
        Map<String, Object> data = statisticsService.getOverviewStatistics();
        System.out.println("统计数据: " + data);
        Result<Map<String, Object>> result = Result.success(data);
        System.out.println("返回结果: " + result);
        return result;
    }
    
    /**
     * 获取访问趋势数据（最近7天）
     */
    @GetMapping("/visit-trend")
    public Result<Map<String, Object>> getVisitTrend(@RequestParam(defaultValue = "7") Integer days) {
        Map<String, Object> data = statisticsService.getVisitTrend(days);
        return Result.success(data);
    }
    
    /**
     * 获取用户活跃度数据（最近7天）
     */
    @GetMapping("/user-activity")
    public Result<Map<String, Object>> getUserActivity(@RequestParam(defaultValue = "7") Integer days) {
        Map<String, Object> data = statisticsService.getUserActivity(days);
        return Result.success(data);
    }
}

