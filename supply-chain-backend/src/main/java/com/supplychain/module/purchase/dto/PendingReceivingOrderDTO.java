package com.supplychain.module.purchase.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 待收货采购单 DTO：管理后台与小程序共用，只含收货现场要用的字段，
 * 进价口径（总金额、明细单价与小计）不在收货视图下发
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
@Data
@Schema(description = "待收货采购单")
public class PendingReceivingOrderDTO {

    @Schema(description = "采购单ID")
    private Long id;

    @Schema(description = "采购单号")
    private String orderNo;

    @Schema(description = "供应商名称")
    private String supplierName;

    @Schema(description = "状态编码")
    private String status;

    @Schema(description = "配送模式（0-直配 1-集采集配）")
    private Integer deliveryMode;

    @Schema(description = "发货时间，取本店已发货履约记录的发货时间")
    private LocalDateTime shipTime;

    @Schema(description = "创建时间")
    private LocalDateTime createTime;

    @Schema(description = "最近一次收货时间，为空表示本店尚未收货")
    private LocalDateTime receiptTime;

    @Schema(description = "异常类型")
    private String abnormalType;

    @Schema(description = "异常状态：0-待处理 1-处理中 2-已解决 3-已关闭 4-已升级")
    private String abnormalStatus;

    @Schema(description = "异常处理方式")
    private String resolveMethod;

    @Schema(description = "异常处理结果")
    private String handleResult;

    @Schema(description = "管理员处理备注")
    private String adminRemark;

    @Schema(description = "商品明细列表")
    private List<PendingReceivingItemDTO> items;
}
