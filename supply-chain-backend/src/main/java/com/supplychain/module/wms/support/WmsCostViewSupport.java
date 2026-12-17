package com.supplychain.module.wms.support;

import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.wms.dto.WmsInboundOrderDTO;
import com.supplychain.module.wms.dto.WmsInventoryDTO;
import com.supplychain.module.wms.dto.WmsInventoryLogDTO;
import com.supplychain.module.wms.dto.WmsOutboundOrderDTO;
import com.supplychain.module.wms.dto.WmsStocktakeOrderDTO;
import com.supplychain.module.wms.dto.WmsTransferOrderDTO;

/**
 * 库存域响应出厂前的成本抹除
 * 无 wmsCost:view 的角色只拿到数量，进价、成本单价与金额不进响应；单条与批量共用同一条判定
 * 调用点固定在 DTO 组装出口，管理端与小程序读同一份数据，不再有按接口前缀分叉的第二套口径
 *
 * @author supply-chain
 * @since 2026-12-15
 */
public final class WmsCostViewSupport {

    private WmsCostViewSupport() {
    }

    public static void maskInbound(WmsInboundOrderDTO order) {
        if (order == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        order.setTotalAmount(null);
        if (order.getItems() != null) {
            order.getItems().forEach(item -> {
                item.setUnitPrice(null);
                item.setAmount(null);
            });
        }
    }

    public static void maskOutbound(WmsOutboundOrderDTO order) {
        if (order == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        order.setTotalAmount(null);
        if (order.getItems() != null) {
            order.getItems().forEach(item -> {
                item.setUnitPrice(null);
                item.setAmount(null);
            });
        }
    }

    public static void maskTransfer(WmsTransferOrderDTO order) {
        if (order == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        order.setTotalAmount(null);
        if (order.getItems() != null) {
            order.getItems().forEach(item -> {
                item.setUnitPrice(null);
                item.setAmount(null);
            });
        }
    }

    public static void maskStocktake(WmsStocktakeOrderDTO order) {
        if (order == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        order.setProfitAmount(null);
        order.setLossAmount(null);
        order.setDiffAmount(null);
        if (order.getItems() != null) {
            order.getItems().forEach(item -> {
                item.setUnitPrice(null);
                item.setDiffAmount(null);
            });
        }
    }

    public static void maskInventory(WmsInventoryDTO inventory) {
        if (inventory == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        inventory.setUnitCost(null);
        inventory.setAmount(null);
    }

    public static void maskInventoryLog(WmsInventoryLogDTO log) {
        if (log == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        log.setUnitCost(null);
        log.setCostAmount(null);
    }
}
