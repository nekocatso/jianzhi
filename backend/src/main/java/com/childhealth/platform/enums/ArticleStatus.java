package com.childhealth.platform.enums;

import lombok.Getter;

/**
 * 文章状态枚举
 * @author Child Health Platform Team
 */
@Getter
public enum ArticleStatus {
    
    DRAFT("DRAFT", "草稿"),
    PENDING("PENDING", "待审核"),
    PUBLISHED("PUBLISHED", "已发布"),
    REJECTED("REJECTED", "已拒绝");
    
    private final String code;
    private final String desc;
    
    ArticleStatus(String code, String desc) {
        this.code = code;
        this.desc = desc;
    }
    
    public static ArticleStatus fromCode(String code) {
        for (ArticleStatus status : values()) {
            if (status.code.equals(code)) {
                return status;
            }
        }
        return DRAFT;
    }
}

