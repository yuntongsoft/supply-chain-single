package com.supplychain.module.wms.vo;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import java.math.BigDecimal;
import java.util.List;

/**
 * 出库单登记入参
 * 管理后台与门店小程序共用，门店恒为配置的唯一门店、发起渠道取会话来源，都不接受入参指定
 *
 * @author supply-chain
 * @since 2026-11-19
 */
@Data
@Schema(description = "出库单登记入参")
public class WmsOutboundSaveVO {

    @Schema(description = "出库类型：1-采购退货 3-其他出库 4-报损出库 5-领用出库")
    private String outboundType;

    @Schema(description = "采购单ID，采购退货必填")
    private Long orderId;

    @Schema(description = "证据图片文件ID的JSON数组字符串，报损建议上传")
    private String evidenceImages;

    @Schema(description = "备注")
    private String remark;

    @Schema(description = "出库明细")
    private List<Item> items;

    /**
     * 出库明细行入参，商品编码/名称/规格/单位由后端按商品资料快照
     */
    @Data
    @Schema(description = "出库明细行入参")
    public static class Item {

        @Schema(description = "商品ID")
        private Long productId;

        @Schema(description = "采购单明细ID，采购退货必填")
        private Long orderItemId;

        @Schema(description = "出库数量，需大于 0")
        private BigDecimal outboundQty;

        @Schema(description = "单价，留空时依次取最近合格入库价与商品参考成本；采购退货一律取采购明细单价")
        private BigDecimal unitPrice;

        @Schema(description = "备注")
        private String remark;
    }
}
