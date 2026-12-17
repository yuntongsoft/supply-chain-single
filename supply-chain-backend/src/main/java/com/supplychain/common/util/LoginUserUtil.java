package com.supplychain.common.util;

import cn.dev33.satoken.stp.StpUtil;
import com.supplychain.common.constant.Constants;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.supplier.entity.SupplierAccount;
import com.supplychain.module.system.entity.SysUser;

/**
 * 当前登录用户工具类
 * 封装 Sa-Token 常用操作，loginId 的命名空间解析也收在这里（见 {@link LoginIdUtil}）
 *
 * @author supply-chain
 * @since 2026-05-13
 */
public class LoginUserUtil {

    private LoginUserUtil() {
    }

    /**
     * 获取当前登录的系统用户ID，供应商凭证取到这里直接拒绝，避免同号串到 sys_user
     *
     * @return 用户ID
     */
    public static Long getUserId() {
        Long userId = LoginIdUtil.userId(StpUtil.getLoginIdAsString());
        if (userId == null) {
            throw new BusinessException("ACCOUNT_SCOPE_DENIED", "当前登录账号不是系统用户");
        }
        return userId;
    }

    /**
     * 获取当前登录的供应商账号ID
     *
     * @return 供应商账号ID
     */
    public static Long getSupplierAccountId() {
        Long accountId = LoginIdUtil.supplierAccountId(StpUtil.getLoginIdAsString());
        if (accountId == null) {
            throw new BusinessException("ACCOUNT_SCOPE_DENIED", "当前登录账号不是供应商账号");
        }
        return accountId;
    }

    /**
     * 当前会话是否为系统用户（管理后台与门店端都是 sys_user）
     */
    public static boolean isStaffAccount() {
        return LoginIdUtil.userId(StpUtil.getLoginIdAsString()) != null;
    }

    /**
     * 当前会话是否为供应商账号
     */
    public static boolean isSupplierAccount() {
        return LoginIdUtil.supplierAccountId(StpUtil.getLoginIdAsString()) != null;
    }

    /** 当前会话是否已登录 */
    public static boolean isLoggedIn() {
        return StpUtil.isLogin();
    }

    /** 会话里缓存的 SysUser；供应商会话没有这条，返回 null */
    public static SysUser getUser() {
        return (SysUser) StpUtil.getTokenSession().get("user");
    }

    /**
     * 获取当前登录请求的来源端（从Session中获取），只用于 sys_log.source 归因
     * 可能的值：admin-管理后台, store-门店小程序, supplier-供应商小程序
     * 授权判定不看它：账号类型取 loginId 命名空间，能不能操作取权限码
     *
     * @return 用户来源，默认为 admin
     */
    public static String getSource() {
        String source = (String) StpUtil.getTokenSession().get("source");
        return source != null ? source : Constants.SESSION_SOURCE_ADMIN;
    }

    /**
     * 会话是否来自门店小程序：单据的发起渠道由它落库，让「谁登记的」在服务端判定，
     * 而不是由请求体自己声明；能做什么仍只看权限码
     */
    public static boolean fromStoreApp() {
        return Constants.SESSION_SOURCE_STORE.equals(getSource());
    }

    /**
     * 获取当前登录用户的用户名/账号
     * 管理后台与门店端都是 sys_user，供应商端会话里只有 SupplierAccount
     *
     * @return 用户名/账号，未登录返回 null
     */
    public static String getUsername() {
        if (!StpUtil.isLogin()) {
            return null;
        }

        SysUser user = getUser();
        if (user != null) {
            return user.getUsername();
        }

        Object account = StpUtil.getTokenSession().get("account");
        if (account instanceof SupplierAccount supplierAccount) {
            return supplierAccount.getAccount();
        }
        return null;
    }

    /**
     * 当前操作人ID，系统用户与供应商账号都取数字部分，未登录返回 null
     * 只给审计字段用；要按账号类型关联业务表时用 getUserId / getSupplierAccountId
     *
     * @return 用户/账号ID
     */
    public static Long getOperatorId() {
        return isLoggedIn() ? LoginIdUtil.anyAccountId(StpUtil.getLoginIdAsString()) : null;
    }

    /**
     * 当前操作人名称：员工取实名，缺实名退回账号名；供应商会话没有 SysUser，取账号名
     *
     * @return 操作人名称，都取不到返回空串
     */
    public static String getOperatorName() {
        if (!isLoggedIn()) {
            return "";
        }
        SysUser user = getUser();
        if (user != null && user.getRealName() != null && !user.getRealName().isBlank()) {
            return user.getRealName();
        }
        String username = getUsername();
        return username == null ? "" : username;
    }
}