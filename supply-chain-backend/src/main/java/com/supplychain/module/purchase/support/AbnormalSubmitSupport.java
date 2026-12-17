package com.supplychain.module.purchase.support;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.util.LoginUserUtil;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import com.supplychain.module.purchase.entity.PurchaseOrderItem;
import com.supplychain.module.purchase.mapper.PurchaseOrderAbnormalMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderItemMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.purchase.vo.AbnormalSubmitVO;
import com.supplychain.module.store.entity.ReceivingRecord;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.ReceivingRecordMapper;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.supplier.service.SupplierManagementService;
import com.supplychain.module.system.service.SysNotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.LocalDateTime;
import java.util.Set;

/**
 * 采购单异常提交支撑：门店提报、管理员标记与系统自动创建异常
 *
 * @author supply-chain
 * @since 2026-11-05
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class AbnormalSubmitSupport {

    private final PurchaseOrderAbnormalMapper abnormalMapper;
    private final PurchaseOrderMapper purchaseOrderMapper;
    /** 异常时把明细的配货状态推到异常 */
    private final PurchaseOrderItemMapper purchaseOrderItemMapper;
    /** 异常与正常收货情况共同决定采购单状态 */
    private final ReceivingRecordMapper receivingRecordMapper;
    /** 补全收货记录上的门店名并校验订单归属 */
    private final StoreMapper storeMapper;
    private final SupplierManagementService supplierManagementService;
    private final SysNotificationService sysNotificationService;
    /** 编程式事务，定时任务按单条订单隔离，单条失败不影响其余订单 */
    private final TransactionTemplate transactionTemplate;
    /** 与门店收货链路共用同一套状态规则 */
    private final PurchaseOrderReceivingStatusUpdater receivingStatusUpdater;
    /** 异常收货记录的归属门店取自配置而非会话 */
    private final SingleStoreSupport singleStoreSupport;

    /**
     * 尚未进入收货环节的履约阶段：异常期间订单挂起，解除后回到原阶段
     */
    private static final Set<String> PRE_ABNORMAL_STAGES = Set.of(
            StatusEnum.PurchaseOrderStatus.PENDING_DELIVERY.getValue(),
            StatusEnum.PurchaseOrderStatus.PICKING.getValue(),
            StatusEnum.PurchaseOrderStatus.PICKED.getValue(),
            StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(),
            StatusEnum.PurchaseOrderStatus.STORE_PENDING_RECEIVE.getValue());

    /**
     * 门店提报异常：异常记录带上门店与佐证材料，收货记录同步标记，状态推进器按剩余明细回算
     */
    public void submitAbnormal(Long orderId, AbnormalSubmitVO vo) {
        log.info("[门店提交异常] 采购单ID: {}, 异常类型: {}", orderId, vo.getAbnormalType());

        PurchaseOrder order = validateOrderForAbnormal(orderId);

        requireNoOpenAbnormal(orderId, vo.getAbnormalType());

        Long operatorId = LoginUserUtil.getOperatorId();
        String operatorName = LoginUserUtil.getOperatorName();
        Long storeId = singleStoreSupport.currentStoreId();

        // 导入的历史库或旧版本单据可能留着别的门店的明细，异常记录只落当前门店，先确认这张单确实属于它
        Long storeItemCount = purchaseOrderItemMapper.selectCount(
                new LambdaQueryWrapper<PurchaseOrderItem>()
                        .eq(PurchaseOrderItem::getOrderId, orderId)
                        .eq(PurchaseOrderItem::getStoreId, storeId));
        if (storeItemCount == 0) {
            throw new BusinessException("ORDER_NOT_BELONG_TO_STORE", "该采购单不属于当前门店");
        }

        PurchaseOrderAbnormal abnormal = insertAbnormal(orderId, storeId, vo.getAbnormalType(),
                vo.getDescription(), vo.getEvidenceImages(), vo.getEvidenceFiles(), operatorId, operatorName);

        saveAbnormalReceivingRecord(orderId, storeId, storeName(storeId),
                vo.getDescription() != null ? vo.getDescription() : "门店上报异常",
                operatorId, operatorName);

        updateOrderStatusByAbnormal(order);

        sysNotificationService.notifyAbnormal(order.getSupplierId(), order.getOrderNo());

        supplierManagementService.recalculateSupplierStats(order.getSupplierId());

        log.info("[门店提交异常] 完成，异常ID: {}", abnormal.getId());
    }

    /**
     * 管理员标记整单异常：生成当前门店的异常收货记录，通知供应商与员工，并把采购单置为异常相关状态
     *
     * @param orderId 采购单 ID
     * @param vo      异常提交参数
     */
    public void adminMarkAbnormal(Long orderId, AbnormalSubmitVO vo) {
        log.info("[管理员标记异常] 采购单ID: {}, 异常类型: {}", orderId, vo.getAbnormalType());

        PurchaseOrder order = validateOrderForAbnormal(orderId);

        requireNoOpenAbnormal(orderId, vo.getAbnormalType());

        Long operatorId = LoginUserUtil.getOperatorId();
        String operatorName = LoginUserUtil.getOperatorName();

        PurchaseOrderAbnormal abnormal = insertAbnormal(orderId, null, vo.getAbnormalType(),
                "[管理员标记] " + vo.getDescription(), vo.getEvidenceImages(), vo.getEvidenceFiles(),
                operatorId, operatorName);

        saveOrderAbnormalReceivingRecord(orderId, "[管理员标记] " + vo.getDescription(),
                operatorId, operatorName);

        updateOrderStatusByAbnormal(order);

        // 供应商一条、员工各一条，不按门店数量重复投递
        sysNotificationService.notifyAbnormalMarkedByAdmin(order.getSupplierId(), order.getOrderNo());

        supplierManagementService.recalculateSupplierStats(order.getSupplierId());

        log.info("[管理员标记异常] 完成，异常ID: {}", abnormal.getId());
    }

    /**
     * 校验采购单是否可以标记异常
     */
    private PurchaseOrder validateOrderForAbnormal(Long orderId) {
        // 锁定采购单行，与门店收货、供应商履约串行化，避免状态并发回写
        PurchaseOrder order = purchaseOrderMapper.selectByIdForUpdate(orderId);
        if (order == null) {
            throw new BusinessException("ORDER_NOT_FOUND", "采购单不存在");
        }

        // 待审核、驳回与作废的单子不进履约，标记异常会把它们推成异常履约状态并生成收货记录，
        // 直接采购的占用也因此再也退不回去
        if (StatusEnum.PurchaseOrderStatus.isInactive(order.getStatus())) {
            throw new BusinessException("INVALID_STATUS", "采购单尚未生效或已作废，无法标记异常");
        }

        if (StatusEnum.PurchaseOrderStatus.RECEIVED.getValue().equals(order.getStatus())) {
            throw new BusinessException("INVALID_STATUS", "采购单已完结，无法标记异常");
        }

        return order;
    }

    /** 同一单的同类异常只允许有一条在处理中，否则门店与供应商会收到成串工单 */
    private boolean hasOpenAbnormal(Long orderId, String abnormalType) {
        return abnormalMapper.selectCount(
                new LambdaQueryWrapper<PurchaseOrderAbnormal>()
                        .eq(PurchaseOrderAbnormal::getOrderId, orderId)
                        .eq(PurchaseOrderAbnormal::getAbnormalType, abnormalType)
                        .in(PurchaseOrderAbnormal::getAbnormalStatus,
                                StatusEnum.AbnormalStatus.PENDING.getCode(),
                                StatusEnum.AbnormalStatus.PROCESSING.getCode())
        ) > 0;
    }

    private void requireNoOpenAbnormal(Long orderId, String abnormalType) {
        if (hasOpenAbnormal(orderId, abnormalType)) {
            throw new BusinessException("DUPLICATE_ABNORMAL", "该类型异常已存在且未处理，请勿重复提交");
        }
    }

    private PurchaseOrderAbnormal insertAbnormal(Long orderId, Long storeId, String abnormalType,
                                                 String description, String evidenceImages,
                                                 String evidenceFiles, Long operatorId, String operatorName) {
        PurchaseOrderAbnormal abnormal = new PurchaseOrderAbnormal();
        abnormal.setOrderId(orderId);
        abnormal.setStoreId(storeId);
        abnormal.setAbnormalType(abnormalType);
        abnormal.setDescription(description);
        abnormal.setEvidenceImages(evidenceImages);
        abnormal.setEvidenceFiles(evidenceFiles);
        abnormal.setAbnormalStatus(StatusEnum.AbnormalStatus.PENDING.getCode());
        abnormal.setOperatorId(operatorId);
        abnormal.setOperatorName(operatorName);
        abnormalMapper.insert(abnormal);
        return abnormal;
    }

    /**
     * 整单异常的收货记录：归属门店取配置而不是会话，定时任务里没有登录态
     */
    private void saveOrderAbnormalReceivingRecord(Long orderId, String remark, Long operatorId, String operatorName) {
        Long storeId = singleStoreSupport.currentStoreId();
        saveAbnormalReceivingRecord(orderId, storeId, storeName(storeId), remark, operatorId, operatorName);
    }

    private String storeName(Long storeId) {
        Store store = storeMapper.selectById(storeId);
        return store != null ? store.getStoreName() : null;
    }

    /**
     * receiving_record 的 uk_order_store 只约束未删除记录，一单一店一条：已存在时叠加异常标记，
     * 保留原收货状态、时间与操作人，异常解除后还要靠它回退
     */
    private void saveAbnormalReceivingRecord(Long orderId, Long storeId, String storeName,
                                             String remark, Long operatorId, String operatorName) {
        ReceivingRecord existing = receivingRecordMapper.selectOne(
                new LambdaQueryWrapper<ReceivingRecord>()
                        .eq(ReceivingRecord::getOrderId, orderId)
                        .eq(ReceivingRecord::getStoreId, storeId)
                        .last("LIMIT 1"));

        if (existing != null) {
            // 已有收货记录时只叠加异常标记，保留原收货状态、时间、备注与操作人
            ReceivingRecord update = new ReceivingRecord();
            update.setId(existing.getId());
            if (!StatusEnum.ReceivingStatus.EXCEPTION.getValue().equals(existing.getStatus())) {
                update.setPreAbnormalStatus(existing.getStatus());
            }
            update.setStatus(StatusEnum.ReceivingStatus.EXCEPTION.getValue());
            receivingRecordMapper.updateById(update);
            log.info("[异常收货记录] 已存在订单{}门店{}的收货记录，叠加异常标记", orderId, storeId);
            return;
        }

        ReceivingRecord record = new ReceivingRecord();
        record.setOrderId(orderId);
        record.setStoreId(storeId);
        record.setStoreName(storeName);
        record.setReceivingTime(LocalDateTime.now());
        record.setRemark(remark);
        record.setOperatorId(operatorId);
        record.setOperatorName(operatorName);
        record.setStatus(StatusEnum.ReceivingStatus.EXCEPTION.getValue());
        record.setAbnormalPlaceholder(1);
        try {
            receivingRecordMapper.insert(record);
        } catch (DuplicateKeyException e) {
            // 并发下同一订单+门店同时落库，唯一索引兜底，转业务提示避免 500
            throw new BusinessException("DUPLICATE_ABNORMAL", "该采购单异常正在处理，请稍后重试");
        }
    }

    /**
     * 明细状态推到异常后由状态推进器回算采购单，部分还是全部异常取决于该单剩余的收货记录
     */
    private void updateOrderStatusByAbnormal(PurchaseOrder order) {
        capturePreAbnormalStage(order);

        PurchaseOrderItem updateItem = new PurchaseOrderItem();
        updateItem.setPickingStatus(StatusEnum.ReceivingStatus.EXCEPTION.getValue());
        // 单店一张单只落一家门店，门店上报与整单标记是同一批明细；已收货的行不动，避免覆盖收货结果
        purchaseOrderItemMapper.update(updateItem,
                new LambdaQueryWrapper<PurchaseOrderItem>()
                        .eq(PurchaseOrderItem::getOrderId, order.getId())
                        .notIn(PurchaseOrderItem::getPickingStatus,
                                StatusEnum.ReceivingStatus.RECEIVED.getValue(),
                                StatusEnum.ReceivingStatus.PARTIALLY_RECEIVED.getValue()));
        log.info("[异常明细状态] 订单ID: {}, 未收货明细状态更新为异常", order.getId());

        receivingStatusUpdater.update(order.getId());
    }

    /**
     * 记录异常前履约阶段：只在订单尚未进入收货环节且首次上报异常时写入，
     * 异常全部解除后由状态推进器恢复该阶段并清空
     */
    private void capturePreAbnormalStage(PurchaseOrder order) {
        String status = order.getStatus();
        if (order.getPreAbnormalStatus() != null || !PRE_ABNORMAL_STAGES.contains(status)) {
            return;
        }
        PurchaseOrder update = new PurchaseOrder();
        update.setId(order.getId());
        update.setPreAbnormalStatus(status);
        purchaseOrderMapper.updateById(update);
        order.setPreAbnormalStatus(status);
        log.info("[异常前阶段] 订单ID: {}, 记录阶段: {}", order.getId(), status);
    }

    /**
     * 自动创建异常记录
     */
    public void safeAutoCreateAbnormal(PurchaseOrder order, String type, String description) {
        try {
            transactionTemplate.executeWithoutResult(status ->
                    autoCreateAbnormal(order, type, description));
        } catch (Exception e) {
            // 单张订单失败不中断整批检测
            log.error("[自动异常] 采购单{}标记异常失败", order.getId(), e);
        }
    }

    private void autoCreateAbnormal(PurchaseOrder order, String type, String description) {
        // 定时任务读到的采购单可能已被处理，加锁后再基于最新数据判断
        PurchaseOrder lockedOrder = purchaseOrderMapper.selectByIdForUpdate(order.getId());
        if (lockedOrder == null) {
            return;
        }

        if (hasOpenAbnormal(order.getId(), type)) {
            return;
        }

        insertAbnormal(order.getId(), null, type, description, null, null, 0L, "系统");

        saveOrderAbnormalReceivingRecord(order.getId(), "[系统自动] " + description, 0L, "系统");

        updateOrderStatusByAbnormal(lockedOrder);

        sysNotificationService.notifyAbnormal(order.getSupplierId(), order.getOrderNo());

        log.warn("[自动异常] 采购单{}自动标记异常，类型: {}", order.getId(), type);
    }
}
