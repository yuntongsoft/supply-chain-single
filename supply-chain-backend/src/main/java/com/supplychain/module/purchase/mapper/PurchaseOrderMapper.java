package com.supplychain.module.purchase.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.supplychain.module.purchase.dto.PendingReceivingOrderDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;
import java.util.List;
import java.util.Map;

/**
 * 采购单 Mapper 接口
 *
 * @author LiuShengDong
 * @since 2026-06-05
 */
@Mapper
public interface PurchaseOrderMapper extends BaseMapper<PurchaseOrder> {

    /**
     * 分页查询待收货采购单（按采购单分页，避免明细行参与分页）
     *
     * @param storeId 门店ID
     * @param status 收货tab（可选）
     * @param offset 偏移量
     * @param pageSize 每页数量
     * @return 待收货DTO列表
     */
    List<PendingReceivingOrderDTO> selectPendingReceivingPage(
            @Param("storeId") Long storeId,
            @Param("status") String status,
            @Param("offset") Long offset,
            @Param("pageSize") Integer pageSize);

    /**
     * 统计待收货采购单数量，与分页查询共用同一段过滤条件
     *
     * @param storeId 门店ID
     * @param status 收货tab（可选）
     * @return 采购单数量
     */
    long selectPendingReceivingCount(
            @Param("storeId") Long storeId,
            @Param("status") String status);

    /**
     * 一次查询采购单各状态统计数量（避免多次selectCount）
     *
     * @return Map，key为status，value为数量
     */
    List<Map<String, Object>> selectStatusStatistics();

    /**
     * 按主键锁定采购单行，串行化同一订单的收货、配货、发货与异常处理
     *
     * @param id 采购单 ID
     * @return 加锁后的采购单，不存在时返回 null
     */
    @Select("SELECT * FROM purchase_order WHERE id = #{id} AND deleted = 0 FOR UPDATE")
    PurchaseOrder selectByIdForUpdate(@Param("id") Long id);
}
