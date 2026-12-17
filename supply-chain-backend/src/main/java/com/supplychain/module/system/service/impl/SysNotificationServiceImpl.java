package com.supplychain.module.system.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.common.constant.Constants;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.enums.NotifyTypeEnum;
import com.supplychain.common.enums.PushChannelEnum;
import com.supplychain.common.enums.ReceiverTypeEnum;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.system.vo.AdminSendNoticeVO;
import com.supplychain.module.system.entity.SysNotification;
import com.supplychain.module.system.entity.SysUser;
import com.supplychain.module.supplier.entity.SupplierAccount;
import com.supplychain.module.supplier.mapper.SupplierAccountMapper;
import com.supplychain.module.supplier.mapper.SupplierMapper;
import com.supplychain.module.system.mapper.SysUserMapper;
import com.supplychain.module.system.mapper.SysNotificationMapper;
import com.supplychain.module.system.entity.SysNoticeConfig;
import com.supplychain.module.system.mapper.SysNoticeConfigMapper;
import com.supplychain.module.system.service.SysNotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.stream.Collectors;

/**
 * 系统通知 Service 实现
 *
 * @author supply-chain
 * @since 2026-06-11
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class SysNotificationServiceImpl implements SysNotificationService {

    /** 消息 Mapper，操作 sys_notification 表 */
    private final SysNotificationMapper sysNotificationMapper;
    /** 通知配置 Mapper，用于按通知编码读取渠道开关 */
    private final SysNoticeConfigMapper sysNoticeConfigMapper;
    /** 系统账号 Mapper，单店版门店接收者就是 sys_user 里的内部员工 */
    private final SysUserMapper sysUserMapper;
    /** 供应商账号 Mapper，用于按供应商查账号、按账号ID反查供应商 */
    private final SupplierAccountMapper supplierAccountMapper;
    /** 供应商 Mapper，用于补全消息中的供应商名称 */
    private final SupplierMapper supplierMapper;

    /**
     * 分页查询消息，接收者两个条件为空即管理端全量查看，关键字匹配标题或正文
     *
     * @param param 分页参数
     * @param receiverType 接收者类型：0 门店员工、1 供应商账号
     * @param receiverId 接收者账号ID
     * @param notifyType 通知类型：business、warning、system
     * @param isRead 已读标记：0 未读、1 已读，为空表示不限
     * @param keyword 关键字，模糊匹配标题与正文
     * @return 消息分页结果，按创建时间倒序
     */
    @Override
    public PageResult<SysNotification> page(PageParam param, String receiverType, Long receiverId,
                                           String notifyType, String isRead, String keyword) {
        Page<SysNotification> page = new Page<>(param.getPageNum(), param.getPageSize());
        LambdaQueryWrapper<SysNotification> wrapper = new LambdaQueryWrapper<SysNotification>()
                .eq(receiverType != null, SysNotification::getReceiverType, receiverType)
                .eq(receiverId != null, SysNotification::getReceiverId, receiverId)
                .eq(notifyType != null && !notifyType.isEmpty(), SysNotification::getNotifyType, notifyType)
                .eq(isRead != null && !isRead.isEmpty(), SysNotification::getIsRead, isRead)
                .and(keyword != null && !keyword.isEmpty(), w ->
                    w.like(SysNotification::getTitle, keyword).or().like(SysNotification::getContent, keyword));
        wrapper.orderByDesc(SysNotification::getCreateTime);
        Page<SysNotification> result = sysNotificationMapper.selectPage(page, wrapper);
        return PageResult.of(result.getRecords(), result.getTotal(), param.getPageNum(), param.getPageSize());
    }

    /**
     * 统计收件人的未读消息数，谓词与 {@link #page} 按 isRead=0 查询完全一致，
     * 保证角标数字等于消息列表里的未读条数
     *
     * @param receiverType 接收者类型：0 门店员工、1 供应商账号
     * @param receiverId 接收者账号ID
     * @return 未读条数
     */
    @Override
    public Long countUnread(String receiverType, Long receiverId) {
        return sysNotificationMapper.selectCount(new LambdaQueryWrapper<SysNotification>()
                .eq(SysNotification::getReceiverType, receiverType)
                .eq(SysNotification::getReceiverId, receiverId)
                .eq(SysNotification::getIsRead, Constants.UNREAD));
    }

    /**
     * 单条置为已读：一条 UPDATE 带齐接收者与未读条件，别人的消息自然影响 0 行，
     * 不用先查再改，重复点击也不会刷新阅读时间
     *
     * @param id 消息ID
     * @param receiverType 接收者类型
     * @param receiverId 接收者账号ID
     */
    @Override
    public void markRead(Long id, String receiverType, Long receiverId) {
        sysNotificationMapper.update(null, new LambdaUpdateWrapper<SysNotification>()
                .set(SysNotification::getIsRead, Constants.READ)
                .set(SysNotification::getReadTime, LocalDateTime.now())
                .eq(SysNotification::getId, id)
                .eq(SysNotification::getReceiverType, receiverType)
                .eq(SysNotification::getReceiverId, receiverId)
                .eq(SysNotification::getIsRead, Constants.UNREAD));
    }

    /**
     * 收件人在筛选条件下的未读消息一条 UPDATE 批量置为已读
     *
     * @param receiverType 接收者类型
     * @param receiverId 接收者账号ID，为空时不处理
     * @param notifyType 通知类型，为空时不限制
     * @param keyword 关键字，模糊匹配标题与正文，为空时不限制
     * @return 本次标记为已读的消息条数
     */
    @Override
    public int markAllRead(String receiverType, Long receiverId, String notifyType, String keyword) {
        if (receiverId == null) {
            return 0;
        }
        LambdaUpdateWrapper<SysNotification> wrapper = new LambdaUpdateWrapper<SysNotification>()
                .set(SysNotification::getIsRead, Constants.READ)
                .set(SysNotification::getReadTime, LocalDateTime.now())
                .eq(SysNotification::getIsRead, Constants.UNREAD)
                .eq(SysNotification::getReceiverType, receiverType)
                .eq(SysNotification::getReceiverId, receiverId)
                .eq(notifyType != null && !notifyType.isEmpty(), SysNotification::getNotifyType, notifyType)
                .and(keyword != null && !keyword.isEmpty(), w ->
                        w.like(SysNotification::getTitle, keyword).or().like(SysNotification::getContent, keyword));
        int count = sysNotificationMapper.update(null, wrapper);
        log.info("全部标记已读, receiverType: {}, receiverId: {}, count: {}", receiverType, receiverId, count);
        return count;
    }

    /**
     * 读取通知偏好：列值为空按开启处理，与 {@link #doSend} 的放行条件是同一条规则
     */
    @Override
    public String notificationEnabled(String receiverType, Long receiverId) {
        return normalizeEnabled(rawNotificationEnabled(receiverType, receiverId));
    }

    /**
     * 写回通知偏好，空值归一为开启，避免同一含义在库里留下 null 与 '0' 两种写法
     */
    @Override
    public void updateNotificationEnabled(String receiverType, Long receiverId, String enabled) {
        String value = normalizeEnabled(enabled);
        if (ReceiverTypeEnum.STORE.getCode().equals(receiverType)) {
            SysUser update = new SysUser();
            update.setId(receiverId);
            update.setNotificationEnabled(value);
            sysUserMapper.updateById(update);
        } else if (ReceiverTypeEnum.SUPPLIER.getCode().equals(receiverType)) {
            SupplierAccount update = new SupplierAccount();
            update.setId(receiverId);
            update.setNotificationEnabled(value);
            supplierAccountMapper.updateById(update);
        } else {
            throw new BusinessException("RECEIVER_TYPE_INVALID", "接收者类型不合法");
        }
        log.info("通知偏好更新: receiverType={}, receiverId={}, enabled={}", receiverType, receiverId, value);
    }

    // 业务通知便捷方法：门店端接收者就是全部启用员工，不再区分「门店」与「管理员」

    /**
     * 门店提交要货申请后，通知员工审核
     *
     * @param storeName 门店名称
     * @param requestNo 要货单号
     * @param itemCount 商品项数
     */
    @Override
    public void notifyRequestSubmitted(String storeName, String requestNo, int itemCount) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_REQUEST",
                "新要货申请",
                String.format("%s 提交了要货申请【%s】，共%d项商品，请及时审核", storeName, requestNo, itemCount));
    }

    /**
     * 要货申请审核通过后，通知提交申请的门店员工
     *
     * @param requestNo 要货单号
     */
    @Override
    public void notifyRequestApproved(String requestNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_REQUEST",
                "要货申请通过",
                String.format("您的要货申请【%s】已审核通过，将进入采购流程", requestNo));
    }

    /**
     * 要货申请被驳回后，通知提交申请的门店员工并附上驳回原因
     *
     * @param requestNo 要货单号
     * @param rejectReason 驳回原因
     */
    @Override
    public void notifyRequestRejected(String requestNo, String rejectReason) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_REQUEST",
                "要货申请驳回",
                String.format("您的要货申请【%s】已被驳回，原因：%s", requestNo, rejectReason));
    }

    /**
     * 询价单发出后，通知被邀请的供应商报价
     *
     * @param supplierId 供应商ID
     * @param inquiryNo 询价单号
     */
    @Override
    public void notifyInquiryInvite(Long supplierId, String inquiryNo) {
        sendToSupplier(supplierId, NotifyTypeEnum.BUSINESS.getCode(), "INQUIRY",
                "新询价邀请",
                String.format("您有一笔新的询价【%s】，请及时报价", inquiryNo));
    }

    /**
     * 供应商提交报价后，通知员工进行比价
     *
     * @param supplierName 供应商名称
     * @param inquiryNo 询价单号
     */
    @Override
    public void notifyQuoteSubmit(String supplierName, String inquiryNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "INQUIRY",
                "供应商已报价",
                String.format("%s 已完成询价【%s】的报价", supplierName, inquiryNo));
    }

    /**
     * 询价定标后，通知中标供应商查看采购单
     *
     * @param supplierId 供应商ID
     * @param inquiryNo 询价单号
     */
    @Override
    public void notifyBidWon(Long supplierId, String inquiryNo) {
        sendToSupplier(supplierId, NotifyTypeEnum.BUSINESS.getCode(), "INQUIRY",
                "中标通知",
                String.format("恭喜！您在询价【%s】中中标，请查看采购单", inquiryNo));
    }

    /**
     * 询价定标后，通知未中标供应商
     *
     * @param supplierId 供应商ID
     * @param inquiryNo 询价单号
     */
    @Override
    public void notifyBidLost(Long supplierId, String inquiryNo) {
        sendToSupplier(supplierId, NotifyTypeEnum.BUSINESS.getCode(), "INQUIRY",
                "未中标通知",
                String.format("很遗憾，您在询价【%s】中未中标", inquiryNo));
    }

    /**
     * 采购单生成后，通知供应商及时配货
     *
     * @param supplierId 供应商ID
     * @param orderNo 采购单号
     */
    @Override
    public void notifyPoCreated(Long supplierId, String orderNo) {
        sendToSupplier(supplierId, NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER",
                "新采购单",
                String.format("您有一笔新的采购单【%s】，请及时配货", orderNo));
    }

    /**
     * 供应商发货后，通知门店员工注意收货
     *
     * @param orderNo 采购单号
     * @param supplierName 供应商名称
     */
    @Override
    public void notifyShipped(String orderNo, String supplierName) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER",
                "发货通知",
                String.format("供应商%s已发货，采购单【%s】，请注意收货", supplierName, orderNo));
    }

    /**
     * 门店确认收货后，通知供应商
     *
     * @param supplierId 供应商ID
     * @param orderNo 采购单号
     * @param storeName 门店名称
     */
    @Override
    public void notifyReceived(Long supplierId, String orderNo, String storeName) {
        sendToSupplier(supplierId, NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER",
                "收货确认",
                String.format("门店%s已确认收货，采购单【%s】", storeName, orderNo));
    }

    /**
     * 门店提报的履约异常，同时通知供应商与员工
     *
     * @param supplierId 供应商ID
     * @param orderNo 采购单号
     */
    @Override
    public void notifyAbnormal(Long supplierId, String orderNo) {
        notifyAbnormal(supplierId, orderNo, "出现履约异常");
    }

    /**
     * 管理员标记的履约异常，同时通知供应商与员工，文案点明提报方
     *
     * @param supplierId 供应商ID
     * @param orderNo 采购单号
     */
    @Override
    public void notifyAbnormalMarkedByAdmin(Long supplierId, String orderNo) {
        notifyAbnormal(supplierId, orderNo, "被管理员标记为履约异常");
    }

    /**
     * 履约异常通知两侧：同一句话分别发给供应商与员工，只有收件人不同
     *
     * @param supplierId 供应商ID
     * @param orderNo 采购单号
     * @param reason 异常描述
     */
    private void notifyAbnormal(Long supplierId, String orderNo, String reason) {
        String content = String.format("采购单【%s】%s，请及时处理", orderNo, reason);
        sendToSupplier(supplierId, NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER", "履约异常", content);
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER", "履约异常", content);
    }

    /**
     * 供应商响应异常后，通知员工关注处理进度
     *
     * @param orderNo 采购单号
     */
    @Override
    public void notifyAbnormalResponded(String orderNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER",
                "异常已响应",
                String.format("采购单【%s】的履约异常已由供应商响应，请关注处理进度", orderNo));
    }

    /**
     * 异常超时自动升级后，提醒员工尽快介入
     *
     * @param orderNo 采购单号
     * @param escalationCount 第几次升级
     */
    @Override
    public void notifyAbnormalEscalated(String orderNo, int escalationCount) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER",
                "异常升级提醒",
                String.format("采购单【%s】的履约异常超过 48 小时未处理，已自动升级（第 %d 次）", orderNo, escalationCount));
    }

    /**
     * 采购单因异常终止后，提醒门店按原需求重新发起要货申请
     *
     * @param orderNo 原采购单号
     * @param reason 终止原因
     */
    @Override
    public void notifyStoreReorderRequest(String orderNo, String reason) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "PURCHASE_ORDER",
                "重新发起要货申请",
                String.format("采购单【%s】因异常已终止（原因：%s），请前往【我的】->【新建要货单】重新提交采购需求，可调整数量/规格/供应商", orderNo, reason));
    }

    /**
     * 门店发起出库申请后，通知员工审核
     *
     * @param storeName 门店名称
     * @param outboundNo 出库单号
     * @param itemCount 出库商品项数
     */
    @Override
    public void notifyOutboundSubmitted(String storeName, String outboundNo, int itemCount) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_OUTBOUND",
                "新出库申请",
                String.format("%s 提交了出库申请【%s】，共%d项商品，请及时审核", storeName, outboundNo, itemCount));
    }

    /**
     * 出库申请审核通过、库存已扣减后通知门店
     *
     * @param outboundNo 出库单号
     */
    @Override
    public void notifyOutboundApproved(String outboundNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_OUTBOUND",
                "出库申请通过",
                String.format("您的出库申请【%s】已审核通过，库存已扣减", outboundNo));
    }

    /**
     * 出库申请被驳回后通知门店并附上原因
     *
     * @param outboundNo 出库单号
     * @param reason 驳回原因
     */
    @Override
    public void notifyOutboundRejected(String outboundNo, String reason) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_OUTBOUND",
                "出库申请驳回",
                String.format("您的出库申请【%s】已被驳回，原因：%s", outboundNo, reason));
    }

    /**
     * 出库申请作废后通知门店，作废不一定产生库存变动
     *
     * @param outboundNo 出库单号
     * @param reversed 是否已按明细冲销库存
     */
    @Override
    public void notifyOutboundCancelled(String outboundNo, boolean reversed) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_OUTBOUND",
                "出库申请作废",
                reversed
                        ? String.format("您的出库申请【%s】已作废，出库库存已按明细加回", outboundNo)
                        : String.format("您的出库申请【%s】已作废，未产生库存变动", outboundNo));
    }

    /**
     * 门店提交盘点单后，通知员工审核差异
     *
     * @param storeName 门店名称
     * @param stocktakeNo 盘点单号
     * @param itemCount 盘点项数
     */
    @Override
    public void notifyStocktakeSubmitted(String storeName, String stocktakeNo, int itemCount) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_STOCKTAKE",
                "新盘点单",
                String.format("%s 提交了盘点单【%s】，共%d项商品，请及时审核", storeName, stocktakeNo, itemCount));
    }

    /**
     * 盘点差异审核通过并调账后通知门店
     *
     * @param stocktakeNo 盘点单号
     */
    @Override
    public void notifyStocktakeApproved(String stocktakeNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_STOCKTAKE",
                "盘点差异已生效",
                String.format("您的盘点单【%s】已审核通过，账面库存已按实盘数量调整", stocktakeNo));
    }

    /**
     * 盘点单被驳回后通知门店并附上原因，驳回不产生库存变动
     *
     * @param stocktakeNo 盘点单号
     * @param reason 驳回原因
     */
    @Override
    public void notifyStocktakeRejected(String stocktakeNo, String reason) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_STOCKTAKE",
                "盘点单驳回",
                String.format("您的盘点单【%s】已被驳回，原因：%s", stocktakeNo, reason));
    }

    /**
     * 盘点单作废后通知门店，作废不产生库存变动
     *
     * @param stocktakeNo 盘点单号
     */
    @Override
    public void notifyStocktakeCancelled(String stocktakeNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_STOCKTAKE",
                "盘点单作废",
                String.format("您的盘点单【%s】已作废，未产生库存变动", stocktakeNo));
    }

    /**
     * 门店发起调拨后通知员工审核
     *
     * @param storeName 发起门店名称
     * @param transferNo 调拨单号
     * @param itemCount 调拨项数
     */
    @Override
    public void notifyTransferSubmitted(String storeName, String transferNo, int itemCount) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_TRANSFER",
                "新调拨申请",
                String.format("%s 提交了调拨单【%s】，共%d项商品，请及时审核", storeName, transferNo, itemCount));
    }

    /**
     * 调拨审核通过、商品在途中，通知员工确认收货
     *
     * @param fromStoreName 调出门店名称
     * @param transferNo 调拨单号
     */
    @Override
    public void notifyTransferApproved(String fromStoreName, String transferNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_TRANSFER",
                "调拨商品在途",
                String.format("来自 %s 的调拨单【%s】已审核通过，商品在途中，请到货后确认收货",
                        fromStoreName == null ? "调出门店" : fromStoreName, transferNo));
    }

    /**
     * 调拨单被驳回后通知调出门店并附上原因，驳回不产生库存变动
     *
     * @param transferNo 调拨单号
     * @param reason 驳回原因
     */
    @Override
    public void notifyTransferRejected(String transferNo, String reason) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_TRANSFER",
                "调拨单驳回",
                String.format("您的调拨单【%s】已被驳回，原因：%s", transferNo, reason));
    }

    /**
     * 调拨单作废后通知调出门店，作废不产生库存变动
     *
     * @param transferNo 调拨单号
     */
    @Override
    public void notifyTransferCancelled(String transferNo) {
        sendToStore(NotifyTypeEnum.BUSINESS.getCode(), "WMS_TRANSFER",
                "调拨单作废",
                String.format("您的调拨单【%s】已作废，未产生库存变动", transferNo));
    }

    // 管理后台发送

    /**
     * 管理后台发送通知：先校验通知编码与站内信开关，再按接收范围逐个收件人走
     * {@link #doSend}，与业务通知共用同一套配置与偏好门禁
     *
     * @param vo 发送通知请求，包含通知编码、标题、内容、接收者类型与接收者ID列表
     */
    @Override
    public void sendNotice(AdminSendNoticeVO vo) {
        String notifyCode = vo.getNotifyCode();
        SysNoticeConfig config = sysNoticeConfigMapper.selectOne(new LambdaQueryWrapper<SysNoticeConfig>()
                .eq(SysNoticeConfig::getNoticeCode, notifyCode)
                .eq(SysNoticeConfig::getSysEnabled, StatusEnum.CommontStatus.ENABLED.getValue()));
        if (config == null) {
            throw new BusinessException("发送通知失败，通知编码notifyCode不存在或未开启站内信");
        }

        // receiverType: all-全部 / 0-门店员工 / 1-供应商账号
        if ("all".equals(vo.getReceiverType())) {
            sendToStore(config.getNoticeType(), notifyCode, vo.getTitle(), vo.getContent());
            sendToSupplierAccounts(config.getNoticeType(), notifyCode, vo.getTitle(), vo.getContent());
        } else if (ReceiverTypeEnum.STORE.getCode().equals(vo.getReceiverType())) {
            for (Long id : requireReceiverIds(vo)) {
                doSend(ReceiverTypeEnum.STORE.getCode(), id, config.getNoticeType(), notifyCode, vo.getTitle(), vo.getContent());
            }
        } else if (ReceiverTypeEnum.SUPPLIER.getCode().equals(vo.getReceiverType())) {
            for (Long id : requireReceiverIds(vo)) {
                doSend(ReceiverTypeEnum.SUPPLIER.getCode(), id, config.getNoticeType(), notifyCode, vo.getTitle(), vo.getContent());
            }
        } else {
            throw new BusinessException("RECEIVER_TYPE_INVALID", "接收者类型不合法");
        }
        log.info("发送通知: title={}, notifyCode={}, receiverType={}", vo.getTitle(), notifyCode, vo.getReceiverType());
    }

    /** 指定接收者范围必须给出账号ID，否则一条都发不出去 */
    private List<Long> requireReceiverIds(AdminSendNoticeVO vo) {
        if (vo.getReceiverIds() == null || vo.getReceiverIds().isEmpty()) {
            throw new BusinessException("RECEIVER_REQUIRED", "指定接收者时必须选择接收者");
        }
        return vo.getReceiverIds();
    }

    /**
     * 批量补全消息的接收人账号与名称，按员工、供应商账号分别批量查询，避免逐条查库
     *
     * @param notifications 待补全的消息列表
     */
    @Override
    public void enrichWithReceiverInfo(List<SysNotification> notifications) {
        if (notifications == null || notifications.isEmpty()) return;

        // 收集需要查询的账号ID（按类型分组）：两类账号的ID共用一段数值空间，只能按类型分别反查
        List<Long> storeUserIds = notifications.stream()
                .filter(n -> ReceiverTypeEnum.STORE.getCode().equals(n.getReceiverType()) && n.getReceiverId() != null)
                .map(SysNotification::getReceiverId).collect(Collectors.toList());
        List<Long> supplierAccountIds = notifications.stream()
                .filter(n -> ReceiverTypeEnum.SUPPLIER.getCode().equals(n.getReceiverType()) && n.getReceiverId() != null)
                .map(SysNotification::getReceiverId).collect(Collectors.toList());

        Map<Long, SysUser> storeUserMap = new HashMap<>();
        if (!storeUserIds.isEmpty()) {
            sysUserMapper.selectBatchIds(storeUserIds)
                    .forEach(u -> storeUserMap.put(u.getId(), u));
        }
        Map<Long, SupplierAccount> supplierAccountMap = new HashMap<>();
        if (!supplierAccountIds.isEmpty()) {
            supplierAccountMapper.selectBatchIds(supplierAccountIds)
                    .forEach(a -> supplierAccountMap.put(a.getId(), a));
        }

        Map<Long, String> supplierNameMap = new HashMap<>();
        if (!supplierAccountMap.isEmpty()) {
            List<Long> supplierIds = supplierAccountMap.values().stream()
                    .map(SupplierAccount::getSupplierId).filter(Objects::nonNull).distinct().collect(Collectors.toList());
            if (!supplierIds.isEmpty()) {
                supplierMapper.selectBatchIds(supplierIds)
                        .forEach(s -> supplierNameMap.put(s.getId(), s.getSupplierName()));
            }
        }

        for (SysNotification n : notifications) {
            if (ReceiverTypeEnum.STORE.getCode().equals(n.getReceiverType())) {
                SysUser user = storeUserMap.get(n.getReceiverId());
                if (user != null) {
                    n.setReceiverAccount(user.getUsername());
                    n.setReceiverName(user.getRealName() != null ? user.getRealName() : user.getUsername());
                } else {
                    n.setReceiverName("员工账号#" + n.getReceiverId());
                }
            } else if (ReceiverTypeEnum.SUPPLIER.getCode().equals(n.getReceiverType())) {
                SupplierAccount account = supplierAccountMap.get(n.getReceiverId());
                if (account != null) {
                    n.setReceiverAccount(account.getAccount());
                    n.setReceiverName(supplierNameMap.getOrDefault(account.getSupplierId(), "未知供应商"));
                } else {
                    n.setReceiverName("供应商账号#" + n.getReceiverId());
                }
            }
        }
    }

    // 私有辅助方法

    /**
     * 发送通知给门店：单店版没有「某个门店的账号」这一层，全部启用员工都是收件人
     *
     * @param notifyType 通知类型编码
     * @param notifyCode 通知配置编码，如 PURCHASE_ORDER
     * @param title 消息标题
     * @param content 消息正文
     */
    private void sendToStore(String notifyType, String notifyCode, String title, String content) {
        List<SysUser> accounts = sysUserMapper.selectList(
                new LambdaQueryWrapper<SysUser>()
                        .select(SysUser::getId)
                        .eq(SysUser::getStatus, StatusEnum.CommontStatus.ENABLED.getValue()));
        if (accounts.isEmpty()) {
            log.debug("[通知] 门店无启用的账号，跳过发送");
            return;
        }
        for (SysUser account : accounts) {
            doSend(ReceiverTypeEnum.STORE.getCode(), account.getId(), notifyType, notifyCode, title, content);
        }
    }

    /**
     * 发送通知给全部启用供应商账号，用于管理后台的「全部用户」范围
     *
     * @param notifyType 通知类型编码
     * @param notifyCode 通知配置编码
     * @param title 消息标题
     * @param content 消息正文
     */
    private void sendToSupplierAccounts(String notifyType, String notifyCode, String title, String content) {
        List<SupplierAccount> accounts = supplierAccountMapper.selectList(
                new LambdaQueryWrapper<SupplierAccount>()
                        .select(SupplierAccount::getId)
                        .eq(SupplierAccount::getStatus, StatusEnum.CommontStatus.ENABLED.getValue()));
        for (SupplierAccount account : accounts) {
            doSend(ReceiverTypeEnum.SUPPLIER.getCode(), account.getId(), notifyType, notifyCode, title, content);
        }
    }

    /**
     * 发送通知给指定供应商：根据供应商ID查找对应账号，向每个账号各发一条
     *
     * @param supplierId 供应商ID
     * @param notifyType 通知类型编码
     * @param notifyCode 通知配置编码
     * @param title 消息标题
     * @param content 消息正文
     */
    private void sendToSupplier(Long supplierId, String notifyType, String notifyCode, String title, String content) {
        List<SupplierAccount> accounts = supplierAccountMapper.selectList(
                new LambdaQueryWrapper<SupplierAccount>()
                        .select(SupplierAccount::getId)
                        .eq(SupplierAccount::getSupplierId, supplierId)
                        .eq(SupplierAccount::getStatus, StatusEnum.CommontStatus.ENABLED.getValue()));
        if (accounts.isEmpty()) {
            log.debug("[通知] 供应商 {} 无启用的账号，跳过发送", supplierId);
            return;
        }
        for (SupplierAccount account : accounts) {
            doSend(ReceiverTypeEnum.SUPPLIER.getCode(), account.getId(), notifyType, notifyCode, title, content);
        }
    }

    /**
     * 单条消息落库：先校验通知配置的站内信开关与接收人的通知偏好，通过后以未读状态插入
     *
     * @param receiverType 接收者类型：0 门店员工、1 供应商账号
     * @param receiverId 接收者账号ID
     * @param notifyType 通知类型编码
     * @param notifyCode 通知配置编码
     * @param title 消息标题
     * @param content 消息正文
     */
    private void doSend(String receiverType, Long receiverId, String notifyType, String notifyCode, String title, String content) {
        // 检查通知配置：是否启用该类型通知 + 站内信渠道是否开启
        if (!isNotificationEnabled(notifyCode, "sys")) {
            log.debug("[通知] 类型 {} 已禁用或未配置，跳过发送", notifyCode != null ? notifyCode : notifyType);
            return;
        }

        // 检查用户级通知偏好：员工与供应商都能关掉自己的通知
        if (!StatusEnum.CommontStatus.ENABLED.getValue().equals(notificationEnabled(receiverType, receiverId))) {
            log.debug("[通知] 用户 receiverType={}, receiverId={} 已关闭通知，跳过发送", receiverType, receiverId);
            return;
        }

        SysNotification notification = new SysNotification();
        notification.setReceiverType(receiverType);
        notification.setReceiverId(receiverId);
        notification.setNotifyType(notifyType);
        notification.setNotifyCode(notifyCode);
        notification.setTitle(title);
        notification.setContent(content);
        notification.setIsRead(Constants.UNREAD);
        notification.setPushChannel(PushChannelEnum.INTERNAL.getCode());
        sysNotificationMapper.insert(notification);
        log.debug("[通知] type={}, code={}, title={}, receiverType={}, receiverId={}", notifyType, notifyCode, title, receiverType, receiverId);
    }

    /**
     * 取账号表上的原始偏好值，账号不存在或类型未知时返回空，由 {@link #normalizeEnabled} 归为开启
     */
    private String rawNotificationEnabled(String receiverType, Long receiverId) {
        if (ReceiverTypeEnum.STORE.getCode().equals(receiverType)) {
            SysUser user = sysUserMapper.selectById(receiverId);
            return user == null ? null : user.getNotificationEnabled();
        }
        if (ReceiverTypeEnum.SUPPLIER.getCode().equals(receiverType)) {
            SupplierAccount account = supplierAccountMapper.selectById(receiverId);
            return account == null ? null : account.getNotificationEnabled();
        }
        return null;
    }

    /** 偏好列只有显式 '1' 才是关闭，null 与 '0' 都表示开启 */
    private String normalizeEnabled(String value) {
        return StatusEnum.CommontStatus.DISABLED.getValue().equals(value)
                ? StatusEnum.CommontStatus.DISABLED.getValue()
                : StatusEnum.CommontStatus.ENABLED.getValue();
    }

    /**
     * 检查通知配置是否允许发送
     * @param noticeCode 通知编码（对应 sys_notice_config.notice_code）
     * @param channel    渠道: "sys"-站内信 "sms"-短信 "email"-邮件
     * @return true=允许发送 false=禁止发送
     */
    private boolean isNotificationEnabled(String noticeCode, String channel) {
        SysNoticeConfig config = sysNoticeConfigMapper.selectOne(
                new LambdaQueryWrapper<SysNoticeConfig>()
                        .eq(SysNoticeConfig::getNoticeCode, noticeCode));
        if (config == null) {
            // 未配置的通知类型默认允许发送
            return true;
        }
        // status: 0=启用, 1=禁用
        if (StatusEnum.CommontStatus.DISABLED.getValue().equals(config.getStatus())) {
            return false;
        }
        // 检查对应渠道是否开启
        return switch (channel) {
            case "sys" -> StatusEnum.CommontStatus.ENABLED.getValue().equals(config.getSysEnabled());
            case "sms" -> StatusEnum.CommontStatus.ENABLED.getValue().equals(config.getSmsEnabled());
            case "email" -> StatusEnum.CommontStatus.ENABLED.getValue().equals(config.getEmailEnabled());
            default -> true;
        };
    }
}
