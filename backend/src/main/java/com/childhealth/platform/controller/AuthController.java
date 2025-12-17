package com.childhealth.platform.controller;

import com.childhealth.platform.common.Result;
import com.childhealth.platform.entity.User;
import com.childhealth.platform.entity.UserActivityLog;
import com.childhealth.platform.mapper.UserActivityLogMapper;
import com.childhealth.platform.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import javax.validation.Valid;
import java.util.HashMap;
import java.util.Map;

/**
 * 认证控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/auth")
@CrossOrigin
public class AuthController {
    
    @Autowired
    private UserService userService;
    
    @Autowired
    private UserActivityLogMapper userActivityLogMapper;
    
    /**
     * 用户注册
     */
    @PostMapping("/register")
    public Result<User> register(@Valid @RequestBody User user) {
        try {
            User registeredUser = userService.register(user);
            return Result.success("注册成功", registeredUser);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    /**
     * 用户登录
     */
    @PostMapping("/login")
    public Result<Map<String, Object>> login(@RequestBody Map<String, String> loginData) {
        try {
            String username = loginData.get("username");
            String password = loginData.get("password");
            
            String token = userService.login(username, password);
            User user = userService.getByUsername(username);
            
            // 记录用户登录活动
            try {
                UserActivityLog activityLog = new UserActivityLog();
                activityLog.setUserId(user.getId());
                activityLog.setActivityType("LOGIN");
                userActivityLogMapper.insert(activityLog);
            } catch (Exception e) {
                // 日志记录失败不影响主流程
                System.err.println("记录用户活动失败: " + e.getMessage());
            }
            
            Map<String, Object> data = new HashMap<>();
            data.put("token", token);
            data.put("user", user);
            
            return Result.success("登录成功", data);
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    /**
     * 获取当前用户信息
     */
    @GetMapping("/info")
    public Result<User> getCurrentUser(@RequestHeader("Authorization") String token) {
        // Token中提取用户信息（在实际实现中会通过SecurityContext获取）
        return Result.success();
    }
    
    /**
     * 退出登录
     */
    @PostMapping("/logout")
    public Result<Void> logout() {
        return Result.success("退出成功", null);
    }
}

