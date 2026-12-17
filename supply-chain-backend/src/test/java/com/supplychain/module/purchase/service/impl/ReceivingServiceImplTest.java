package com.supplychain.module.purchase.service.impl;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.baomidou.mybatisplus.core.toolkit.LambdaUtils;
import com.supplychain.common.constant.Constants;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.purchase.dto.PendingReceivingOrderDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import com.supplychain.module.purchase.entity.PurchaseOrderItem;
import com.supplychain.module.purchase.mapper.PurchaseOrderAbnormalMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderItemMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.purchase.support.PurchaseOrderReceivingStatusUpdater;
import com.supplychain.module.purchase.vo.ReceivingConfirmVO;
import com.supplychain.module.store.entity.ReceivingItem;
import com.supplychain.module.store.entity.ReceivingRecord;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.ReceivingItemMapper;
import com.supplychain.module.store.mapper.ReceivingRecordMapper;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.supplier.service.SupplierManagementService;
import com.supplychain.module.system.service.SysNotificationService;
import com.supplychain.module.wms.support.ReceivingInboundSupport;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.dao.DuplicateKeyException;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doAnswer;
import static org.mockito.Mockito.mockStatic;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 收货确认的守卫分支与回写口径：一单只能收一次、明细必须齐且属于本店，
 * 差异要落到异常工单，数量与状态回写以实收为准
 */
@ExtendWith(MockitoExtension.class)
class ReceivingServiceImplTest {

    @Mock
    private PurchaseOrderMapper purchaseOrderMapper;
    @Mock
    private PurchaseOrderItemMapper purchaseOrderItemMapper;
    @Mock
    private ReceivingRecordMapper receivingRecordMapper;
    @Mock
    private ReceivingItemMapper receivingItemMapper;
    @Mock
    private PurchaseOrderAbnormalMapper abnormalMapper;
    @Mock
    private StoreMapper storeMapper;
    @Mock
    private SingleStoreSupport singleStoreSupport;
    @Mock
    private SupplierManagementService supplierManagementService;
    @Mock
    private SysNotificationService sysNotificationService;
    @Mock
    private PurchaseOrderReceivingStatusUpdater receivingStatusUpdater;
    @Mock
    private ReceivingInboundSupport receivingInboundSupport;

    @InjectMocks
    private ReceivingServiceImpl service;

    @BeforeAll
    static void installColumnCache() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, ReceivingRecord.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, ReceivingItem.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, PurchaseOrderItem.class));
    }

    private PurchaseOrder shippableOrder(String status) {
        PurchaseOrder order = new PurchaseOrder();
        order.setId(1L);
        order.setOrderNo("PO1001");
        order.setSupplierId(20L);
        order.setStatus(status);
        return order;
    }

    private PurchaseOrderItem orderItem(Long id, String quantity, String shipped) {
        PurchaseOrderItem item = new PurchaseOrderItem();
        item.setId(id);
        item.setOrderId(1L);
        item.setStoreId(1L);
        item.setProductId(100L);
        item.setProductName("土豆");
        item.setProductCode("P100");
        item.setUnit("kg");
        item.setQuantity(new BigDecimal(quantity));
        item.setActualShippedQuantity(shipped == null ? null : new BigDecimal(shipped));
        return item;
    }

    private ReceivingConfirmVO confirmVO(ReceivingConfirmVO.ItemQuantityVO... items) {
        ReceivingConfirmVO vo = new ReceivingConfirmVO();
        vo.setItems(List.of(items));
        return vo;
    }

    private ReceivingConfirmVO.ItemQuantityVO itemVO(Long orderItemId, String received, String damaged, String quality) {
        ReceivingConfirmVO.ItemQuantityVO vo = new ReceivingConfirmVO.ItemQuantityVO();
        vo.setOrderItemId(orderItemId);
        vo.setReceivedQuantity(received == null ? null : new BigDecimal(received));
        vo.setDamagedQuantity(damaged == null ? null : new BigDecimal(damaged));
        vo.setQualityStatus(quality);
        return vo;
    }

    /**
     * 操作人取自会话，未登录时 getUserId 直接抛 ACCOUNT_SCOPE_DENIED；
     * isLogin 保持 false，让 getOperatorName 走空串分支而不是去取会话里的用户对象
     */
    private void stubOperator(MockedStatic<StpUtil> stpUtil) {
        stpUtil.when(StpUtil::getLoginIdAsString).thenReturn("u_7");
    }

    /** 模拟 insert 回填主键：收货明细与异常工单都靠它挂到本次收货记录 */
    private void backfillRecordId() {
        doAnswer(invocation -> {
            ((ReceivingRecord) invocation.getArgument(0)).setId(500L);
            return 1;
        }).when(receivingRecordMapper).insert(any(ReceivingRecord.class));
    }

    @Test
    void rejectsEmptyReceivingItems() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        ReceivingConfirmVO vo = new ReceivingConfirmVO();

        BusinessException error = assertThrows(BusinessException.class, () -> service.confirm(1L, vo));
        assertEquals("PARAM_INVALID", error.getErrorCode());
        verify(purchaseOrderMapper, never()).selectByIdForUpdate(any());
    }

    @Test
    void rejectsUnknownOrder() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectByIdForUpdate(1L)).thenReturn(null);

        BusinessException error = assertThrows(BusinessException.class,
                () -> service.confirm(1L, confirmVO(itemVO(11L, "5", null, "QUALIFIED"))));
        assertEquals("ORDER_NOT_FOUND", error.getErrorCode());
    }

    @Test
    void blocksSecondReceivingOfSameOrder() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectByIdForUpdate(1L))
                .thenReturn(shippableOrder(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue()));
        when(receivingRecordMapper.selectCount(any())).thenReturn(1L);

        BusinessException error = assertThrows(BusinessException.class,
                () -> service.confirm(1L, confirmVO(itemVO(11L, "5", null, "QUALIFIED"))));
        assertEquals("DUPLICATE_RECEIVING", error.getErrorCode());
        verify(receivingRecordMapper, never()).insert(any(ReceivingRecord.class));
    }

    @Test
    void translatesUniqueIndexConflictIntoDuplicateReceiving() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectByIdForUpdate(1L))
                .thenReturn(shippableOrder(StatusEnum.PurchaseOrderStatus.STORE_PENDING_RECEIVE.getValue()));
        when(receivingRecordMapper.selectCount(any())).thenReturn(0L);
        when(receivingRecordMapper.insert(any(ReceivingRecord.class)))
                .thenThrow(new DuplicateKeyException("uk_order_store"));

        BusinessException error;
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            error = assertThrows(BusinessException.class,
                    () -> service.confirm(1L, confirmVO(itemVO(11L, "5", null, "QUALIFIED"))));
        }
        assertEquals("DUPLICATE_RECEIVING", error.getErrorCode());
        verify(receivingItemMapper, never()).insert(any(ReceivingItem.class));
        verify(receivingStatusUpdater, never()).update(any());
    }

    @Test
    void rejectsOrderBeforeShipment() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectByIdForUpdate(1L))
                .thenReturn(shippableOrder(StatusEnum.PurchaseOrderStatus.PICKING.getValue()));
        when(receivingRecordMapper.selectCount(any())).thenReturn(0L);

        BusinessException error = assertThrows(BusinessException.class,
                () -> service.confirm(1L, confirmVO(itemVO(11L, "5", null, "QUALIFIED"))));
        assertEquals("INVALID_STATUS", error.getErrorCode());
    }

    @Test
    void rejectsDuplicatedOrderItem() {
        // 重复明细在校验阶段就拦下，还没走到本店明细查询
        stubShippedOrder(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue());

        BusinessException error;
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            error = assertThrows(BusinessException.class, () -> service.confirm(1L,
                    confirmVO(itemVO(11L, "5", null, "QUALIFIED"), itemVO(11L, "5", null, "QUALIFIED"))));
        }
        assertEquals("DUPLICATE_RECEIVING_ITEM", error.getErrorCode());
    }

    @Test
    void rejectsItemOfAnotherStore() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "5", null));

        BusinessException error;
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            error = assertThrows(BusinessException.class, () -> service.confirm(1L,
                    confirmVO(itemVO(11L, "5", null, "QUALIFIED"), itemVO(12L, "5", null, "QUALIFIED"))));
        }
        assertEquals("ORDER_ITEM_NOT_OWNED", error.getErrorCode());
    }

    @Test
    void rejectsPartialSubmissionLeavingItemUnreceived() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(),
                orderItem(11L, "5", null), orderItem(12L, "3", null));

        BusinessException error;
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            error = assertThrows(BusinessException.class,
                    () -> service.confirm(1L, confirmVO(itemVO(11L, "5", null, "QUALIFIED"))));
        }
        assertEquals("RECEIVING_ITEMS_INCOMPLETE", error.getErrorCode());
    }

    @Test
    void rejectsQuantityAboveOrdered() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "5", "5"));

        BusinessException error;
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            error = assertThrows(BusinessException.class,
                    () -> service.confirm(1L, confirmVO(itemVO(11L, "6", null, "QUALIFIED"))));
        }
        assertEquals("RECEIVED_QUANTITY_EXCEEDS_ORDERED", error.getErrorCode());
        verify(receivingStatusUpdater, never()).update(any());
    }

    @Test
    void rejectsDamagedAboveReceived() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "5", "5"));

        BusinessException error;
        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            error = assertThrows(BusinessException.class,
                    () -> service.confirm(1L, confirmVO(itemVO(11L, "2", "3", "QUALIFIED"))));
        }
        assertEquals("DAMAGED_QUANTITY_EXCEEDS_RECEIVED", error.getErrorCode());
    }

    @Test
    void recordsShortageAsQuantityAbnormalTicket() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "5", "5"));
        backfillRecordId();
        Store store = new Store();
        store.setId(1L);
        store.setStoreName("中心店");
        when(storeMapper.selectById(1L)).thenReturn(store);

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            service.confirm(1L, confirmVO(itemVO(11L, "4", null, "QUALIFIED")));
        }

        ArgumentCaptor<ReceivingItem> itemCaptor = ArgumentCaptor.forClass(ReceivingItem.class);
        verify(receivingItemMapper).insert(itemCaptor.capture());
        ReceivingItem saved = itemCaptor.getValue();
        assertEquals(500L, saved.getReceivingId());
        assertEquals(new BigDecimal("5"), saved.getOrderedQuantity());
        // 实收与短缺是归到数量列口径后的值，两位；采购数量是原样带出的快照
        assertEquals(new BigDecimal("4.00"), saved.getActualQuantity());
        assertEquals(new BigDecimal("1.00"), saved.getShortageQuantity());
        assertEquals(Constants.ACCEPTANCE_RESULT_EXCEPTION, saved.getResult());

        // 短缺不改采购数量，只把已配货数量压到实收，明细随之记为异常而不是部分收货
        ArgumentCaptor<PurchaseOrderItem> updateCaptor = ArgumentCaptor.forClass(PurchaseOrderItem.class);
        verify(purchaseOrderItemMapper).updateById(updateCaptor.capture());
        PurchaseOrderItem updated = updateCaptor.getValue();
        assertEquals(11L, updated.getId());
        assertEquals(new BigDecimal("4.00"), updated.getPickedQuantity());
        assertEquals(StatusEnum.ReceivingStatus.EXCEPTION.getValue(), updated.getPickingStatus());

        ArgumentCaptor<ReceivingRecord> recordCaptor = ArgumentCaptor.forClass(ReceivingRecord.class);
        verify(receivingRecordMapper).updateById(recordCaptor.capture());
        assertEquals(StatusEnum.ReceivingStatus.EXCEPTION.getValue(), recordCaptor.getValue().getStatus());

        ArgumentCaptor<PurchaseOrderAbnormal> ticketCaptor = ArgumentCaptor.forClass(PurchaseOrderAbnormal.class);
        verify(abnormalMapper).insert(ticketCaptor.capture());
        PurchaseOrderAbnormal ticket = ticketCaptor.getValue();
        assertEquals("QUANTITY_SHORTAGE", ticket.getAbnormalType());
        assertTrue(ticket.getDescription().contains("短缺"));
        assertEquals(StatusEnum.AbnormalStatus.PENDING.getCode(), ticket.getAbnormalStatus());

        verify(sysNotificationService).notifyAbnormal(20L, "PO1001");
        verify(sysNotificationService, never()).notifyReceived(any(), any(), any());
    }

    @Test
    void damagedReceiptRaisesQualityTicketAndKeepsSupplierStats() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "2", "2"));
        backfillRecordId();

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            service.confirm(1L, confirmVO(itemVO(11L, "2", "1", "QUALIFIED")));
        }

        ArgumentCaptor<PurchaseOrderAbnormal> ticketCaptor = ArgumentCaptor.forClass(PurchaseOrderAbnormal.class);
        verify(abnormalMapper).insert(ticketCaptor.capture());
        assertEquals("QUALITY_ISSUE", ticketCaptor.getValue().getAbnormalType());
        verify(sysNotificationService).notifyAbnormal(20L, "PO1001");
    }

    @Test
    void underShippedReceiptIsPartialNotAbnormal() {
        // 短缺以实际发货量为基准：供应商少发、门店照单全收时不进异常工单，明细记部分收货
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "5", "4"));
        backfillRecordId();

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            service.confirm(1L, confirmVO(itemVO(11L, "4", null, "QUALIFIED")));
        }

        ArgumentCaptor<PurchaseOrderItem> updateCaptor = ArgumentCaptor.forClass(PurchaseOrderItem.class);
        verify(purchaseOrderItemMapper).updateById(updateCaptor.capture());
        assertEquals(StatusEnum.ReceivingStatus.PARTIALLY_RECEIVED.getValue(),
                updateCaptor.getValue().getPickingStatus());
        ArgumentCaptor<ReceivingItem> itemCaptor = ArgumentCaptor.forClass(ReceivingItem.class);
        verify(receivingItemMapper).insert(itemCaptor.capture());
        assertEquals(0, itemCaptor.getValue().getShortageQuantity().signum());
        assertEquals(Constants.ACCEPTANCE_RESULT_NORMAL, itemCaptor.getValue().getResult());
        verify(abnormalMapper, never()).insert(any(PurchaseOrderAbnormal.class));
        verify(sysNotificationService).notifyReceived(20L, "PO1001", "门店");
    }

    @Test
    void qualifiedReceiptInboundsAndNotifiesSupplier() {
        stubOrderAndItems(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue(), orderItem(11L, "5", null));
        backfillRecordId();
        Store store = new Store();
        store.setId(1L);
        store.setStoreName("中心店");
        when(storeMapper.selectById(1L)).thenReturn(store);

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            service.confirm(1L, confirmVO(itemVO(11L, "5", "0", "QUALIFIED")));
        }

        ArgumentCaptor<ReceivingItem> itemCaptor = ArgumentCaptor.forClass(ReceivingItem.class);
        verify(receivingItemMapper).insert(itemCaptor.capture());
        ReceivingItem saved = itemCaptor.getValue();
        // 缺发货量时短缺退回采购数量：应收 5 实收 5，无差异
        assertEquals(0, saved.getShortageQuantity().signum());
        assertEquals(Constants.ACCEPTANCE_RESULT_NORMAL, saved.getResult());
        assertEquals("P100", saved.getProductCode());

        ArgumentCaptor<PurchaseOrderItem> updateCaptor = ArgumentCaptor.forClass(PurchaseOrderItem.class);
        verify(purchaseOrderItemMapper).updateById(updateCaptor.capture());
        assertEquals(StatusEnum.ReceivingStatus.RECEIVED.getValue(), updateCaptor.getValue().getPickingStatus());

        verify(receivingRecordMapper, never()).updateById(any(ReceivingRecord.class));
        verify(abnormalMapper, never()).insert(any(PurchaseOrderAbnormal.class));
        verify(receivingStatusUpdater).update(1L);
        verify(receivingInboundSupport).createFromReceiving(any(ReceivingRecord.class), any(),
                any(PurchaseOrder.class), any());
        verify(supplierManagementService).recalculateSupplierStats(20L);
        verify(sysNotificationService).notifyReceived(20L, "PO1001", "中心店");
    }

    @Test
    void skipsSupplierRecalculationWithoutSupplierId() {
        PurchaseOrder order = shippableOrder(StatusEnum.PurchaseOrderStatus.SHIPPED.getValue());
        order.setSupplierId(null);
        stubShippedOrder(order);
        when(purchaseOrderItemMapper.selectList(any())).thenReturn(List.of(orderItem(11L, "5", null)));
        backfillRecordId();

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stubOperator(stpUtil);
            service.confirm(1L, confirmVO(itemVO(11L, "5", null, "QUALIFIED")));
        }

        verify(supplierManagementService, never()).recalculateSupplierStats(any());
        verify(sysNotificationService, never()).notifyReceived(any(), any(), any());
        verify(receivingInboundSupport).createFromReceiving(any(), any(), any(), any());
    }

    @Test
    void pendingPageUsesConfiguredStoreForBothQueries() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectPendingReceivingCount(1L, "4")).thenReturn(3L);
        PendingReceivingOrderDTO dto = new PendingReceivingOrderDTO();
        dto.setId(1L);
        when(purchaseOrderMapper.selectPendingReceivingPage(1L, "4", 0L, 10)).thenReturn(List.of(dto));

        PageResult<PendingReceivingOrderDTO> result = service.pendingPage(new PageParam(), "4");

        assertEquals(3L, result.getTotal());
        assertEquals(1, result.getRecords().size());
        // 计数与分页都要带上配置的那家门店，否则列出别家单据
        verify(purchaseOrderMapper).selectPendingReceivingCount(1L, "4");
        verify(purchaseOrderMapper).selectPendingReceivingPage(1L, "4", 0L, 10);
    }

    @Test
    void pendingPageSkipsDetailQueryWhenNoOrder() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectPendingReceivingCount(1L, null)).thenReturn(0L);

        assertEquals(0, service.pendingPage(new PageParam(), null).getRecords().size());
        verify(purchaseOrderMapper, never()).selectPendingReceivingPage(any(), any(), any(), any());
    }

    @Test
    void listByOrderReturnsEmptyWithoutOrderId() {
        assertTrue(service.listByOrder(null).isEmpty());
        verify(receivingRecordMapper, never()).selectList(any());
    }

    private void stubShippedOrder(PurchaseOrder order) {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(purchaseOrderMapper.selectByIdForUpdate(1L)).thenReturn(order);
        when(receivingRecordMapper.selectCount(any())).thenReturn(0L);
    }

    private void stubShippedOrder(String status) {
        stubShippedOrder(shippableOrder(status));
    }

    /** 订单与本店明细：明细在 confirm 里只查一次，两处断言共用同一个列表 */
    private void stubOrderAndItems(String status, PurchaseOrderItem... items) {
        stubShippedOrder(status);
        when(purchaseOrderItemMapper.selectList(any())).thenReturn(List.of(items));
    }
}
