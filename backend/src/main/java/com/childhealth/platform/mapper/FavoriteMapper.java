package com.childhealth.platform.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.childhealth.platform.entity.Favorite;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

/**
 * 收藏Mapper接口
 * @author Child Health Platform Team
 */
@Mapper
public interface FavoriteMapper extends BaseMapper<Favorite> {
    
    /**
     * 检查用户是否已收藏
     */
    int checkFavorite(@Param("userId") Long userId, 
                     @Param("targetType") String targetType, 
                     @Param("targetId") Long targetId);
    
    /**
     * 删除收藏
     */
    int deleteFavorite(@Param("userId") Long userId, 
                      @Param("targetType") String targetType, 
                      @Param("targetId") Long targetId);
    
    /**
     * 获取用户收藏列表
     */
    List<Map<String, Object>> selectUserFavorites(@Param("userId") Long userId,
                                                   @Param("targetType") String targetType);
}
