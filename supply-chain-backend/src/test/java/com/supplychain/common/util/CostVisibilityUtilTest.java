package com.supplychain.common.util;

import cn.dev33.satoken.stp.StpUtil;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mockStatic;

/**
 * 成本可见性只认权限码：未登录、无权限与取不到 Sa-Token 上下文都按不可见处理
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
class CostVisibilityUtilTest {

    @Test
    void shouldRequireBothLoginAndPermission() {
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::isLogin).thenReturn(false);
            assertFalse(CostVisibilityUtil.costVisible());

            stpUtil.when(StpUtil::isLogin).thenReturn(true);
            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(false);
            assertFalse(CostVisibilityUtil.costVisible());

            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(true);
            assertTrue(CostVisibilityUtil.costVisible());
        }
    }

    @Test
    void shouldHideCostWhenRequestContextIsUnavailable() {
        // 定时任务与线程池里没有 Sa-Token 上下文，此时宁可抹掉成本也不能把接口默认放开
        assertFalse(CostVisibilityUtil.costVisible());
    }
}
