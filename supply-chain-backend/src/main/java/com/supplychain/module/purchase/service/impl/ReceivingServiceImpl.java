package com.supplychain.module.purchase.service.impl;

import cn.hutool.json.JSONUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.supplychain.common.constant.Constants;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.util.DecimalScale;
import com.supplychain.common.util.LoginUserUtil;
import com.supplychain.module.purchase.dto.PendingReceivingOrderDTO;
import com.supplychain.module.purchase.dto.ReceivingItemDTO;
import com.supplychain.module.purchase.dto.ReceivingRecordDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import com.supplychain.module.purchase.entity.PurchaseOrderItem;
import com.supplychain.module.purchase.mapper.PurchaseOrderAbnormalMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderItemMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.purchase.service.ReceivingService;
import com.supplychain.module.purchase.support.PurchaseOrderReceivingStatusUpdater;
import com.supplychain.module.store.entity.ReceivingItem;
import com.supplychain.module.store.entity.ReceivingRecord;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.ReceivingItemMapper;
import com.supplychain.module.store.mapper.ReceivingRecordMapper;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.supplier.service.SupplierManagementService;
import com.supplychain.module.system.service.SysNotificationService;
import com.supplychain.module.purchase.vo.ReceivingConfirmVO;
import com.supplychain.module.wms.support.ReceivingInboundSupport;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 收货 Service 实现
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ReceivingServiceImpl implements ReceivingService {

    /** 采购单 Mapper，含待收货联表分页及采购单状态回写 */
    private final PurchaseOrderMapper purchaseOrderMapper;
    /** 采购单明细 Mapper，读取明细并按收货结果回写配货状态与数量 */
    private final PurchaseOrderItemMapper purchaseOrderItemMapper;
    /** 收货记录 Mapper，一次收货对应一条记录，兼作重复收货校验 */
    private final ReceivingRecordMapper receivingRecordMapper;
    /** 收货明细 Mapper，保存每条采购明细的实收数量与验收结果 */
    private final ReceivingItemMapper receivingItemMapper;
    /** 采购异常工单 Mapper，收货发现差异时同步写入工单 */
    private final PurchaseOrderAbnormalMapper abnormalMapper;
    /** 门店 Mapper，用于取门店名称 */
    private final StoreMapper storeMapper;
    /** 单店边界，收货记录归属门店取自配置而非会话 */
    private final SingleStoreSupport singleStoreSupport;
    /** 供应商管理服务，收货或异常后重算供应商履约统计 */
    private final SupplierManagementService supplierManagementService;
    /** 系统通知服务，向供应商推送收货完成或异常提醒 */
    private final SysNotificationService sysNotificationService;
    /** 采购单收货状态推进器，与异常处理链路共用同一套状态规则 */
    private final PurchaseOrderReceivingStatusUpdater receivingStatusUpdater;
    /** 收货入库支撑，确认收货后按实收-破损生成门店入库单并加库存 */
    private final ReceivingInboundSupport receivingInboundSupport;

    /**
     * 分页查询本店的待收货采购单，收货 tab 由联表 SQL 一并过滤
     *
     * @param param 分页参数
     * @param status 收货 tab：为空取全部，"5" 只看已收货，其余只看待收货
     * @return 待收货列表分页结果
     */
    @Override
    public PageResult<PendingReceivingOrderDTO> pendingPage(PageParam param, String status) {
        Long storeId = singleStoreSupport.currentStoreId();

        // 按采购单分页：明细行不参与分页，避免一单多明细被截断或重复
        long total = purchaseOrderMapper.selectPendingReceivingCount(storeId, status);
        List<PendingReceivingOrderDTO> records = Collections.emptyList();
        if (total > 0) {
            long offset = (long) (param.getPageNum() - 1) * param.getPageSize();
            records = purchaseOrderMapper.selectPendingReceivingPage(
                    storeId, status, offset, param.getPageSize());
        }

        return PageResult.of(records, total, param.getPageNum(), param.getPageSize());
    }

    /**
     * 确认收货：回写各明细实收数量与配货状态，再由推进器按收货记录算出采购单状态
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void confirm(Long id, ReceivingConfirmVO vo) {
        Long storeId = singleStoreSupport.currentStoreId();
        if (vo.getItems() == null || vo.getItems().isEmpty()) {
            throw new BusinessException("PARAM_INVALID", "收货明细不能为空");
        }

        // 锁定采购单行，串行化同一单的并发确认，避免状态回算读到对方未提交的收货记录
        PurchaseOrder order = purchaseOrderMapper.selectByIdForUpdate(id);
        if (order == null) {
            throw new BusinessException("ORDER_NOT_FOUND", "采购单不存在");
        }

        // 一单只收一次，重复提交直接拦截
        Long existingRecordCount = receivingRecordMapper.selectCount(
                new LambdaQueryWrapper<ReceivingRecord>()
                        .eq(ReceivingRecord::getOrderId, id)
                        .eq(ReceivingRecord::getStoreId, storeId));
        if (existingRecordCount > 0) {
            throw new BusinessException("DUPLICATE_RECEIVING", "该采购单已收货，请勿重复操作");
        }

        // 只有发货之后的状态才允许收货。部分收货 / 部分异常在单店且一单只收一次的链路里产不出，
        // 但收货列表与看板仍按这两态统计存量单据，清掉收货记录重收时要放行，不能与读取面分叉
        if (!StatusEnum.PurchaseOrderStatus.SHIPPED.getValue().equals(order.getStatus())
                && !StatusEnum.PurchaseOrderStatus.STORE_PENDING_RECEIVE.getValue().equals(order.getStatus())
                && !StatusEnum.PurchaseOrderStatus.PARTIALLY_ABNORMAL.getValue().equals(order.getStatus())
                && !StatusEnum.PurchaseOrderStatus.PARTIALLY_RECEIVED.getValue().equals(order.getStatus())) {
            throw new BusinessException("INVALID_STATUS",
                    String.format("采购单状态不允许收货，当前状态: %s", order.getStatus()));
        }

        ReceivingRecord record = new ReceivingRecord();
        record.setOrderId(id);
        record.setStoreId(storeId);
        Store store = storeMapper.selectById(storeId);
        record.setStoreName(store != null ? store.getStoreName() : "门店");
        record.setReceivingTime(LocalDateTime.now());
        record.setRemark(vo.getRemark() != null ? vo.getRemark() : "");
        record.setOperatorId(LoginUserUtil.getUserId());
        record.setOperatorName(LoginUserUtil.getOperatorName());
        record.setStatus(StatusEnum.ReceivingStatus.RECEIVED.getValue());
        try {
            receivingRecordMapper.insert(record);
        } catch (DuplicateKeyException e) {
            // 唯一索引兜底并发重复提交
            throw new BusinessException("DUPLICATE_RECEIVING", "该采购单已收货，请勿重复操作");
        }

        // 明细必须覆盖本店全部商品且不重复，否则未提交明细会永久停留在未配货状态
        List<Long> orderItemIds = vo.getItems().stream()
                .map(ReceivingConfirmVO.ItemQuantityVO::getOrderItemId)
                .collect(Collectors.toList());
        Set<Long> submittedIds = new HashSet<>(orderItemIds);
        if (submittedIds.size() != orderItemIds.size()) {
            throw new BusinessException("DUPLICATE_RECEIVING_ITEM", "收货明细存在重复商品，请检查后重试");
        }
        Map<Long, PurchaseOrderItem> orderItemMap = purchaseOrderItemMapper.selectList(
                        new LambdaQueryWrapper<PurchaseOrderItem>()
                                .eq(PurchaseOrderItem::getOrderId, id)
                                .eq(PurchaseOrderItem::getStoreId, storeId))
                .stream()
                .collect(Collectors.toMap(PurchaseOrderItem::getId, item -> item, (a, b) -> a));
        if (!orderItemMap.keySet().containsAll(submittedIds)) {
            throw new BusinessException("ORDER_ITEM_NOT_OWNED", "商品明细不属于当前门店的采购单");
        }
        if (!submittedIds.containsAll(orderItemMap.keySet())) {
            List<Long> missingIds = orderItemMap.keySet().stream()
                    .filter(itemId -> !submittedIds.contains(itemId))
                    .sorted()
                    .collect(Collectors.toList());
            throw new BusinessException("RECEIVING_ITEMS_INCOMPLETE",
                    "收货明细不完整，缺少商品明细ID: " + missingIds);
        }

        // 保存收货明细
        boolean hasAbnormal = false;
        List<String> abnormalDescriptions = new ArrayList<>();
        List<ReceivingItem> savedReceivingItems = new ArrayList<>();
        boolean hasDamaged = false;
        boolean hasUnqualified = false;
        for (ReceivingConfirmVO.ItemQuantityVO itemVO : vo.getItems()) {
            // 明细使用上面批量预查询的结果
            PurchaseOrderItem orderItem = orderItemMap.get(itemVO.getOrderItemId());
            if (orderItem == null) {
                throw new BusinessException("ORDER_ITEM_NOT_OWNED",
                        "商品明细不属于当前门店的采购单，ID: " + itemVO.getOrderItemId());
            }
            if (itemVO.getReceivedQuantity() == null) {
                throw new BusinessException("PARAM_INVALID",
                        String.format("商品[%s]实收数量不能为空", orderItem.getProductName()));
            }
            // 先归到数量列口径再校验与落库，否则 10.001 会被判定超收、入库后又与流水差一位
            BigDecimal received = DecimalScale.quantity(itemVO.getReceivedQuantity());
            BigDecimal damaged = DecimalScale.quantity(itemVO.getDamagedQuantity() != null
                    ? itemVO.getDamagedQuantity() : BigDecimal.ZERO);

            // 实收数量不得超过采购数量，超收需通过异常上报处理
            if (orderItem.getQuantity() != null && received.compareTo(orderItem.getQuantity()) > 0) {
                throw new BusinessException("RECEIVED_QUANTITY_EXCEEDS_ORDERED",
                        String.format("商品[%s]实际收货数量(%s)不能超过采购数量(%s)",
                                orderItem.getProductName(), received, orderItem.getQuantity()));
            }
            if (damaged.compareTo(received) > 0) {
                throw new BusinessException("DAMAGED_QUANTITY_EXCEEDS_RECEIVED",
                        String.format("商品[%s]破损数量(%s)不能超过实收数量(%s)",
                                orderItem.getProductName(), damaged.toPlainString(), received.toPlainString()));
            }

            ReceivingItem item = new ReceivingItem();
            item.setReceivingId(record.getId());
            item.setOrderItemId(itemVO.getOrderItemId());

            // 收货明细冗余商品快照，商品资料后续变更不影响历史记录
            item.setProductId(orderItem.getProductId());
            item.setProductName(orderItem.getProductName());
            item.setProductCode(orderItem.getProductCode());
            item.setSpecification(orderItem.getSpecification());
            item.setUnit(orderItem.getUnit());
            item.setOrderedQuantity(orderItem.getQuantity());

            item.setActualQuantity(received);

            // 破损数量与差异原因由门店现场登记，差异原因存入备注列
            item.setDamagedQuantity(damaged);
            item.setRemark(itemVO.getDiffReason() != null ? itemVO.getDiffReason() : "");
            // 生产日期可选，有效期由收货入库时按商品保质期推算
            item.setProductionDate(itemVO.getProductionDate());

            // 短缺数量以供应商实际发货量为基准，缺少发货量时退回采购数量
            BigDecimal shipped = orderItem.getActualShippedQuantity() != null
                    ? orderItem.getActualShippedQuantity() : orderItem.getQuantity();
            BigDecimal shortage = BigDecimal.ZERO;
            if (shipped != null) {
                shortage = shipped.subtract(received);
                if (shortage.signum() < 0) {
                    shortage = BigDecimal.ZERO;
                }
            }
            item.setShortageQuantity(shortage);

            // 验收不合格、有破损或有短缺都视为异常
            boolean isUnqualified = "UNQUALIFIED".equals(itemVO.getQualityStatus());
            boolean isAbnormal = isUnqualified || damaged.signum() > 0 || shortage.signum() > 0;
            item.setResult(isAbnormal ? Constants.ACCEPTANCE_RESULT_EXCEPTION : Constants.ACCEPTANCE_RESULT_NORMAL);
            receivingItemMapper.insert(item);
            savedReceivingItems.add(item);

            if (isAbnormal) {
                hasAbnormal = true;
                if (damaged.signum() > 0) {
                    hasDamaged = true;
                }
                if (isUnqualified) {
                    hasUnqualified = true;
                }
                StringBuilder desc = new StringBuilder(orderItem.getProductName());
                if (shortage.signum() > 0) {
                    desc.append(" 短缺").append(shortage.stripTrailingZeros().toPlainString());
                }
                if (damaged.signum() > 0) {
                    desc.append(" 破损").append(damaged.stripTrailingZeros().toPlainString());
                }
                if (isUnqualified) {
                    desc.append(" 验收不合格");
                }
                if (itemVO.getDiffReason() != null && !itemVO.getDiffReason().isEmpty()) {
                    desc.append("（").append(itemVO.getDiffReason()).append("）");
                }
                abnormalDescriptions.add(desc.toString());
            }

            // 收货结果回写到采购明细，采购单的履约进度以这里的数据为准
            PurchaseOrderItem updateItem = new PurchaseOrderItem();
            updateItem.setId(itemVO.getOrderItemId());
            updateItem.setPickedQuantity(received);
            if (isAbnormal) {
                updateItem.setPickingStatus(StatusEnum.ReceivingStatus.EXCEPTION.getValue());
            } else if (orderItem.getQuantity() != null && received.compareTo(orderItem.getQuantity()) < 0) {
                updateItem.setPickingStatus(StatusEnum.ReceivingStatus.PARTIALLY_RECEIVED.getValue());
            } else {
                updateItem.setPickingStatus(StatusEnum.ReceivingStatus.RECEIVED.getValue());
            }
            purchaseOrderItemMapper.updateById(updateItem);
            log.debug("[更新配货状态] 明细ID: {}, 配货状态: {}, 已配货数量: {}",
                    itemVO.getOrderItemId(), updateItem.getPickingStatus(), updateItem.getPickedQuantity());
        }

        // 只要有一件不合格，本次收货整体标记为异常
        if (hasAbnormal) {
            ReceivingRecord updateRecord = new ReceivingRecord();
            updateRecord.setId(record.getId());
            updateRecord.setStatus(StatusEnum.ReceivingStatus.EXCEPTION.getValue());
            receivingRecordMapper.updateById(updateRecord);

            // 收货异常同步生成异常工单，否则采购单显示「部分异常」但后台异常页无单可处理
            insertAbnormalTicket(id, storeId,
                    hasDamaged || hasUnqualified ? "QUALITY_ISSUE" : "QUANTITY_SHORTAGE",
                    "收货异常：" + String.join("；", abnormalDescriptions),
                    LoginUserUtil.getUserId(), LoginUserUtil.getOperatorName(), null);
        }

        // 按本次收货记录推进采购单状态
        receivingStatusUpdater.update(id);

        // 收货即入库：合格数量落到门店仓库存并留痕，破损部分只记账不进库存
        receivingInboundSupport.createFromReceiving(record, savedReceivingItems, order, orderItemMap);

        // 重新计算供应商统计指标（履约评分等）
        if (order.getSupplierId() != null) {
            supplierManagementService.recalculateSupplierStats(order.getSupplierId());
            // 收货结果通知供应商：有不合格商品时走异常提醒
            String storeName = store != null ? store.getStoreName() : "门店";
            if (hasAbnormal) {
                sysNotificationService.notifyAbnormal(order.getSupplierId(), order.getOrderNo());
            } else {
                sysNotificationService.notifyReceived(order.getSupplierId(), order.getOrderNo(), storeName);
            }
        }

        log.info("确认收货完成, orderId: {}, storeId: {}, abnormal: {}", id, storeId, hasAbnormal);
    }

    /**
     * 写入异常工单，门店上报的证据图片同步落库
     */
    private PurchaseOrderAbnormal insertAbnormalTicket(Long orderId, Long storeId, String abnormalType,
                                                       String description, Long operatorId, String operatorName,
                                                       List<String> images) {
        PurchaseOrderAbnormal abnormal = new PurchaseOrderAbnormal();
        abnormal.setOrderId(orderId);
        abnormal.setStoreId(storeId);
        abnormal.setAbnormalType(abnormalType);
        abnormal.setDescription(description);
        abnormal.setAbnormalStatus(StatusEnum.AbnormalStatus.PENDING.getCode());
        abnormal.setOperatorId(operatorId);
        abnormal.setOperatorName(operatorName);
        if (images != null && !images.isEmpty()) {
            abnormal.setEvidenceImages(JSONUtil.toJsonStr(images));
        }
        abnormalMapper.insert(abnormal);
        return abnormal;
    }

    /**
     * 查询指定采购单的全部收货记录及明细，并回填每条明细的发货数量
     *
     * @param orderId 采购单 ID，为空时返回空列表
     * @return 收货记录列表，按收货时间倒序
     */
    @Override
    public List<ReceivingRecordDTO> listByOrder(Long orderId) {
        if (orderId == null) {
            return Collections.emptyList();
        }
        List<ReceivingRecord> records = receivingRecordMapper.selectList(
                new LambdaQueryWrapper<ReceivingRecord>()
                        .eq(ReceivingRecord::getOrderId, orderId)
                        .orderByDesc(ReceivingRecord::getReceivingTime));
        if (records.isEmpty()) {
            return Collections.emptyList();
        }

        List<Long> recordIds = records.stream().map(ReceivingRecord::getId).collect(Collectors.toList());
        Map<Long, List<ReceivingItem>> itemsByRecordId = new HashMap<>();
        receivingItemMapper.selectList(
                        new LambdaQueryWrapper<ReceivingItem>()
                                .in(ReceivingItem::getReceivingId, recordIds))
                .forEach(item -> itemsByRecordId
                        .computeIfAbsent(item.getReceivingId(), k -> new ArrayList<>())
                        .add(item));

        Map<Long, PurchaseOrderItem> orderItemMap = purchaseOrderItemMapper.selectList(
                        new LambdaQueryWrapper<PurchaseOrderItem>()
                                .eq(PurchaseOrderItem::getOrderId, orderId))
                .stream()
                .collect(Collectors.toMap(PurchaseOrderItem::getId, item -> item, (a, b) -> a));

        return records.stream().map(record -> {
            ReceivingRecordDTO dto = convertToReceivingRecordDTO(record);
            List<ReceivingItemDTO> itemDTOs = itemsByRecordId.getOrDefault(record.getId(), Collections.emptyList())
                    .stream()
                    .map(item -> {
                        ReceivingItemDTO itemDTO = convertToReceivingItemDTO(item);
                        PurchaseOrderItem orderItem = orderItemMap.get(item.getOrderItemId());
                        if (orderItem != null) {
                            itemDTO.setShippedQuantity(orderItem.getActualShippedQuantity());
                        }
                        return itemDTO;
                    })
                    .collect(Collectors.toList());
            dto.setItems(itemDTOs);
            return dto;
        }).collect(Collectors.toList());
    }

    /**
     * 将 ReceivingRecord 转换为 ReceivingRecordDTO
     */
    private ReceivingRecordDTO convertToReceivingRecordDTO(ReceivingRecord record) {
        ReceivingRecordDTO dto = new ReceivingRecordDTO();
        dto.setId(record.getId());
        dto.setOrderId(record.getOrderId());
        dto.setStoreId(record.getStoreId());
        dto.setStoreName(record.getStoreName());
        dto.setReceivingTime(record.getReceivingTime());
        dto.setRemark(record.getRemark());
        dto.setOperatorId(record.getOperatorId());
        dto.setOperatorName(record.getOperatorName());
        dto.setCreateTime(record.getCreateTime());
        return dto;
    }

    /**
     * 将 ReceivingItem 转换为 ReceivingItemDTO
     */
    private ReceivingItemDTO convertToReceivingItemDTO(ReceivingItem item) {
        ReceivingItemDTO dto = new ReceivingItemDTO();
        dto.setId(item.getId());
        dto.setReceivingId(item.getReceivingId());
        dto.setOrderItemId(item.getOrderItemId());
        dto.setProductId(item.getProductId());
        dto.setProductName(item.getProductName());
        dto.setProductCode(item.getProductCode());
        dto.setSpecification(item.getSpecification());
        dto.setUnit(item.getUnit());
        dto.setBatchNo(item.getBatchNo());
        dto.setProductionDate(item.getProductionDate());
        dto.setExpiryDate(item.getExpiryDate());
        dto.setOrderedQuantity(item.getOrderedQuantity());
        dto.setActualQuantity(item.getActualQuantity());
        dto.setDamagedQuantity(item.getDamagedQuantity());
        dto.setShortageQuantity(item.getShortageQuantity());
        dto.setResult(item.getResult());
        dto.setRemark(item.getRemark());
        return dto;
    }
}
