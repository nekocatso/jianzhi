package com.childhealth.platform.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.QueryWrapper;
import com.childhealth.platform.entity.Article;
import com.childhealth.platform.entity.Disease;
import com.childhealth.platform.entity.Question;
import com.childhealth.platform.entity.User;
import com.childhealth.platform.mapper.*;
import com.childhealth.platform.service.StatisticsService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * 统计服务实现
 * @author Child Health Platform Team
 */
@Service
public class StatisticsServiceImpl implements StatisticsService {
    
    @Autowired
    private UserMapper userMapper;
    
    @Autowired
    private ArticleMapper articleMapper;
    
    @Autowired
    private DiseaseMapper diseaseMapper;
    
    @Autowired
    private QuestionMapper questionMapper;
    
    @Autowired
    private VisitLogMapper visitLogMapper;
    
    @Autowired
    private UserActivityLogMapper userActivityLogMapper;
    
    @Override
    public Map<String, Object> getOverviewStatistics() {
        Map<String, Object> result = new HashMap<>();
        
        // 统计总数
        result.put("userCount", userMapper.selectCount(null));
        result.put("articleCount", articleMapper.selectCount(null));
        result.put("diseaseCount", diseaseMapper.selectCount(null));
        result.put("questionCount", questionMapper.selectCount(null));
        
        // 统计浏览量总数
        QueryWrapper<Article> articleWrapper = new QueryWrapper<>();
        List<Article> articles = articleMapper.selectList(articleWrapper);
        int totalArticleViews = articles.stream()
            .mapToInt(a -> a.getViewCount() != null ? a.getViewCount() : 0)
            .sum();
        result.put("totalArticleViews", totalArticleViews);
        
        QueryWrapper<Disease> diseaseWrapper = new QueryWrapper<>();
        List<Disease> diseases = diseaseMapper.selectList(diseaseWrapper);
        int totalDiseaseViews = diseases.stream()
            .mapToInt(d -> d.getViewCount() != null ? d.getViewCount() : 0)
            .sum();
        result.put("totalDiseaseViews", totalDiseaseViews);
        
        result.put("totalViews", totalArticleViews + totalDiseaseViews);
        
        return result;
    }
    
    @Override
    public Map<String, Object> getVisitTrend(Integer days) {
        Map<String, Object> result = new HashMap<>();
        
        // 从数据库查询真实访问量统计
        List<Map<String, Object>> visitStats = visitLogMapper.countByDate(days);
        
        // 构建日期到访问量的映射
        Map<String, Integer> dateViewMap = new HashMap<>();
        for (Map<String, Object> stat : visitStats) {
            String date = (String) stat.get("date");
            Long count = (Long) stat.get("count");
            dateViewMap.put(date, count.intValue());
        }
        
        // 生成完整的日期列表（补充没有访问量的日期为0）
        List<String> dates = new ArrayList<>();
        List<Integer> views = new ArrayList<>();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM-dd");
        LocalDate today = LocalDate.now();
        
        for (int i = days - 1; i >= 0; i--) {
            LocalDate date = today.minusDays(i);
            String dateStr = date.format(formatter);
            dates.add(dateStr);
            views.add(dateViewMap.getOrDefault(dateStr, 0));
        }
        
        result.put("dates", dates);
        result.put("views", views);
        
        return result;
    }
    
    @Override
    public Map<String, Object> getUserActivity(Integer days) {
        Map<String, Object> result = new HashMap<>();
        
        // 从数据库查询真实活跃用户统计
        List<Map<String, Object>> activityStats = userActivityLogMapper.countActiveUsersByDate(days);
        
        // 构建日期到活跃用户数的映射
        Map<String, Integer> dateUserMap = new HashMap<>();
        for (Map<String, Object> stat : activityStats) {
            String date = (String) stat.get("date");
            Long count = (Long) stat.get("count");
            dateUserMap.put(date, count.intValue());
        }
        
        // 生成完整的日期列表（补充没有活跃用户的日期为0）
        List<String> dates = new ArrayList<>();
        List<Integer> activeUsers = new ArrayList<>();
        DateTimeFormatter formatter = DateTimeFormatter.ofPattern("MM-dd");
        LocalDate today = LocalDate.now();
        
        for (int i = days - 1; i >= 0; i--) {
            LocalDate date = today.minusDays(i);
            String dateStr = date.format(formatter);
            dates.add(dateStr);
            activeUsers.add(dateUserMap.getOrDefault(dateStr, 0));
        }
        
        result.put("dates", dates);
        result.put("activeUsers", activeUsers);
        
        return result;
    }
}

