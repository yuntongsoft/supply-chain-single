package com.supplychain.security;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.module.inquiry.dto.ProductPriceHistoryDTO;
import com.supplychain.module.inquiry.dto.QuoteComparisonReportDTO;
import com.supplychain.module.product.dto.ProductSupplierBindingDTO;
import com.supplychain.module.purchase.dto.ManualPurchaseCandidateDTO;
import com.supplychain.module.purchase.dto.PurchaseOrderAdminDTO;
import com.supplychain.module.purchase.dto.PurchaseRequestDetailDTO;
import com.supplychain.module.sales.support.SaleCostViewSupport;
import com.supplychain.module.supplier.dto.SupplierBoundProductDTO;
import com.supplychain.module.wms.support.WmsCostViewSupport;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.web.bind.annotation.RequestMapping;

import java.lang.reflect.AnnotatedElement;
import java.lang.reflect.Field;
import java.lang.reflect.GenericArrayType;
import java.lang.reflect.Method;
import java.lang.reflect.ParameterizedType;
import java.lang.reflect.Type;
import java.lang.reflect.WildcardType;
import java.util.ArrayList;
import java.util.Arrays;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 成本字段的下发门禁。
 * 成本、毛利、进价只有两条合法出口：响应类型过字段抹除（无 wmsCost:view 时置 null），
 * 或整个接口挂成本权限码，由菜单决定谁能进这一页。第三条路不会报错，只会把成本摆在无权限的人面前，
 * 而库存与销售正是门店端天天看的页面。这里从 Controller 的返回类型反推成本字段，新增响应不走两条路就红。
 *
 * @author supply-chain
 * @since 2026-12-15
 */
class CostFieldScanTest {

    /** 整接口把门的成本权限码：报表类响应不做字段抹除，靠这两个码决定页面进不进得去 */
    private static final Set<String> GATE_PERMISSIONS = Set.of("wmsCost:view", "saleReport:view");

    /** 采购侧的进价在转换时按 costVisible 现算，不落抹除方法，行为由 PurchaseOrderConverterTest 与要货用例钉住 */
    private static final Set<Class<?>> CONDITIONAL_ROOTS =
            Set.of(PurchaseOrderAdminDTO.class, PurchaseRequestDetailDTO.class);

    /** 只认成本语义词：销售额一律命名成 amount、totalAmount、salesAmount，不会被算成成本 */
    private static final Set<String> COST_FIELD_KEYWORDS =
            Set.of("cost", "margin", "grossprofit", "grossrate", "supplyprice", "purchaseprice");

    /**
     * 供货价豁免：这些是采购主数据页的协议价与历史价，绑定页还要把它填进输入框改价，
     * 抹成 null 会让无成本权限的角色存出一个零价绑定；可见性由各页的 product:binding:view、
     * inquiry:view、supplier:list:view 菜单码决定。新增带供货价的类型仍然会被拦下。
     * 参考进价（reference_price）不在此列：它在开单与小程序里当默认售价用，不是成本口径。
     */
    private static final Set<Class<?>> SUPPLY_PRICE_TYPES = Set.of(
            ProductSupplierBindingDTO.class,
            SupplierBoundProductDTO.class,
            ManualPurchaseCandidateDTO.class,
            ProductPriceHistoryDTO.class,
            QuoteComparisonReportDTO.ProductCompareMatrix.class);

    /** 扫描面下限：带成本字段的接口骤降说明返回类型解析或词表失效，断言会退化成空跑 */
    private static final int MIN_COST_ENDPOINTS = 12;

    @Test
    void costBearingResponsesAreEitherMaskedOrGatecoded() throws Exception {
        Set<Class<?>> masked = maskedTypes();
        List<String> violations = new ArrayList<>();
        int costBearing = 0;
        for (Class<?> controller : AdminEndpointSurface.restControllers()) {
            if (!AdminEndpointSurface.isAdmin(controller)) {
                continue;
            }
            boolean gated = gateDeclared(controller);
            for (Method method : controller.getDeclaredMethods()) {
                // 只有挂了映射的方法才是接口：lambda$xxx 这类合成方法在字段上带业务名，会被当成响应类型
                if (AnnotatedElementUtils.findMergedAnnotation(method, RequestMapping.class) == null) {
                    continue;
                }
                Set<Class<?>> payload = new LinkedHashSet<>();
                collectPayloadTypes(method.getGenericReturnType(), payload, 0);
                List<Class<?>> costTypes = payload.stream()
                        .filter(CostFieldScanTest::hasCostField)
                        .toList();
                if (costTypes.isEmpty()) {
                    continue;
                }
                costBearing++;
                if (gated || gateDeclared(method)) {
                    continue;
                }
                List<String> unmasked = costTypes.stream()
                        .filter(type -> !masked.contains(type))
                        .filter(type -> !SUPPLY_PRICE_TYPES.contains(type))
                        .map(type -> type.getName() + "." + costFields(type))
                        .toList();
                if (!unmasked.isEmpty()) {
                    violations.add(controller.getSimpleName() + "#" + method.getName() + " "
                            + AdminEndpointSurface.path(controller, method)
                            + " 下发成本字段但既没走抹除也没挂成本权限码:\n    "
                            + String.join("\n    ", unmasked));
                }
            }
        }
        assertTrue(costBearing >= MIN_COST_ENDPOINTS,
                "只扫到 " + costBearing + " 个下发成本字段的接口，返回类型解析或词表失效了");
        assertTrue(violations.isEmpty(),
                "以下接口把进价或成本交给了没有成本权限的角色:\n" + String.join("\n", violations));
    }

    /** 抹除方法声明的入参类型，连同它们的明细类型一起算作已覆盖：明细是随父单一起下发的 */
    private Set<Class<?>> maskedTypes() {
        Set<Class<?>> roots = new LinkedHashSet<>(CONDITIONAL_ROOTS);
        for (Class<?> support : List.of(WmsCostViewSupport.class, SaleCostViewSupport.class)) {
            for (Method method : support.getDeclaredMethods()) {
                roots.addAll(Arrays.asList(method.getParameterTypes()));
            }
        }
        Set<Class<?>> covered = new LinkedHashSet<>();
        for (Class<?> root : roots) {
            collectPayloadTypes(root, covered, 0);
        }
        return covered;
    }

    private boolean gateDeclared(AnnotatedElement element) {
        SaCheckPermission declared = AnnotatedElementUtils.findMergedAnnotation(element, SaCheckPermission.class);
        return declared != null && Arrays.stream(declared.value()).anyMatch(GATE_PERMISSIONS::contains);
    }

    private static boolean hasCostField(Class<?> type) {
        return declaredFields(type).stream().anyMatch(CostFieldScanTest::isCostField);
    }

    private static String costFields(Class<?> type) {
        return declaredFields(type).stream()
                .filter(CostFieldScanTest::isCostField)
                .map(Field::getName)
                .collect(Collectors.joining(", "));
    }

    private static boolean isCostField(Field field) {
        String name = field.getName().toLowerCase();
        return COST_FIELD_KEYWORDS.stream().anyMatch(name::contains);
    }

    private static List<Field> declaredFields(Class<?> type) {
        return Arrays.stream(type.getDeclaredFields()).filter(f -> !f.isSynthetic()).toList();
    }

    /** 顺着返回类型与字段往下找响应里带的所有业务类型，只走本项目包，深度上限防住双向引用 */
    private void collectPayloadTypes(Type type, Set<Class<?>> out, int depth) {
        if (depth > 3) {
            return;
        }
        if (type instanceof ParameterizedType parameterized) {
            collectPayloadTypes(parameterized.getRawType(), out, depth);
            for (Type arg : parameterized.getActualTypeArguments()) {
                collectPayloadTypes(arg, out, depth + 1);
            }
            return;
        }
        if (type instanceof WildcardType wildcard) {
            for (Type bound : wildcard.getUpperBounds()) {
                collectPayloadTypes(bound, out, depth + 1);
            }
            return;
        }
        if (type instanceof GenericArrayType array) {
            collectPayloadTypes(array.getGenericComponentType(), out, depth + 1);
            return;
        }
        if (!(type instanceof Class<?> clazz) || !clazz.getName().startsWith("com.supplychain.")) {
            return;
        }
        if (!out.add(clazz)) {
            return;
        }
        for (Field field : declaredFields(clazz)) {
            collectPayloadTypes(field.getGenericType(), out, depth + 1);
        }
    }
}
