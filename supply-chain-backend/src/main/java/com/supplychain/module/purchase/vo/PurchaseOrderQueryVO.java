package com.supplychain.module.purchase.vo;

import lombok.Data;

/**
 * 采购单查询条件 VO
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
@Data
public class PurchaseOrderQueryVO {

    /**
     * 单个状态，与 statuses 二选一
     */
    private String status;

    /**
     * 逗号分隔的状态集合，门店端按页签显式声明
     */
    private String statuses;

    /**
     * 关键词（采购单号）
     */
    private String keyword;

    /**
     * 创建日期起（yyyy-MM-dd）
     */
    private String createTimeStart;

    /**
     * 创建日期止（yyyy-MM-dd，后端补到当日 23:59:59）
     */
    private String createTimeEnd;

    /**
     * 供应商过滤，供应商端复用同一份查询
     */
    private Long supplierId;

    /**
     * 只取进入履约链路的单据：排除待审核、已驳回与已作废，供小程序「全部」页签使用
     */
    private Boolean activeOnly;
}
