package com.childhealth.platform.service;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.childhealth.platform.entity.User;

/**
 * 用户服务接口
 * @author Child Health Platform Team
 */
public interface UserService {
    
    /**
     * 用户注册
     */
    User register(User user);
    
    /**
     * 用户登录
     */
    String login(String username, String password);
    
    /**
     * 根据用户名查询
     */
    User getByUsername(String username);
    
    /**
     * 根据ID查询
     */
    User getById(Long id);
    
    /**
     * 更新用户信息
     */
    boolean updateUser(User user);
    
    /**
     * 修改密码
     */
    boolean changePassword(Long userId, String oldPassword, String newPassword);
    
    /**
     * 分页查询用户
     */
    IPage<User> getUserPage(Integer current, Integer size, String keyword, String role);
    
    /**
     * 禁用/启用用户
     */
    boolean toggleUserStatus(Long userId);
    
    /**
     * 更新最后登录时间
     */
    void updateLastLoginTime(Long userId);
}

