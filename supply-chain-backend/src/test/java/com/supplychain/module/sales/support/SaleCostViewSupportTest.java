package com.supplychain.module.sales.support;

import cn.dev33.satoken.stp.StpUtil;
import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.sales.dto.SaleOrderDTO;
import com.supplychain.module.sales.dto.SaleOrderItemDTO;
import com.supplychain.module.sales.dto.SaleReturnDTO;
import com.supplychain.module.sales.dto.SaleReturnItemDTO;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.Mockito.mockStatic;

/**
 * 销售侧的成本抹除与库存侧共用 wmsCost:view：售价照发，成本单价与成本金额不出门
 *
 * @author supply-chain
 * @since 2026-12-15
 */
class SaleCostViewSupportTest {

    @Test
    void orderShouldHideCostAndKeepSalePrice() {
        SaleOrderDTO hidden = order();
        withCost(false, () -> SaleCostViewSupport.maskOrder(hidden));
        assertNull(hidden.getTotalCostAmount());
        assertNull(hidden.getItems().get(0).getCostUnit());
        assertNull(hidden.getItems().get(0).getCostAmount());
        assertEquals(0, new BigDecimal("95.00").compareTo(hidden.getNetAmount()));
        assertEquals(0, new BigDecimal("9.50").compareTo(hidden.getItems().get(0).getSalePrice()));

        SaleOrderDTO kept = order();
        withCost(true, () -> SaleCostViewSupport.maskOrder(kept));
        assertEquals(0, new BigDecimal("60.00").compareTo(kept.getTotalCostAmount()));
        assertEquals(0, new BigDecimal("6.00").compareTo(kept.getItems().get(0).getCostUnit()));
    }

    @Test
    void returnShouldHideCostAndKeepRefundAmount() {
        SaleReturnDTO hidden = saleReturn();
        withCost(false, () -> SaleCostViewSupport.maskReturn(hidden));
        assertNull(hidden.getTotalCostAmount());
        assertNull(hidden.getItems().get(0).getCostUnit());
        assertNull(hidden.getItems().get(0).getCostAmount());
        assertEquals(0, new BigDecimal("95.00").compareTo(hidden.getRefundAmount()));

        SaleReturnDTO kept = saleReturn();
        withCost(true, () -> SaleCostViewSupport.maskReturn(kept));
        assertEquals(0, new BigDecimal("60.00").compareTo(kept.getTotalCostAmount()));
        assertEquals(0, new BigDecimal("60.00").compareTo(kept.getItems().get(0).getCostAmount()));
    }

    @Test
    void nullResponseShouldBeTolerated() {
        withCost(false, () -> SaleCostViewSupport.maskOrder(null));
        withCost(false, () -> SaleCostViewSupport.maskReturn(null));
    }

    private void withCost(boolean visible, Runnable action) {
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::isLogin).thenReturn(true);
            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(visible);
            action.run();
        }
    }

    private SaleOrderDTO order() {
        SaleOrderItemDTO item = new SaleOrderItemDTO();
        item.setQty(new BigDecimal("10.00"));
        item.setSalePrice(new BigDecimal("9.50"));
        item.setNetAmount(new BigDecimal("95.00"));
        item.setCostUnit(new BigDecimal("6.00"));
        item.setCostAmount(new BigDecimal("60.00"));
        SaleOrderDTO order = new SaleOrderDTO();
        order.setNetAmount(new BigDecimal("95.00"));
        order.setTotalCostAmount(new BigDecimal("60.00"));
        order.setItems(List.of(item));
        return order;
    }

    private SaleReturnDTO saleReturn() {
        SaleReturnItemDTO item = new SaleReturnItemDTO();
        item.setQty(new BigDecimal("10.00"));
        item.setRefundAmount(new BigDecimal("95.00"));
        item.setCostUnit(new BigDecimal("6.00"));
        item.setCostAmount(new BigDecimal("60.00"));
        SaleReturnDTO order = new SaleReturnDTO();
        order.setRefundAmount(new BigDecimal("95.00"));
        order.setTotalCostAmount(new BigDecimal("60.00"));
        order.setItems(List.of(item));
        return order;
    }
}
