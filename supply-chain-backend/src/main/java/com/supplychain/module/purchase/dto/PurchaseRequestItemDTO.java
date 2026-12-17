package com.supplychain.module.purchase.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.math.BigDecimal;

/**
 * 要货单明细 DTO
 *
 * @author supply-chain
 * @since 2026-06-09
 */
@Data
@Schema(description = "要货单明细")
public class PurchaseRequestItemDTO {

    @Schema(description = "明细ID")
    private Long id;

    @Schema(description = "商品ID")
    private Long productId;

    @Schema(description = "商品名称")
    private String productName;

    @Schema(description = "商品编码")
    private String productCode;

    @Schema(description = "规格")
    private String specification;

    @Schema(description = "单位")
    private String unit;

    @Schema(description = "要货数量")
    private BigDecimal quantity;

    @Schema(description = "参考单价")
    private BigDecimal referencePrice;

    @Schema(description = "备注")
    private String remark;
}
