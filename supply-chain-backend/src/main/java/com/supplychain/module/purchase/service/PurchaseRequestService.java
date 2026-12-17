package com.supplychain.module.purchase.service;

import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.module.purchase.dto.AggregateProductDTO;
import com.supplychain.module.purchase.dto.PurchaseRequestDetailDTO;
import com.supplychain.module.purchase.entity.DemandAggregateItem;
import com.supplychain.module.purchase.entity.PurchaseRequestReviewLog;
import com.supplychain.module.purchase.vo.ImportAggregateResultVO;
import com.supplychain.module.purchase.vo.PurchaseRequestCreateVO;
import com.supplychain.module.purchase.vo.PurchaseRequestQueryVO;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

/**
 * 要货单 Service 接口，管理后台与小程序共用同一套读写
 *
 * @author supply-chain
 * @since 2026-06-17
 */
public interface PurchaseRequestService {

    /**
     * 分页查询要货单，恒定限定配置门店
     */
    PageResult<PurchaseRequestDetailDTO> page(PageParam param, PurchaseRequestQueryVO queryVO);

    /**
     * 要货单详情，含明细、供应商数量与流程时间轴
     */
    PurchaseRequestDetailDTO detail(Long id);

    /**
     * 新建要货单，状态落在待审核并通知后台审核
     */
    void create(PurchaseRequestCreateVO vo);

    /**
     * 撤回待审核要货单，同时释放它采纳的补货建议
     */
    void withdraw(Long id);

    /**
     * 确认已读驳回提醒，首页待办据此清零
     */
    void ackRejected(Long id);

    /**
     * 审核要货单
     */
    void review(Long id, String result, String rejectReason);

    /**
     * 批量审核要货单
     */
    void batchReview(List<Long> ids, String result, String rejectReason);

    /**
     * 智能需求汇总
     */
    List<DemandAggregateItem> getAggregate();

    /**
     * 查询需求汇总商品列表（按商品维度汇总所有要货单）
     */
    PageResult<AggregateProductDTO> getAggregateProductList(PageParam param, String productName, String inquiryStatus);

    /**
     * 查询审核日志
     */
    List<PurchaseRequestReviewLog> getReviewLogs(Long requestId);

    /**
     * 从 Excel 导入要货明细并生成需求汇总
     */
    ImportAggregateResultVO importDemandAggregate(MultipartFile file);
}
