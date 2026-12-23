package com.supplychain.module.purchase.vo;

import lombok.Data;
import org.springframework.format.annotation.DateTimeFormat;

import java.time.LocalDateTime;

/**
 * 要货单查询条件 VO
 *
 * @author LiuShengDong
 * @since 2026-06-15
 */
@Data
public class PurchaseRequestQueryVO {

    /**
     * 关键词（要货单号）
     */
    private String keyword;

    /**
     * 单据状态
     */
    private String status;

    /**
     * 紧急程度
     */
    private String urgency;

    /**
     * 只取门店尚未查看过驳回原因的驳回单，用于门店首页待办清零
     */
    private Integer rejectedUnread;

    /**
     * 开始时间
     */
    @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime startTime;

    /**
     * 结束时间
     */
    @DateTimeFormat(pattern = "yyyy-MM-dd HH:mm:ss")
    private LocalDateTime endTime;
}