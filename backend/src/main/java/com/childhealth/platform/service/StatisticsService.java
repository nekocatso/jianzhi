package com.childhealth.platform.service;

import java.util.Map;

/**
 * 统计服务接口
 * @author Child Health Platform Team
 */
public interface StatisticsService {
    
    /**
     * 获取总体统计数据
     */
    Map<String, Object> getOverviewStatistics();
    
    /**
     * 获取访问趋势数据
     */
    Map<String, Object> getVisitTrend(Integer days);
    
    /**
     * 获取用户活跃度数据
     */
    Map<String, Object> getUserActivity(Integer days);
}

