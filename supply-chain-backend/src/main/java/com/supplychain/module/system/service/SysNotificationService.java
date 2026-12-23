package com.supplychain.module.system.service;

import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.module.system.vo.AdminSendNoticeVO;
import com.supplychain.module.system.entity.SysNotification;

import java.util.List;

/**
 * 系统通知 Service 接口
 *
 * <p>一条 sys_notification 就是一个收件人的一条消息：接收者只有门店员工（sys_user）
 * 与供应商账号（supplier_account）两套，已读状态属于收件人本人，因此不提供「广播给某一类人」
 * 的单行写法——那样无法按人记已读，未读角标也就无从算起。
 *
 * @author LiuShengDong
 * @since 2026-06-02
 */
public interface SysNotificationService {

    /**
     * 分页查询消息列表
     *
     * @param param 分页参数
     * @param receiverType 接收者类型，为空表示管理端全量查看
     * @param receiverId 接收者账号ID，为空表示不限定收件人
     * @param notifyType 通知类型：business、warning、system
     * @param isRead 已读标记：0 未读、1 已读，为空表示不限
     * @param keyword 关键字，模糊匹配标题与正文
     * @return 消息分页结果
     */
    PageResult<SysNotification> page(PageParam param, String receiverType, Long receiverId,
                                     String notifyType, String isRead, String keyword);

    /**
     * 未读消息数：与消息列表同一谓词，供收件箱角标使用
     *
     * @param receiverType 接收者类型：0 门店员工、1 供应商账号
     * @param receiverId 接收者账号ID
     */
    Long countUnread(String receiverType, Long receiverId);

    /**
     * 标记单条消息已读，只动该收件人自己的未读消息，不属于他的消息不报错也不生效
     *
     * @param id 消息ID
     * @param receiverType 接收者类型
     * @param receiverId 接收者账号ID
     */
    void markRead(Long id, String receiverType, Long receiverId);

    /**
     * 把某收件人在筛选条件下的未读消息批量置为已读
     *
     * @param receiverType 接收者类型
     * @param receiverId 接收者账号ID
     * @param notifyType 通知类型，为空表示不限
     * @param keyword 关键字，为空表示不限
     * @return 本次标记为已读的消息条数
     */
    int markAllRead(String receiverType, Long receiverId, String notifyType, String keyword);

    /**
     * 读取收件人的通知偏好，未设置按开启处理，与发送侧同一口径
     *
     * @param receiverType 接收者类型
     * @param receiverId 接收者账号ID
     * @return 0 开启、1 关闭
     */
    String notificationEnabled(String receiverType, Long receiverId);

    /**
     * 更新收件人的通知偏好
     *
     * @param receiverType 接收者类型
     * @param receiverId 接收者账号ID
     * @param enabled 0 开启、1 关闭
     */
    void updateNotificationEnabled(String receiverType, Long receiverId, String enabled);

    // 业务通知便捷方法：门店端接收者就是全部启用员工，不再区分「门店」与「管理员」

    /** 要货申请提交 → 通知员工审核 */
    void notifyRequestSubmitted(String storeName, String requestNo, int itemCount);

    /** 要货审核通过 → 通知员工 */
    void notifyRequestApproved(String requestNo);

    /** 要货审核驳回 → 通知员工 */
    void notifyRequestRejected(String requestNo, String rejectReason);

    /** 询价邀请 → 通知供应商 */
    void notifyInquiryInvite(Long supplierId, String inquiryNo);

    /** 供应商已报价 → 通知员工比价 */
    void notifyQuoteSubmit(String supplierName, String inquiryNo);

    /** 中标结果 → 通知供应商 */
    void notifyBidWon(Long supplierId, String inquiryNo);

    /** 未中标通知 → 通知供应商 */
    void notifyBidLost(Long supplierId, String inquiryNo);

    /** 采购单下达 → 通知供应商 */
    void notifyPoCreated(Long supplierId, String orderNo);

    /** 供应商发货 → 通知员工收货 */
    void notifyShipped(String orderNo, String supplierName);

    /** 门店确认收货 → 通知供应商 */
    void notifyReceived(Long supplierId, String orderNo, String storeName);

    /** 履约异常 → 通知供应商与员工 */
    void notifyAbnormal(Long supplierId, String orderNo);

    /** 管理员标记异常 → 通知供应商与员工 */
    void notifyAbnormalMarkedByAdmin(Long supplierId, String orderNo);

    /** 供应商响应异常 → 通知员工跟进 */
    void notifyAbnormalResponded(String orderNo);

    /** 异常超时自动升级 → 通知员工介入 */
    void notifyAbnormalEscalated(String orderNo, int escalationCount);

    /** 采购单终止 → 通知员工重新发起要货申请 */
    void notifyStoreReorderRequest(String orderNo, String reason);

    /** 门店发起出库申请 → 通知员工审核 */
    void notifyOutboundSubmitted(String storeName, String outboundNo, int itemCount);

    /** 出库审核通过 → 通知员工 */
    void notifyOutboundApproved(String outboundNo);

    /** 出库审核驳回 → 通知员工 */
    void notifyOutboundRejected(String outboundNo, String reason);

    /** 出库申请作废 → 通知员工；reversed 为真表示已出库单据冲销过库存 */
    void notifyOutboundCancelled(String outboundNo, boolean reversed);

    /** 门店发起盘点单 → 通知员工审核 */
    void notifyStocktakeSubmitted(String storeName, String stocktakeNo, int itemCount);

    /** 盘点审核通过、差异已调账 → 通知员工 */
    void notifyStocktakeApproved(String stocktakeNo);

    /** 盘点审核驳回 → 通知员工 */
    void notifyStocktakeRejected(String stocktakeNo, String reason);

    /** 盘点单作废 → 通知员工 */
    void notifyStocktakeCancelled(String stocktakeNo);

    /** 门店发起调拨单 → 通知员工审核 */
    void notifyTransferSubmitted(String storeName, String transferNo, int itemCount);

    /** 调拨审核通过、商品在途中 → 通知员工确认收货 */
    void notifyTransferApproved(String fromStoreName, String transferNo);

    /** 调拨审核驳回 → 通知员工 */
    void notifyTransferRejected(String transferNo, String reason);

    /** 调拨单作废 → 通知员工 */
    void notifyTransferCancelled(String transferNo);

    /**
     * 管理后台发送通知：按接收范围逐个收件人落一条消息
     *
     * @param vo 通知参数
     */
    void sendNotice(AdminSendNoticeVO vo);

    /**
     * 填充接收人信息：根据 receiverId 反查账号与名称，供管理端全量列表展示
     *
     * @param notifications 通知列表
     */
    void enrichWithReceiverInfo(List<SysNotification> notifications);

}
