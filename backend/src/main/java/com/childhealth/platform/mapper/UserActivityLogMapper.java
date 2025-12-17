package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.UserActivityLog;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

/**
 * 用户活动日志Mapper接口
 * @author Child Health Platform Team
 */
@Mapper
public interface UserActivityLogMapper extends BaseMapper<UserActivityLog> {
    
    /**
     * 按日期统计活跃用户数
     * @param days 最近几天
     * @return 日期和活跃用户数列表
     */
    List<Map<String, Object>> countActiveUsersByDate(@Param("days") Integer days);
}

