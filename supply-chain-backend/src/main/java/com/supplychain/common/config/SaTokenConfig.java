package com.supplychain.common.config;

import cn.dev33.satoken.exception.NotPermissionException;
import cn.dev33.satoken.interceptor.SaInterceptor;
import cn.dev33.satoken.router.SaRouter;
import cn.dev33.satoken.stp.StpUtil;
import com.supplychain.common.util.LoginUserUtil;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/**
 * Sa-Token 权限认证配置
 * 注册路由拦截器，定义需要登录认证的接口路径，并按前缀校验账号类型（loginId 命名空间）
 *
 * @author supply-chain
 * @since 2026-05-07
 */
@Configuration
public class SaTokenConfig implements WebMvcConfigurer {

    /**
     * 无需登录即可访问的路径
     */
    private static final String[] PUBLIC_PATHS = {
            "/api/admin/auth/login",
            "/api/supplier/auth/login",
            "/api/supplier/auth/logout",
            "/api/admin/file/file/preview/**",
            "/api/admin/file/preview/**",
            "/api/admin/file/download/**",
            "/auth/captcha",
            "/doc.html",
            "/swagger-ui/**",
            "/swagger-resources/**",
            "/v3/api-docs/**",
            "/webjars/**",
            "/favicon.ico",
            "/error"
    };

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new SaInterceptor(handle -> {
                    SaRouter.match("/**")
                            .notMatch(PUBLIC_PATHS)
                            .check(r -> StpUtil.checkLogin());

                    SaRouter.match("/api/admin/**")
                            .notMatch("/api/admin/auth/login", "/api/admin/dict/all",
                                    "/api/admin/file/preview/**", "/api/admin/file/file/preview/**",
                                    "/api/admin/file/download/**")
                            .check(SaTokenConfig::requireStaff);
                    SaRouter.match("/api/supplier/**")
                            .notMatch("/api/supplier/auth/login", "/api/supplier/auth/logout")
                            .check(SaTokenConfig::requireSupplier);
                }))
                .addPathPatterns("/**");
    }

    /**
     * 管理后台与小程序员工端都落在 sys_user 上，同一份会话两端通用，能做什么由权限码决定
     */
    private static void requireStaff() {
        if (!LoginUserUtil.isStaffAccount()) {
            throw new NotPermissionException("当前账号无权访问该接口");
        }
    }

    /**
     * 供应商端只认 supplier_account 会话，员工 Token 调不动
     */
    private static void requireSupplier() {
        if (!LoginUserUtil.isSupplierAccount()) {
            throw new NotPermissionException("当前账号无权访问该接口");
        }
    }
}
