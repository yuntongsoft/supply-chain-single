package com.supplychain.module.purchase.vo;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

/**
 * 要货单创建请求 VO
 *
 * @author LiuShengDong
 * @since 2026-06-12
 */
@Data
@Schema(description = "要货单创建请求")
public class PurchaseRequestCreateVO {

    @Schema(description = "期望到货时间")
    private LocalDateTime expectedArrivalTime;

    @Schema(description = "紧急程度：NORMAL-普通，URGENT-紧急")
    private String urgentLevel;

    @Schema(description = "备注")
    private String remark;

    @Valid
    @NotEmpty(message = "商品明细不能为空")
    @Schema(description = "商品明细列表", requiredMode = Schema.RequiredMode.REQUIRED)
    private List<ItemVO> items;

    @Data
    @Schema(description = "商品明细项")
    public static class ItemVO {
        @NotNull(message = "商品不能为空")
        @Schema(description = "商品ID")
        private Long productId;

        @NotNull(message = "要货数量不能为空")
        @DecimalMin(value = "0.01", message = "要货数量必须大于 0")
        @Schema(description = "数量")
        private BigDecimal quantity;

        @Schema(description = "补货建议行 ID，从建议填充时带回")
        private Long suggestionId;

        @Schema(description = "备注")
        private String remark;
    }
}
