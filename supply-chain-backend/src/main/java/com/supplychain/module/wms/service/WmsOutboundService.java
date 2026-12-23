package com.supplychain.module.wms.service;

import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.module.wms.vo.WmsOutboundAuditVO;
import com.supplychain.module.wms.dto.WmsOutboundOrderDTO;
import com.supplychain.module.wms.vo.WmsOutboundSaveVO;
import com.supplychain.module.wms.vo.WmsOutboundQueryVO;

/**
 * 出库单 Service 接口
 *
 * @author LiuShengDong
 * @since 2026-11-19
 */
public interface WmsOutboundService {

    /**
     * 分页查询出库单，单店版恒定按配置门店过滤
     *
     * @param param 分页参数
     * @param query 过滤条件
     * @return 出库单分页结果
     */
    PageResult<WmsOutboundOrderDTO> pageOutbound(PageParam param, WmsOutboundQueryVO query);

    /**
     * 出库单详情
     *
     * @param id 出库单ID
     * @return 出库单及明细
     */
    WmsOutboundOrderDTO detail(Long id);

    /**
     * 登记出库申请，单据进入待审核，库存此时不动
     *
     * @param saveVO 出库单入参，sourceType 标明录入渠道（门店 store、后台 manual）
     * @return 出库单ID
     */
    Long create(WmsOutboundSaveVO saveVO);

    /**
     * 审核出库单：通过则按明细扣减库存并置为已出库，驳回则只改状态
     *
     * @param id       出库单ID
     * @param auditVO 审核结果与意见
     */
    void audit(Long id, WmsOutboundAuditVO auditVO);

    /**
     * 作废出库单：待审核单据只改状态，已出库单据按明细写「出库作废回滚」流水把库存加回。
     * 调拨生成的凭证统一走调拨单处理
     *
     * @param id 出库单ID
     */
    void cancel(Long id);

    /**
     * 凭证文件归属校验：文件必须登记在本店该张出库单的凭证里，避免按文件ID枚举他单凭证
     *
     * @param orderId 出库单ID
     * @param fileId  文件ID
     * @return 是否允许预览
     */
    boolean canAccessEvidence(Long orderId, Long fileId);
}
