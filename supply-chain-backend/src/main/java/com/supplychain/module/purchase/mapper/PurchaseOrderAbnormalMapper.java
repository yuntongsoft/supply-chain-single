package com.supplychain.module.purchase.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * 采购单异常 Mapper 接口
 *
 * @author LiuShengDong
 * @since 2026-06-11
 */
@Mapper
public interface PurchaseOrderAbnormalMapper extends BaseMapper<PurchaseOrderAbnormal> {

    /**
     * 管理端与门店端共用的异常分页查询
     *
     * @param page     分页参数
     * @param statuses 状态编码列表，为空表示不限状态
     * @param keyword  关键字，匹配异常类型、描述与采购单号
     */
    Page<PurchaseOrderAbnormal> pageWithKeyword(
            Page<PurchaseOrderAbnormal> page,
            @Param("statuses") List<String> statuses,
            @Param("keyword") String keyword
    );

    /**
     * 供应商端异常分页查询
     *
     * @param page       分页参数
     * @param supplierId 供应商 ID
     * @param statuses   状态编码列表，为空表示不限状态
     * @param keyword    关键字，匹配异常类型、描述与采购单号
     */
    Page<PurchaseOrderAbnormal> pageBySupplier(
            Page<PurchaseOrderAbnormal> page,
            @Param("supplierId") Long supplierId,
            @Param("statuses") List<String> statuses,
            @Param("keyword") String keyword
    );

    /**
     * 按状态分组统计异常数量，与列表同口径
     *
     * @param supplierId 供应商 ID，为空表示不限供应商（管理端全量）
     * @return 每行含 abnormalStatus 与 total
     */
    List<Map<String, Object>> countGroupByStatus(@Param("supplierId") Long supplierId);

    /**
     * 统计指定时间之后新增的异常数量
     *
     * @param start      起始时间
     * @param supplierId 供应商 ID，为空表示不限供应商（管理端全量）
     * @return 新增数量
     */
    long countCreatedSince(@Param("start") LocalDateTime start, @Param("supplierId") Long supplierId);
}
