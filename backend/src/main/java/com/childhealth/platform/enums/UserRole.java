package com.childhealth.platform.enums;

import lombok.Getter;

/**
 * 用户角色枚举
 * @author Child Health Platform Team
 */
@Getter
public enum UserRole {
    
    USER("USER", "普通用户"),
    DOCTOR("DOCTOR", "医生/专家"),
    ADMIN("ADMIN", "管理员");
    
    private final String code;
    private final String desc;
    
    UserRole(String code, String desc) {
        this.code = code;
        this.desc = desc;
    }
    
    public static UserRole fromCode(String code) {
        for (UserRole role : values()) {
            if (role.code.equals(code)) {
                return role;
            }
        }
        return USER;
    }
}

