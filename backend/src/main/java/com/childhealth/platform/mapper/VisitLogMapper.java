package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.VisitLog;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

/**
 * 访问日志Mapper接口
 * @author Child Health Platform Team
 */
@Mapper
public interface VisitLogMapper extends BaseMapper<VisitLog> {
    
    /**
     * 按日期统计访问量
     * @param days 最近几天
     * @return 日期和访问量列表
     */
    List<Map<String, Object>> countByDate(@Param("days") Integer days);
    
    /**
     * 获取用户浏览历史
     */
    List<Map<String, Object>> selectUserHistory(@Param("userId") Long userId,
                                                 @Param("targetType") String targetType);
    
    /**
     * 删除用户浏览历史
     */
    int deleteUserHistory(@Param("userId") Long userId,
                          @Param("targetType") String targetType);
}

