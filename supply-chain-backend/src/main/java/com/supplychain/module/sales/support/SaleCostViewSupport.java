package com.supplychain.module.sales.support;

import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.sales.dto.SaleOrderDTO;
import com.supplychain.module.sales.dto.SaleReturnDTO;

/**
 * 销售与退货响应的成本抹除：无 wmsCost:view 时单据只下发售价与数量，成本单价、成本金额与成本合计不出门
 * 毛利报表另由 saleReport:view 整页门禁控制，不在这套字段抹除范围内
 *
 * @author supply-chain
 * @since 2026-12-15
 */
public final class SaleCostViewSupport {

    private SaleCostViewSupport() {
    }

    public static void maskOrder(SaleOrderDTO order) {
        if (order == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        order.setTotalCostAmount(null);
        if (order.getItems() != null) {
            order.getItems().forEach(item -> {
                item.setCostUnit(null);
                item.setCostAmount(null);
            });
        }
    }

    public static void maskReturn(SaleReturnDTO order) {
        if (order == null || CostVisibilityUtil.costVisible()) {
            return;
        }
        order.setTotalCostAmount(null);
        if (order.getItems() != null) {
            order.getItems().forEach(item -> {
                item.setCostUnit(null);
                item.setCostAmount(null);
            });
        }
    }
}
