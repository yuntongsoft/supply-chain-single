package com.supplychain.security;

import org.springframework.beans.factory.config.BeanDefinition;
import org.springframework.context.annotation.ClassPathScanningCandidateComponentProvider;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.core.type.filter.AnnotationTypeFilter;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RestController;

import java.lang.reflect.Method;
import java.util.ArrayList;
import java.util.List;

/**
 * 接口面守卫共用的 Controller 清单与映射解析。
 * 每条守卫各自扫一遍的话，「测试内造的假 Controller 要跳过」这类规则就会写成几份，漏改一份等于静默放宽门禁。
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
final class AdminEndpointSurface {

    private static final List<String> WRITE_VERBS = List.of("POST", "PUT", "DELETE", "PATCH");

    private AdminEndpointSurface() {
    }

    /** 全仓真实的 @RestController：内部类一律是测试里造的假接口，不算接口面 */
    static List<Class<?>> restControllers() throws ClassNotFoundException {
        ClassPathScanningCandidateComponentProvider provider =
                new ClassPathScanningCandidateComponentProvider(false);
        provider.addIncludeFilter(new AnnotationTypeFilter(RestController.class));
        List<Class<?>> controllers = new ArrayList<>();
        for (BeanDefinition definition : provider.findCandidateComponents("com.supplychain")) {
            Class<?> controller = Class.forName(definition.getBeanClassName());
            if (controller.isMemberClass()) {
                continue;
            }
            controllers.add(controller);
        }
        return controllers;
    }

    /** 管理端接口面：小程序与管理后台共用这一组前缀，权限由角色码决定而不是由前缀决定 */
    static boolean isAdmin(Class<?> controller) {
        return mapsUnder(controller, "/api/admin/");
    }

    static boolean mapsUnder(Class<?> controller, String prefix) {
        String path = classPath(controller);
        return path != null && path.startsWith(prefix);
    }

    /** 类级 @RequestMapping 的首段路径，未挂映射时返回 null */
    static String classPath(Class<?> controller) {
        return firstPath(AnnotatedElementUtils.findMergedAnnotation(controller, RequestMapping.class));
    }

    /** 接口全路径，用于失败信息里指出是哪个地址 */
    static String path(Class<?> controller, Method method) {
        RequestMapping mapping = AnnotatedElementUtils.findMergedAnnotation(method, RequestMapping.class);
        String base = classPath(controller);
        String suffix = firstPath(mapping);
        return (base == null ? "" : base) + (suffix == null ? "" : suffix);
    }

    static boolean isWrite(Method method) {
        RequestMapping mapping = AnnotatedElementUtils.findMergedAnnotation(method, RequestMapping.class);
        if (mapping == null) {
            return false;
        }
        for (RequestMethod verb : mapping.method()) {
            if (WRITE_VERBS.contains(verb.name())) {
                return true;
            }
        }
        return false;
    }

    private static String firstPath(RequestMapping mapping) {
        return mapping == null || mapping.path().length == 0 ? null : mapping.path()[0];
    }
}
