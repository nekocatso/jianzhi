package com.childhealth.platform.controller;

import com.baomidou.mybatisplus.core.metadata.IPage;
import com.childhealth.platform.common.PageResult;
import com.childhealth.platform.common.Result;
import com.childhealth.platform.entity.User;
import com.childhealth.platform.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 用户控制器
 * @author Child Health Platform Team
 */
@RestController
@RequestMapping("/user")
@CrossOrigin
public class UserController {
    
    @Autowired
    private UserService userService;
    
    /**
     * 分页查询用户
     */
    @GetMapping("/page")
    public Result<PageResult<User>> getUserPage(
            @RequestParam(defaultValue = "1") Integer current,
            @RequestParam(defaultValue = "10") Integer size,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String role) {
        IPage<User> page = userService.getUserPage(current, size, keyword, role);
        PageResult<User> result = new PageResult<>(page.getRecords(), page.getTotal(), page.getCurrent(), page.getSize());
        return Result.success(result);
    }
    
    /**
     * 根据ID查询用户
     */
    @GetMapping("/{id}")
    public Result<User> getUserById(@PathVariable Long id) {
        User user = userService.getById(id);
        return user != null ? Result.success(user) : Result.error("用户不存在");
    }
    
    /**
     * 更新用户信息
     */
    @PutMapping("/{id}")
    public Result<Void> updateUser(@PathVariable Long id, @RequestBody User user) {
        user.setId(id);
        boolean success = userService.updateUser(user);
        return success ? Result.success("更新成功", null) : Result.error("更新失败");
    }
    
    /**
     * 修改密码
     */
    @PostMapping("/change-password")
    public Result<Void> changePassword(@RequestBody Map<String, Object> data) {
        try {
            Long userId = Long.parseLong(data.get("userId").toString());
            String oldPassword = data.get("oldPassword").toString();
            String newPassword = data.get("newPassword").toString();
            
            boolean success = userService.changePassword(userId, oldPassword, newPassword);
            return success ? Result.success("密码修改成功", null) : Result.error("密码修改失败");
        } catch (Exception e) {
            return Result.error(e.getMessage());
        }
    }
    
    /**
     * 禁用/启用用户
     */
    @PostMapping("/toggle-status/{id}")
    public Result<Void> toggleUserStatus(@PathVariable Long id) {
        boolean success = userService.toggleUserStatus(id);
        return success ? Result.success("操作成功", null) : Result.error("操作失败");
    }
    
    /**
     * 更新用户状态
     */
    @PutMapping("/{id}/status")
    public Result<Void> updateUserStatus(@PathVariable Long id, @RequestBody Map<String, Integer> data) {
        try {
            User user = new User();
            user.setId(id);
            user.setStatus(data.get("status"));
            boolean success = userService.updateUser(user);
            return success ? Result.success("操作成功", null) : Result.error("操作失败");
        } catch (Exception e) {
            return Result.error("操作失败：" + e.getMessage());
        }
    }
}

