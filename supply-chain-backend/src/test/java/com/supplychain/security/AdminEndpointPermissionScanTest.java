package com.supplychain.security;

import cn.dev33.satoken.annotation.SaCheckPermission;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;

import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.List;
import java.util.Set;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 管理端权限声明门禁。
 * 类级 @SaCheckPermission 只兜读接口：让它盖住写方法，「能看这一页」就成了「能改这一页的数据」，
 * 应付页曾出现的「能查看台账就能登记付款」正是这条缝。这里要求每个写方法自带本域的动作码，
 * 查看码一律不算动作码。
 *
 * @author supply-chain
 * @since 2026-11-05
 */
class AdminEndpointPermissionScanTest {

    /** 明确允许不挂功能权限的管理端接口：登录态自身操作与跨页面共用的上传能力 */
    private static final Set<String> ALLOWLIST = Set.of(
            "AuthController#login",
            "AuthController#logout",
            "AuthController#changePassword",
            "FIleUpLoadController#upload",
            // 收件人自助：写的是自己的已读状态与通知偏好，谓词里恒带 receiver_id，越不到别人的行
            "SysNotificationController#read",
            "SysNotificationController#readAll",
            "SysNotificationController#updatePreference",
            // 驳回已读只清零首页待办、不推进单据状态，能读到这张要货单的人就能清它
            "PurchaseRequestController#rejectAck"
    );

    /** 扫描面下限：控制器或写接口数量骤降说明类路径或注解写法变了，断言会退化成空跑 */
    private static final int MIN_ADMIN_CONTROLLERS = 10;

    /** 写接口下限取实测的八成半：低于它说明注解解析或映射方式收窄了，而不是真删了写接口 */
    private static final int MIN_WRITE_ENDPOINTS = 100;

    @Test
    void adminWriteEndpointsMustDeclareTheirOwnAction() throws Exception {
        List<Class<?>> controllers = AdminEndpointSurface.restControllers();
        long adminControllerCount = controllers.stream().filter(AdminEndpointSurface::isAdmin).count();
        assertFalse(controllers.isEmpty(), "未扫描到任何 Controller，测试类路径异常");
        assertTrue(adminControllerCount >= MIN_ADMIN_CONTROLLERS,
                "仅扫描到 " + adminControllerCount + " 个管理端 Controller，测试类路径异常");

        List<String> scanned = new ArrayList<>();
        List<String> violations = new ArrayList<>();
        for (Class<?> controller : controllers) {
            if (!AdminEndpointSurface.isAdmin(controller)) {
                continue;
            }
            for (Method method : controller.getDeclaredMethods()) {
                if (!AdminEndpointSurface.isWrite(method)) {
                    continue;
                }
                String key = controller.getSimpleName() + "#" + method.getName();
                scanned.add(key);
                if (ALLOWLIST.contains(key)) {
                    continue;
                }
                SaCheckPermission declared =
                        AnnotatedElementUtils.findMergedAnnotation(method, SaCheckPermission.class);
                if (declared == null) {
                    violations.add(key + " " + AdminEndpointSurface.path(controller, method)
                            + " 没有方法级 @SaCheckPermission");
                    continue;
                }
                if (Arrays.stream(declared.value()).noneMatch(AdminEndpointPermissionScanTest::isAction)) {
                    violations.add(key + " " + AdminEndpointSurface.path(controller, method)
                            + " 只声明了查看码: " + Arrays.toString(declared.value()));
                }
            }
        }
        assertTrue(scanned.size() >= MIN_WRITE_ENDPOINTS,
                "管理端写接口只扫到 " + scanned.size() + " 个，注解或映射方式收窄了");
        assertTrue(violations.isEmpty(),
                "以下管理端写接口没有本域动作码:\n" + String.join("\n", violations));
    }

    /** 查看码不是动作码：付款、审核、作废都要落到具体动作 */
    private static boolean isAction(String code) {
        return !code.endsWith(":view");
    }
}
