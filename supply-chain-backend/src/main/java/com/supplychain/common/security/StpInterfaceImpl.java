package com.supplychain.common.security;

import cn.dev33.satoken.context.SaHolder;
import cn.dev33.satoken.stp.StpInterface;
import com.supplychain.common.util.LoginIdUtil;
import com.supplychain.module.system.service.PermissionService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.Collections;
import java.util.List;
import java.util.function.Supplier;

/**
 * Sa-Token 权限数据源
 * 账号类型由 loginId 命名空间决定：u_ 是 sys_user，取其权限码；s_ 是供应商账号，不参与 sys_user 权限体系
 *
 * @author LiuShengDong
 * @since 2026-11-05
 */
@Component
@RequiredArgsConstructor
public class StpInterfaceImpl implements StpInterface {

    private static final String PERMISSION_CACHE_PREFIX = "admin:permission:";
    private static final String ROLE_CACHE_PREFIX = "admin:role:";

    private final PermissionService permissionService;

    @Override
    public List<String> getPermissionList(Object loginId, String loginType) {
        Long userId = LoginIdUtil.userId(loginId);
        if (userId == null) {
            return Collections.emptyList();
        }
        return cached(PERMISSION_CACHE_PREFIX, userId, () -> permissionService.getPermissionCodes(userId));
    }

    @Override
    public List<String> getRoleList(Object loginId, String loginType) {
        Long userId = LoginIdUtil.userId(loginId);
        if (userId == null) {
            return Collections.emptyList();
        }
        return cached(ROLE_CACHE_PREFIX, userId, () -> permissionService.getRoleCodes(userId));
    }

    /**
     * 同一请求内复用查询结果，避免类级与方法级注解重复查库
     */
    @SuppressWarnings("unchecked")
    private List<String> cached(String prefix, Long userId, Supplier<List<String>> loader) {
        String cacheKey = prefix + userId;
        try {
            Object value = SaHolder.getStorage().get(cacheKey);
            if (value instanceof List<?>) {
                return (List<String>) value;
            }
        } catch (Exception e) {
            // 非 Web 请求上下文没有请求存储，直接查库
        }
        List<String> result = loader.get();
        try {
            SaHolder.getStorage().set(cacheKey, result);
        } catch (Exception e) {
            // 缓存失败不影响鉴权结果
        }
        return result;
    }
}
