package com.supplychain.module.purchase.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 要货单详情 DTO，管理后台与小程序共用同一份读出结构
 *
 * @author supply-chain
 * @since 2026-06-12
 */
@Data
@Schema(description = "要货单详情")
public class PurchaseRequestDetailDTO {

    @Schema(description = "要货单ID")
    private Long id;

    @Schema(description = "要货单号")
    private String requestNo;

    @Schema(description = "门店名称")
    private String storeName;

    @Schema(description = "期望到货时间")
    private LocalDateTime expectedArrivalTime;

    @Schema(description = "紧急程度")
    private String urgentLevel;

    @Schema(description = "状态")
    private String status;

    @Schema(description = "备注")
    private String remark;

    @Schema(description = "创建时间")
    private LocalDateTime createTime;

    @Schema(description = "最近一次驳回原因，非驳回单为空")
    private String rejectReason;

    @Schema(description = "明细列表")
    private List<PurchaseRequestItemDTO> items;

    @Schema(description = "流程时间轴")
    private List<PurchaseRequestTimelineDTO> timeline;

    @Schema(description = "商品摘要")
    private String productSummary;

    @Schema(description = "商品数量")
    private Integer itemCount;
}
