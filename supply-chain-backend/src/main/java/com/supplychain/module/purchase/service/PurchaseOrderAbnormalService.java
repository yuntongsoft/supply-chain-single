package com.supplychain.module.purchase.service;

import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalDTO;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalStatisticsDTO;
import com.supplychain.module.purchase.vo.AbnormalSubmitVO;
import com.supplychain.module.purchase.vo.AdminAbnormalHandleVO;
import com.supplychain.module.purchase.vo.SupplierAbnormalResponseVO;

import java.util.List;

/**
 * 采购单异常 Service
 *
 * @author LiuShengDong
 * @since 2026-06-12
 */
public interface PurchaseOrderAbnormalService {

    /**
     * 门店提交异常工单
     *
     * @param orderId 采购单ID
     * @param vo      异常提交信息
     */
    void submitAbnormal(Long orderId, AbnormalSubmitVO vo);

    /**
     * 管理员标记异常（通知门店+供应商）
     *
     * @param orderId 采购单ID
     * @param vo      异常标记信息
     */
    void adminMarkAbnormal(Long orderId, AbnormalSubmitVO vo);

    /**
     * 供应商响应异常
     *
     * @param abnormalId 异常ID
     * @param vo         供应商回复
     */
    void supplierRespond(Long abnormalId, SupplierAbnormalResponseVO vo);

    /**
     * 管理员处理异常
     *
     * @param abnormalId 异常ID
     * @param vo         处理信息
     */
    void adminHandleAbnormal(Long abnormalId, AdminAbnormalHandleVO vo);

    /**
     * 管理员关闭异常工单（不再跟进）
     *
     * @param abnormalId 异常ID
     * @param reason     关闭原因
     */
    void closeAbnormal(Long abnormalId, String reason);

    /**
     * 分页查询异常列表：管理后台与门店端共用，门店端即本店全量
     *
     * @param param          分页参数
     * @param abnormalStatus 原始异常状态（可选）
     * @param statusBucket   展示桶 0 待处理 / 1 处理中 / 2 已解决（可选，优先于状态）
     * @param keyword        关键词搜索（可选）
     * @return 异常分页结果
     */
    PageResult<PurchaseOrderAbnormalDTO> page(PageParam param, Integer abnormalStatus,
                                             Integer statusBucket, String keyword);

    /**
     * 分页查询异常列表（按供应商过滤）
     *
     * @param param        分页参数
     * @param statusBucket 展示桶（可选）
     * @param keyword      关键词搜索（可选）
     * @return 异常分页结果
     */
    PageResult<PurchaseOrderAbnormalDTO> pageBySupplier(PageParam param, Integer statusBucket, String keyword);

    /**
     * 查询异常详情
     *
     * @param id 异常ID
     * @return 异常详情
     */
    PurchaseOrderAbnormalDTO getById(Long id);

    /**
     * 查询采购单的异常记录
     *
     * @param orderId 采购单ID
     * @return 异常记录列表
     */
    List<PurchaseOrderAbnormalDTO> getByOrderId(Long orderId);

    /**
     * 供应商查看异常详情（校验归属）
     *
     * @param id 异常ID
     * @return 异常详情
     */
    PurchaseOrderAbnormalDTO getSupplierDetail(Long id);

    /**
     * 供应商按采购单查询异常（校验归属）
     *
     * @param orderId 采购单ID
     * @return 异常记录列表
     */
    List<PurchaseOrderAbnormalDTO> getSupplierByOrderId(Long orderId);

    /**
     * 当前供应商账号是否可查看该异常证据文件（仅限本供应商采购单下的异常）
     *
     * @param fileId 文件 ID
     * @return true-可访问 false-无权访问
     */
    boolean canAccessEvidence(Long fileId);

    /**
     * 定时任务：检测逾期未配货/发货的订单
     */
    void checkOverdueOrders();

    /**
     * 定时任务：异常升级检测
     */
    void escalateAbnormals();

    /**
     * 获取供应商异常统计数据（仅本供应商范围）
     *
     * @return 各状态数量与今日新增
     */
    PurchaseOrderAbnormalStatisticsDTO getSupplierStatistics();

    /**
     * 获取异常统计数据（全量口径）
     *
     * @return 异常统计数据
     */
    PurchaseOrderAbnormalStatisticsDTO getStatistics();
}
