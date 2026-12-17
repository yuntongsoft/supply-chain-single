package com.supplychain.module.purchase.support;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.purchase.dto.PurchaseOrderAdminDTO;
import com.supplychain.module.purchase.dto.PurchaseOrderItemAdminDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderItem;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 采购单管理端 DTO 转换与查询条件构建
 *
 * @author supply-chain
 * @since 2026-11-05
 */
@Component
@RequiredArgsConstructor
public class PurchaseOrderConverter {

    /**
     * 构建采购单查询条件
     *
     * @param activeOnly 只取进入履约链路的单据，排除待审核、已驳回与已作废
     */
    public LambdaQueryWrapper<PurchaseOrder> buildPurchaseOrderWrapper(String status, String statuses, String keyword,
                                                                       String createTimeStart, String createTimeEnd,
                                                                       Long supplierId, boolean activeOnly) {
        List<String> statusList = statuses == null || statuses.isBlank()
                ? Collections.emptyList()
                : Arrays.stream(statuses.split(","))
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .collect(Collectors.toList());
        return new LambdaQueryWrapper<PurchaseOrder>()
                .eq(status != null && !status.isEmpty(), PurchaseOrder::getStatus, status)
                .in(!statusList.isEmpty(), PurchaseOrder::getStatus, statusList)
                .notIn(activeOnly && statusList.isEmpty() && (status == null || status.isEmpty()),
                        PurchaseOrder::getStatus, StatusEnum.PurchaseOrderStatus.INACTIVE_VALUES)
                .eq(supplierId != null, PurchaseOrder::getSupplierId, supplierId)
                .like(keyword != null && !keyword.isEmpty(), PurchaseOrder::getOrderNo, keyword)
                .ge(createTimeStart != null && !createTimeStart.isEmpty(), PurchaseOrder::getCreateTime, createTimeStart)
                .le(createTimeEnd != null && !createTimeEnd.isEmpty(), PurchaseOrder::getCreateTime, createTimeEnd + " 23:59:59")
                .orderByDesc(PurchaseOrder::getCreateTime);
    }

    /**
     * 转换为共用 DTO：明细摘要由明细现算，进价口径字段在无成本权限时整片抹掉，
     * 三个读取出口（列表、详情、履约看板）因此不会各说一套
     */
    public PurchaseOrderAdminDTO convertToAdminDTO(PurchaseOrder order, List<PurchaseOrderItem> items) {
        boolean costVisible = CostVisibilityUtil.costVisible();
        List<PurchaseOrderItemAdminDTO> itemDTOs = items.stream()
                .map(item -> convertToItemAdminDTO(item, costVisible))
                .collect(Collectors.toList());

        return PurchaseOrderAdminDTO.builder()
                .id(order.getId())
                .orderNo(order.getOrderNo())
                .inquiryId(order.getInquiryId())
                .quoteId(order.getQuoteId())
                .supplierId(order.getSupplierId())
                .supplierName(order.getSupplierName())
                .totalAmount(costVisible ? order.getTotalAmount() : null)
                .status(order.getStatus())
                .createTime(order.getCreateTime() != null ? order.getCreateTime() : LocalDateTime.now())
                .updateTime(order.getUpdateTime() != null ? order.getUpdateTime() : LocalDateTime.now())
                .remark(order.getRemark())
                .deliveryTime(order.getDeliveryTime())
                .operatorName(order.getOperatorName())
                .auditName(order.getAuditName())
                .auditTime(order.getAuditTime())
                .auditRemark(order.getAuditRemark())
                .deliveryMode(order.getDeliveryMode())
                .itemCount(items.size())
                .productSummary(summarize(items))
                .items(itemDTOs)
                .build();
    }

    /**
     * 摘要取前三件商品名，超过三件时补「等」
     */
    private String summarize(List<PurchaseOrderItem> items) {
        if (items.isEmpty()) {
            return "";
        }
        String summary = items.stream()
                .map(PurchaseOrderItem::getProductName)
                .filter(name -> name != null && !name.isEmpty())
                .distinct()
                .limit(3)
                .collect(Collectors.joining("、"));
        return items.size() > 3 ? summary + " 等" : summary;
    }

    /**
     * 转换采购单明细为DTO，无成本权限时不下发单价与小计
     */
    public PurchaseOrderItemAdminDTO convertToItemAdminDTO(PurchaseOrderItem item, boolean costVisible) {
        return PurchaseOrderItemAdminDTO.builder()
                .id(item.getId())
                .orderId(item.getOrderId())
                .storeId(item.getStoreId())
                .storeName(item.getStoreName())
                .storeAddress(item.getStoreAddress())
                .productId(item.getProductId())
                .productName(item.getProductName())
                .productCode(item.getProductCode())
                .specification(item.getSpecification())
                .unit(item.getUnit())
                .quantity(item.getQuantity())
                .unitPrice(costVisible ? item.getUnitPrice() : null)
                .subtotal(costVisible ? item.getSubtotal() : null)
                .pickingStatus(item.getPickingStatus())
                .build();
    }
}
