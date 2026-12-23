package com.supplychain.common.util;

import cn.dev33.satoken.stp.StpUtil;

/**
 * 成本与进价的可见判定
 * 单店没有总部与门店的分级，能不能看成本只取决于角色的权限码，与请求来自管理后台还是小程序无关
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
public final class CostVisibilityUtil {

    /** 成本可见性权限码，与「库存成本」菜单的权限同源；报表接口整页门禁与明细字段抹除共用这一个键 */
    public static final String COST_PERMISSION = "wmsCost:view";

    private CostVisibilityUtil() {
    }

    /**
     * 当前登录人能否看到进价、成本与金额
     * 取不到 Sa-Token 上下文（定时任务、单元测试）时按不可见处理，宁可少显示也不能漏发成本
     */
    public static boolean costVisible() {
        try {
            return StpUtil.isLogin() && StpUtil.hasPermission(COST_PERMISSION);
        } catch (Exception e) {
            return false;
        }
    }
}
