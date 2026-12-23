package com.supplychain.common.util;

/**
 * Sa-Token loginId 的账号命名空间
 * sys_user 与 supplier_account 各自自增，同号是常态；裸数字会让两种账号在会话、踢人与
 * 权限解析上互相命中，所以登录时统一写成 u_{id} / s_{id}，账号类型由凭证本身携带，
 * 不再依赖会话里的 source 标记
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
public final class LoginIdUtil {

    /**
     * 员工账号（sys_user）前缀，管理后台与小程序共用
     * 分隔符不能用冒号：Sa-Token 1.46 的 StpLogic.checkLoginArgs 默认拒绝含冒号的 loginId
     * （除非显式开 allow-login-id-colon），冒号还是它内部数据键的分隔符
     */
    public static final String USER_PREFIX = "u_";
    /** 供应商账号（supplier_account）前缀 */
    public static final String SUPPLIER_PREFIX = "s_";

    private LoginIdUtil() {
    }

    public static String user(Long userId) {
        return userId == null ? null : USER_PREFIX + userId;
    }

    public static String supplier(Long accountId) {
        return accountId == null ? null : SUPPLIER_PREFIX + accountId;
    }

    /** 取员工账号ID，loginId 不是 u_ 命名空间时返回 null */
    public static Long userId(Object loginId) {
        return parse(loginId, USER_PREFIX);
    }

    /** 取供应商账号ID，loginId 不是 s_ 命名空间时返回 null */
    public static Long supplierAccountId(Object loginId) {
        return parse(loginId, SUPPLIER_PREFIX);
    }

    /**
     * 只取账号数字部分，不区分类型
     * 仅用于 sys_log 这类「谁做的」审计字段，业务表的操作人ID要用带类型的解析方法
     */
    public static Long anyAccountId(Object loginId) {
        Long id = parse(loginId, USER_PREFIX);
        if (id == null) {
            id = parse(loginId, SUPPLIER_PREFIX);
        }
        return id != null ? id : parse(loginId, "");
    }

    private static Long parse(Object loginId, String prefix) {
        if (loginId == null) {
            return null;
        }
        String value = String.valueOf(loginId);
        if (!value.startsWith(prefix)) {
            return null;
        }
        try {
            return Long.valueOf(value.substring(prefix.length()));
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
