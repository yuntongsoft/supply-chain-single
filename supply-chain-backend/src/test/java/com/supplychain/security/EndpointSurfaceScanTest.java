package com.supplychain.security;

import org.junit.jupiter.api.Test;

import java.util.ArrayList;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 客户端接口面守卫：门店端已并入管理后台同一组 /api/admin 接口，全仓只剩 /api/admin 与 /api/supplier 两条前缀。
 * 前缀同时是 Sa-Token 判定用哪套登录态的依据，任何残留或新起的 /api/store/** 都会绕开统一权限面，
 * 把同一份业务再实现一遍，因此缺前缀或前缀越界都直接让构建失败。
 */
class EndpointSurfaceScanTest {

    /** 接口面数量下限：低于它说明扫描面收窄，前缀断言会空跑 */
    private static final int MIN_CONTROLLERS = 40;
    private static final int MIN_ADMIN_CONTROLLERS = 30;
    private static final int MIN_SUPPLIER_CONTROLLERS = 5;

    @Test
    void everyControllerMapsUnderOneOfTheTwoSurfaces() throws Exception {
        List<Class<?>> controllers = AdminEndpointSurface.restControllers();
        assertFalse(controllers.isEmpty(), "未扫描到任何 Controller，测试类路径异常");
        assertTrue(controllers.size() >= MIN_CONTROLLERS,
                "仅扫描到 " + controllers.size() + " 个 Controller，扫描面收窄了");

        List<String> violations = new ArrayList<>();
        int adminCount = 0;
        int supplierCount = 0;
        for (Class<?> controller : controllers) {
            String path = AdminEndpointSurface.classPath(controller);
            if (path == null) {
                violations.add(controller.getName() + " 没有类级 @RequestMapping");
                continue;
            }
            boolean supplierPackage = controller.getPackageName().contains(".controller.supplier");
            if (path.startsWith("/api/admin/")) {
                adminCount++;
                if (supplierPackage) {
                    violations.add(controller.getSimpleName() + " 挂在 /api/admin 下却在 supplier 包");
                }
            } else if (path.startsWith("/api/supplier/")) {
                supplierCount++;
                if (!supplierPackage) {
                    violations.add(controller.getSimpleName() + " 挂在 /api/supplier 下却不在 supplier 包");
                }
            } else {
                violations.add(controller.getSimpleName() + " 的路径不在两条接口面内: " + path);
            }
        }
        assertTrue(violations.isEmpty(),
                "以下 Controller 的接口面不合格:\n" + String.join("\n", violations));
        // 门店端与管理后台共用同一接口面，管理端 Controller 数量远多于供应商端
        assertTrue(adminCount >= MIN_ADMIN_CONTROLLERS && supplierCount >= MIN_SUPPLIER_CONTROLLERS,
                "接口面数量异常：admin=" + adminCount + ", supplier=" + supplierCount);
    }

    @Test
    void noStoreControllerPackageRemains() throws Exception {
        List<String> storeControllers = new ArrayList<>();
        for (Class<?> controller : AdminEndpointSurface.restControllers()) {
            if (controller.getPackageName().contains(".controller.store")) {
                storeControllers.add(controller.getName());
            }
        }
        assertTrue(storeControllers.isEmpty(),
                "门店端独立接口面已合并进管理端，仍残留 Controller:\n" + String.join("\n", storeControllers));
    }
}
