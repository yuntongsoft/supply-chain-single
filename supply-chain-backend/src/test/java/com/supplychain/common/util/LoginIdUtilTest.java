package com.supplychain.common.util;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;

/**
 * loginId 命名空间解析：同号的 sys_user 与 supplier_account 必须互不命中，
 * 解析不出类型时返回 null 由调用方拒绝，而不是退回裸数字
 *
 * @author supply-chain
 * @since 2026-12-15
 */
class LoginIdUtilTest {

    @Test
    void shouldRoundTripBothNamespaces() {
        assertEquals("u_7", LoginIdUtil.user(7L));
        assertEquals("s_7", LoginIdUtil.supplier(7L));
        assertEquals(7L, LoginIdUtil.userId("u_7"));
        assertEquals(7L, LoginIdUtil.supplierAccountId("s_7"));
    }

    @Test
    void shouldRejectCrossNamespaceRead() {
        // 同号供应商 Token 不能被当成 sys_user 解析，否则 7 号员工与 7 号供应商串号
        assertNull(LoginIdUtil.userId(LoginIdUtil.supplier(7L)));
        assertNull(LoginIdUtil.supplierAccountId(LoginIdUtil.user(7L)));
    }

    @Test
    void shouldTolerateMalformedLoginId() {
        assertNull(LoginIdUtil.userId(null));
        assertNull(LoginIdUtil.userId("7"));
        assertNull(LoginIdUtil.userId("u_"));
        assertNull(LoginIdUtil.userId("u_abc"));
        assertNull(LoginIdUtil.supplierAccountId("admin_7"));
    }

    @Test
    void auditIdShouldIgnoreNamespaceButKeepDigits() {
        assertEquals(7L, LoginIdUtil.anyAccountId("u_7"));
        assertEquals(7L, LoginIdUtil.anyAccountId("s_7"));
        // 升级前签发的裸数字会话只用于日志归因，不参与授权
        assertEquals(7L, LoginIdUtil.anyAccountId("7"));
        assertNull(LoginIdUtil.anyAccountId("u_abc"));
        assertNull(LoginIdUtil.anyAccountId(null));
    }

    /** 含冒号的 loginId 会被 StpLogic.checkLoginArgs 直接拒绝，登录接口整体不可用 */
    @Test
    void namespacePrefixMustNotContainColon() {
        assertFalse(LoginIdUtil.USER_PREFIX.contains(":"));
        assertFalse(LoginIdUtil.SUPPLIER_PREFIX.contains(":"));
    }
}
