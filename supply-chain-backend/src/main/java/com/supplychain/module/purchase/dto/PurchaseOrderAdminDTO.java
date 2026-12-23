package com.supplychain.module.purchase.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 采购单 DTO：管理后台与小程序共用同一份读出结构，
 * 进价口径字段（totalAmount、明细 unitPrice/subtotal）在无 wmsCost:view 时不下发
 *
 * @author LiuShengDong
 * @since 2026-06-15
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "采购单详情")
public class PurchaseOrderAdminDTO {

    @Schema(description = "采购单ID")
    private Long id;

    @Schema(description = "采购单号")
    private String orderNo;

    @Schema(description = "询价单ID")
    private Long inquiryId;

    @Schema(description = "报价单ID")
    private Long quoteId;

    @Schema(description = "供应商ID")
    private Long supplierId;

    @Schema(description = "供应商名称")
    private String supplierName;

    @Schema(description = "总金额（进价口径，无成本权限时为空）")
    private BigDecimal totalAmount;

    @Schema(description = "状态编码")
    private String status;

    @Schema(description = "创建时间")
    private LocalDateTime createTime;

    @Schema(description = "更新时间")
    private LocalDateTime updateTime;

    @Schema(description = "备注")
    private String remark;

    @Schema(description = "预计到货时间")
    private LocalDateTime deliveryTime;

    @Schema(description = "制单人姓名，仅直接采购的单据有值")
    private String operatorName;

    @Schema(description = "审核人姓名")
    private String auditName;

    @Schema(description = "审核时间")
    private LocalDateTime auditTime;

    @Schema(description = "审核意见")
    private String auditRemark;

    @Schema(description = "商品摘要，取前三个商品名")
    private String productSummary;

    @Schema(description = "明细行数")
    private Integer itemCount;

    @Schema(description = "配送模式（0-直配 1-集采集配）")
    private Integer deliveryMode;

    @Schema(description = "配货完成时间，仅详情返回")
    private LocalDateTime pickTime;

    @Schema(description = "发货时间，仅详情返回")
    private LocalDateTime shipTime;

    @Schema(description = "收货时间，仅详情返回")
    private LocalDateTime receiveTime;

    @Schema(description = "物流单号，仅详情返回")
    private String logisticsNo;

    @Schema(description = "承运公司，仅详情返回")
    private String logisticsCompany;

    @Schema(description = "商品明细列表")
    private List<PurchaseOrderItemAdminDTO> items;
}
