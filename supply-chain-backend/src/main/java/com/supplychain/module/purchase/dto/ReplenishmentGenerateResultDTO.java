package com.supplychain.module.purchase.dto;

import lombok.Builder;
import lombok.Data;

import java.time.LocalDate;

/**
 * 一次补货建议生成的结果摘要。
 *
 * @author supply-chain
 * @since 2026-12-07
 */
@Data
@Builder
public class ReplenishmentGenerateResultDTO {

    private LocalDate asOfDate;

    /** 本次落库的建议行数（新增与同日覆盖的合计） */
    private int suggestionCount;

    /** 其中可交给门店采纳的行数：状态待处理且建议量大于 0 */
    private int pendingCount;

    /** 因忽略冷却期跳过的门店商品组合数 */
    private int coolingSkipped;

    /** 同日已处于已采纳/已忽略而原样保留的行数 */
    private int settledRows;
}
