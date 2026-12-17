package com.supplychain.module.purchase.service;

import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.module.purchase.dto.PendingReceivingOrderDTO;
import com.supplychain.module.purchase.dto.ReceivingRecordDTO;
import com.supplychain.module.purchase.vo.ReceivingConfirmVO;

import java.util.List;

/**
 * 收货 Service 接口
 *
 * @author supply-chain
 * @since 2026-12-15
 */
public interface ReceivingService {

    /**
     * 待收货列表：本店已发货且未结案的采购单，按采购单分页
     *
     * @param param 分页参数
     * @param status 收货 tab：为空取全部，"5" 只看已收货，其余只看待收货
     * @return 待收货采购单分页结果
     */
    PageResult<PendingReceivingOrderDTO> pendingPage(PageParam param, String status);

    /**
     * 确认收货：回写明细实收与配货状态、生成入库、推进采购单状态
     *
     * @param orderId 采购单 ID
     * @param vo 收货明细
     */
    void confirm(Long orderId, ReceivingConfirmVO vo);

    /**
     * 采购单维度查收货记录，管理后台详情页与门店入库回查共用
     *
     * @param orderId 采购单 ID
     * @return 按收货时间倒序的收货记录，含明细
     */
    List<ReceivingRecordDTO> listByOrder(Long orderId);
}
