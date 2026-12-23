package com.supplychain.module.wms.support;

import cn.dev33.satoken.stp.StpUtil;
import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.wms.dto.WmsInboundItemDTO;
import com.supplychain.module.wms.dto.WmsInboundOrderDTO;
import com.supplychain.module.wms.dto.WmsInventoryDTO;
import com.supplychain.module.wms.dto.WmsInventoryLogDTO;
import com.supplychain.module.wms.dto.WmsOutboundItemDTO;
import com.supplychain.module.wms.dto.WmsOutboundOrderDTO;
import com.supplychain.module.wms.dto.WmsStocktakeItemDTO;
import com.supplychain.module.wms.dto.WmsStocktakeOrderDTO;
import com.supplychain.module.wms.dto.WmsTransferItemDTO;
import com.supplychain.module.wms.dto.WmsTransferOrderDTO;
import org.junit.jupiter.api.Test;
import org.mockito.MockedStatic;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.mockito.Mockito.mockStatic;

/**
 * 库存域的成本抹除：闸口是 wmsCost:view，不看请求来自管理端还是小程序
 * 每类单据都要同时验「无权限抹掉」与「有权限保留」，只验一边会让反向改动悄悄溜过
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
class WmsCostViewSupportTest {

    @Test
    void inboundShouldFollowTheCostGate() {
        WmsInboundOrderDTO hidden = inbound();
        withCost(false, () -> WmsCostViewSupport.maskInbound(hidden));
        assertNull(hidden.getTotalAmount());
        assertNull(hidden.getItems().get(0).getUnitPrice());
        assertNull(hidden.getItems().get(0).getAmount());
        // 数量与批次是门店核对收货的依据，不能一起抹掉
        assertEquals(0, new BigDecimal("20.00").compareTo(hidden.getItems().get(0).getReceivedQty()));
        assertEquals("B001", hidden.getItems().get(0).getBatchNo());

        WmsInboundOrderDTO kept = inbound();
        withCost(true, () -> WmsCostViewSupport.maskInbound(kept));
        assertEquals(0, new BigDecimal("120.00").compareTo(kept.getTotalAmount()));
        assertEquals(0, new BigDecimal("6.00").compareTo(kept.getItems().get(0).getUnitPrice()));
    }

    @Test
    void outboundShouldFollowTheCostGate() {
        WmsOutboundOrderDTO hidden = outbound();
        withCost(false, () -> WmsCostViewSupport.maskOutbound(hidden));
        assertNull(hidden.getTotalAmount());
        assertNull(hidden.getItems().get(0).getUnitPrice());
        assertNull(hidden.getItems().get(0).getAmount());
        assertEquals(0, new BigDecimal("20.00").compareTo(hidden.getItems().get(0).getOutboundQty()));

        WmsOutboundOrderDTO kept = outbound();
        withCost(true, () -> WmsCostViewSupport.maskOutbound(kept));
        assertEquals(0, new BigDecimal("120.00").compareTo(kept.getTotalAmount()));
    }

    @Test
    void transferShouldFollowTheCostGate() {
        WmsTransferOrderDTO hidden = transfer();
        withCost(false, () -> WmsCostViewSupport.maskTransfer(hidden));
        assertNull(hidden.getTotalAmount());
        assertNull(hidden.getItems().get(0).getUnitPrice());
        assertNull(hidden.getItems().get(0).getAmount());

        WmsTransferOrderDTO kept = transfer();
        withCost(true, () -> WmsCostViewSupport.maskTransfer(kept));
        assertEquals(0, new BigDecimal("120.00").compareTo(kept.getTotalAmount()));
    }

    @Test
    void stocktakeShouldHideAmountsAndKeepDiffQty() {
        WmsStocktakeOrderDTO hidden = stocktake();
        withCost(false, () -> WmsCostViewSupport.maskStocktake(hidden));
        assertNull(hidden.getProfitAmount());
        assertNull(hidden.getLossAmount());
        assertNull(hidden.getDiffAmount());
        assertNull(hidden.getItems().get(0).getUnitPrice());
        assertNull(hidden.getItems().get(0).getDiffAmount());
        assertEquals(0, new BigDecimal("-2.00").compareTo(hidden.getItems().get(0).getDiffQty()));

        WmsStocktakeOrderDTO kept = stocktake();
        withCost(true, () -> WmsCostViewSupport.maskStocktake(kept));
        assertEquals(0, new BigDecimal("-12.00").compareTo(kept.getDiffAmount()));
        assertEquals(0, new BigDecimal("6.00").compareTo(kept.getItems().get(0).getUnitPrice()));
    }

    @Test
    void inventoryShouldHideUnitCostAndKeepQuantity() {
        WmsInventoryDTO hidden = inventory();
        withCost(false, () -> WmsCostViewSupport.maskInventory(hidden));
        assertNull(hidden.getUnitCost());
        assertNull(hidden.getAmount());
        assertEquals(0, new BigDecimal("5.00").compareTo(hidden.getQuantity()));

        WmsInventoryDTO kept = inventory();
        withCost(true, () -> WmsCostViewSupport.maskInventory(kept));
        assertEquals(0, new BigDecimal("3.3334").compareTo(kept.getUnitCost()));
        assertEquals(0, new BigDecimal("16.67").compareTo(kept.getAmount()));
    }

    @Test
    void inventoryLogShouldHideCostAndKeepChangeQty() {
        WmsInventoryLogDTO hidden = inventoryLog();
        withCost(false, () -> WmsCostViewSupport.maskInventoryLog(hidden));
        assertNull(hidden.getUnitCost());
        assertNull(hidden.getCostAmount());
        assertEquals(0, new BigDecimal("-2.00").compareTo(hidden.getChangeQty()));

        WmsInventoryLogDTO kept = inventoryLog();
        withCost(true, () -> WmsCostViewSupport.maskInventoryLog(kept));
        assertEquals(0, new BigDecimal("-6.67").compareTo(kept.getCostAmount()));
    }

    @Test
    void nullResponseShouldBeTolerated() {
        withCost(false, () -> WmsCostViewSupport.maskInbound(null));
        withCost(false, () -> WmsCostViewSupport.maskStocktake(null));
        withCost(false, () -> WmsCostViewSupport.maskInventory(null));
        withCost(false, () -> WmsCostViewSupport.maskInventoryLog(null));
    }

    private void withCost(boolean visible, Runnable action) {
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::isLogin).thenReturn(true);
            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(visible);
            action.run();
        }
    }

    private WmsInboundOrderDTO inbound() {
        WmsInboundItemDTO item = new WmsInboundItemDTO();
        item.setBatchNo("B001");
        item.setReceivedQty(new BigDecimal("20.00"));
        item.setUnitPrice(new BigDecimal("6.00"));
        item.setAmount(new BigDecimal("120.00"));
        WmsInboundOrderDTO order = new WmsInboundOrderDTO();
        order.setTotalAmount(new BigDecimal("120.00"));
        order.setItems(List.of(item));
        return order;
    }

    private WmsOutboundOrderDTO outbound() {
        WmsOutboundItemDTO item = new WmsOutboundItemDTO();
        item.setOutboundQty(new BigDecimal("20.00"));
        item.setUnitPrice(new BigDecimal("6.00"));
        item.setAmount(new BigDecimal("120.00"));
        WmsOutboundOrderDTO order = new WmsOutboundOrderDTO();
        order.setTotalAmount(new BigDecimal("120.00"));
        order.setItems(List.of(item));
        return order;
    }

    private WmsTransferOrderDTO transfer() {
        WmsTransferItemDTO item = new WmsTransferItemDTO();
        item.setUnitPrice(new BigDecimal("6.00"));
        item.setAmount(new BigDecimal("120.00"));
        WmsTransferOrderDTO order = new WmsTransferOrderDTO();
        order.setTotalAmount(new BigDecimal("120.00"));
        order.setItems(List.of(item));
        return order;
    }

    private WmsStocktakeOrderDTO stocktake() {
        WmsStocktakeItemDTO item = new WmsStocktakeItemDTO();
        item.setDiffQty(new BigDecimal("-2.00"));
        item.setUnitPrice(new BigDecimal("6.00"));
        item.setDiffAmount(new BigDecimal("-12.00"));
        WmsStocktakeOrderDTO order = new WmsStocktakeOrderDTO();
        order.setProfitAmount(BigDecimal.ZERO);
        order.setLossAmount(new BigDecimal("12.00"));
        order.setDiffAmount(new BigDecimal("-12.00"));
        order.setItems(List.of(item));
        return order;
    }

    private WmsInventoryDTO inventory() {
        WmsInventoryDTO dto = new WmsInventoryDTO();
        dto.setQuantity(new BigDecimal("5.00"));
        dto.setUnitCost(new BigDecimal("3.3334"));
        dto.setAmount(new BigDecimal("16.67"));
        return dto;
    }

    private WmsInventoryLogDTO inventoryLog() {
        WmsInventoryLogDTO dto = new WmsInventoryLogDTO();
        dto.setChangeQty(new BigDecimal("-2.00"));
        dto.setUnitCost(new BigDecimal("3.3334"));
        dto.setCostAmount(new BigDecimal("-6.67"));
        return dto;
    }
}
