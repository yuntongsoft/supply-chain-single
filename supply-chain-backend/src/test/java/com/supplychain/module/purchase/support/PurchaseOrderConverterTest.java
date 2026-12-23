package com.supplychain.module.purchase.support;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.baomidou.mybatisplus.core.toolkit.LambdaUtils;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.purchase.dto.PurchaseOrderAdminDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderItem;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.IntStream;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.Mockito.mockStatic;

/**
 * 采购单共用 DTO 的两条口径：进价按权限码下发、列表只取生效单据
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
class PurchaseOrderConverterTest {

    private final PurchaseOrderConverter converter = new PurchaseOrderConverter();

    /**
     * 脱离 MyBatis-Plus 容器时 lambda 列缓存不会装填，
     * Wrapper 解析列名会直接抛「can not find lambda cache」
     */
    @BeforeAll
    static void installColumnCache() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, PurchaseOrder.class));
    }

    @Test
    void hidesPurchasePriceWhenCostPermissionIsAbsent() {
        PurchaseOrderAdminDTO dto = converter.convertToAdminDTO(order(), items(2));

        // 小程序与管理后台读同一份 DTO，进价只能在出口按权限码抹掉，不能靠接口前缀分叉
        assertNull(dto.getTotalAmount());
        assertEquals(2, dto.getItems().size());
        dto.getItems().forEach(item -> {
            assertNull(item.getUnitPrice());
            assertNull(item.getSubtotal());
        });
        assertEquals(new BigDecimal("30.00"), dto.getItems().get(0).getQuantity());
    }

    @Test
    void keepsPurchasePriceWhenCostPermissionIsGranted() {
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::isLogin).thenReturn(true);
            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(true);

            PurchaseOrderAdminDTO dto = converter.convertToAdminDTO(order(), items(1));

            assertEquals(new BigDecimal("1200.00"), dto.getTotalAmount());
            assertEquals(new BigDecimal("40.00"), dto.getItems().get(0).getUnitPrice());
            assertEquals(new BigDecimal("1200.00"), dto.getItems().get(0).getSubtotal());
        }
    }

    @Test
    void summarizesThreeProductNamesAndCountsLines() {
        assertEquals("甲、乙、丙 等", converter.convertToAdminDTO(order(), items(4)).getProductSummary());
        assertEquals(4, converter.convertToAdminDTO(order(), items(4)).getItemCount());
        assertEquals("甲、乙", converter.convertToAdminDTO(order(), items(2)).getProductSummary());
        assertEquals("", converter.convertToAdminDTO(order(), List.of()).getProductSummary());
    }

    @Test
    void excludesTerminatedOrdersOnlyForTheFulfillmentView() {
        LambdaQueryWrapper<PurchaseOrder> activeOnly = converter.buildPurchaseOrderWrapper(
                null, null, null, null, null, null, true);
        assertTrue(activeOnly.getSqlSegment().contains("status NOT IN"));
        StatusEnum.PurchaseOrderStatus.INACTIVE_VALUES.forEach(value ->
                assertTrue(activeOnly.getParamNameValuePairs().containsValue(value)));

        // 后台按状态筛选时以筛选值为准，不能再叠加排除条件
        LambdaQueryWrapper<PurchaseOrder> byStatus = converter.buildPurchaseOrderWrapper(
                StatusEnum.PurchaseOrderStatus.PENDING_AUDIT.getValue(), null, null, null, null, null, true);
        assertTrue(byStatus.getSqlSegment().contains("status ="));
        assertTrue(!byStatus.getSqlSegment().contains("status NOT IN"));

        LambdaQueryWrapper<PurchaseOrder> adminView = converter.buildPurchaseOrderWrapper(
                null, null, null, null, null, null, false);
        assertTrue(!adminView.getSqlSegment().contains("status NOT IN"));
    }

    private PurchaseOrder order() {
        PurchaseOrder order = new PurchaseOrder();
        order.setId(900L);
        order.setOrderNo("PO900");
        order.setStatus(StatusEnum.PurchaseOrderStatus.PENDING_DELIVERY.getValue());
        order.setTotalAmount(new BigDecimal("1200.00"));
        return order;
    }

    private List<PurchaseOrderItem> items(int count) {
        List<String> names = List.of("甲", "乙", "丙", "丁");
        return IntStream.range(0, count).mapToObj(index -> {
            PurchaseOrderItem item = new PurchaseOrderItem();
            item.setId((long) (index + 1));
            item.setOrderId(900L);
            item.setProductName(names.get(index));
            item.setQuantity(new BigDecimal("30.00"));
            item.setUnitPrice(new BigDecimal("40.00"));
            item.setSubtotal(new BigDecimal("1200.00"));
            return item;
        }).toList();
    }
}
