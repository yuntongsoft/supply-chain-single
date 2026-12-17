package com.supplychain.module.purchase.support;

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
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.transaction.support.TransactionTemplate;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mockStatic;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

/**
 * 管理员标记异常主链的单元测试
 */
@ExtendWith(MockitoExtension.class)
class AbnormalSubmitSupportTest {

    private static final long OPERATOR_ID = 7L;
    private static final String OPERATOR_NAME = "admin";

    @Mock
    private PurchaseOrderAbnormalMapper abnormalMapper;
    @Mock
    private PurchaseOrderMapper purchaseOrderMapper;
    @Mock
    private PurchaseOrderItemMapper purchaseOrderItemMapper;
    @Mock
    private ReceivingRecordMapper receivingRecordMapper;
    @Mock
    private StoreMapper storeMapper;
    @Mock
    private SupplierManagementService supplierManagementService;
    @Mock
    private SysNotificationService sysNotificationService;
    @Mock
    private TransactionTemplate transactionTemplate;
    @Mock
    private PurchaseOrderReceivingStatusUpdater receivingStatusUpdater;
    @Mock
    private SingleStoreSupport singleStoreSupport;

    @Test
    void adminMarkAbnormalShouldCreateReceivingRecordAndNotify() {
        AbnormalSubmitSupport support = newSupport();

        PurchaseOrder order = new PurchaseOrder();
        order.setId(500L);
        order.setSupplierId(30L);
        order.setOrderNo("PO-1");
        order.setStatus(StatusEnum.PurchaseOrderStatus.PENDING_DELIVERY.getValue());

        Store store = new Store();
        store.setId(1L);
        store.setStoreName("门店A");

        AbnormalSubmitVO vo = new AbnormalSubmitVO();
        vo.setAbnormalType("QUANTITY");
        vo.setDescription("少件");

        when(purchaseOrderMapper.selectByIdForUpdate(500L)).thenReturn(order);
        when(abnormalMapper.selectCount(any())).thenReturn(0L);
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(storeMapper.selectById(1L)).thenReturn(store);
        when(receivingRecordMapper.selectOne(any())).thenReturn(null);

        runAsOperator(() -> support.adminMarkAbnormal(500L, vo));

        ArgumentCaptor<PurchaseOrderAbnormal> abnormalCaptor =
                ArgumentCaptor.forClass(PurchaseOrderAbnormal.class);
        verify(abnormalMapper).insert(abnormalCaptor.capture());
        PurchaseOrderAbnormal abnormal = abnormalCaptor.getValue();
        assertEquals(500L, abnormal.getOrderId());
        assertEquals("QUANTITY", abnormal.getAbnormalType());
        assertEquals("[管理员标记] 少件", abnormal.getDescription());
        assertEquals(StatusEnum.AbnormalStatus.PENDING.getCode(), abnormal.getAbnormalStatus());
        assertEquals(OPERATOR_ID, abnormal.getOperatorId());
        assertEquals(OPERATOR_NAME, abnormal.getOperatorName());

        ArgumentCaptor<ReceivingRecord> recordCaptor = ArgumentCaptor.forClass(ReceivingRecord.class);
        verify(receivingRecordMapper).insert(recordCaptor.capture());
        ReceivingRecord record = recordCaptor.getValue();
        assertEquals(1L, record.getStoreId());
        assertEquals("门店A", record.getStoreName());
        assertEquals(StatusEnum.ReceivingStatus.EXCEPTION.getValue(), record.getStatus());
        assertEquals(1, record.getAbnormalPlaceholder());
        assertEquals("[管理员标记] 少件", record.getRemark());
        assertEquals(OPERATOR_ID, record.getOperatorId());

        ArgumentCaptor<PurchaseOrderItem> itemCaptor = ArgumentCaptor.forClass(PurchaseOrderItem.class);
        verify(purchaseOrderItemMapper).update(itemCaptor.capture(), any());
        assertEquals(StatusEnum.ReceivingStatus.EXCEPTION.getValue(), itemCaptor.getValue().getPickingStatus());

        verify(receivingStatusUpdater).update(500L);
        verify(sysNotificationService).notifyAbnormalMarkedByAdmin(30L, "PO-1");
        verify(supplierManagementService).recalculateSupplierStats(30L);
    }

    @Test
    void adminMarkAbnormalShouldRejectDuplicatePendingAbnormal() {
        AbnormalSubmitSupport support = newSupport();

        PurchaseOrder order = new PurchaseOrder();
        order.setId(500L);
        order.setStatus(StatusEnum.PurchaseOrderStatus.PENDING_DELIVERY.getValue());

        AbnormalSubmitVO vo = new AbnormalSubmitVO();
        vo.setAbnormalType("QUANTITY");
        vo.setDescription("少件");

        when(purchaseOrderMapper.selectByIdForUpdate(500L)).thenReturn(order);
        when(abnormalMapper.selectCount(any())).thenReturn(1L);

        BusinessException exception = assertThrows(BusinessException.class,
                () -> support.adminMarkAbnormal(500L, vo));
        assertEquals("DUPLICATE_ABNORMAL", exception.getErrorCode());
        verifyNoInteractions(receivingRecordMapper, sysNotificationService, supplierManagementService);
    }

    @Test
    void adminMarkAbnormalShouldCapturePreAbnormalStage() {
        AbnormalSubmitSupport support = newSupport();

        PurchaseOrder order = new PurchaseOrder();
        order.setId(500L);
        order.setSupplierId(30L);
        order.setOrderNo("PO-1");
        order.setStatus(StatusEnum.PurchaseOrderStatus.PICKING.getValue());

        Store store = new Store();
        store.setId(1L);
        store.setStoreName("门店A");

        AbnormalSubmitVO vo = new AbnormalSubmitVO();
        vo.setAbnormalType("QUANTITY");
        vo.setDescription("少件");

        when(purchaseOrderMapper.selectByIdForUpdate(500L)).thenReturn(order);
        when(abnormalMapper.selectCount(any())).thenReturn(0L);
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        when(storeMapper.selectById(1L)).thenReturn(store);
        when(receivingRecordMapper.selectOne(any())).thenReturn(null);

        runAsOperator(() -> support.adminMarkAbnormal(500L, vo));

        ArgumentCaptor<PurchaseOrder> orderCaptor = ArgumentCaptor.forClass(PurchaseOrder.class);
        verify(purchaseOrderMapper).updateById(orderCaptor.capture());
        assertEquals(StatusEnum.PurchaseOrderStatus.PICKING.getValue(),
                orderCaptor.getValue().getPreAbnormalStatus(),
                "首次上报异常时记录异常前阶段");
        verify(receivingStatusUpdater).update(500L);
    }

    @Test
    void adminMarkAbnormalShouldRejectCompletedOrder() {
        AbnormalSubmitSupport support = newSupport();

        PurchaseOrder order = new PurchaseOrder();
        order.setId(500L);
        order.setStatus(StatusEnum.PurchaseOrderStatus.RECEIVED.getValue());

        AbnormalSubmitVO vo = new AbnormalSubmitVO();
        vo.setAbnormalType("QUANTITY");
        vo.setDescription("少件");

        when(purchaseOrderMapper.selectByIdForUpdate(500L)).thenReturn(order);

        BusinessException exception = assertThrows(BusinessException.class,
                () -> support.adminMarkAbnormal(500L, vo));
        assertEquals("INVALID_STATUS", exception.getErrorCode());
        verifyNoInteractions(abnormalMapper);
    }

    /**
     * 待审核／驳回／作废的采购单不进履约，标记异常会把它们推成异常履约态并生成收货记录，
     * 直接采购占用的需求数量也就退不回去了
     */
    @Test
    void adminMarkAbnormalShouldRejectInactiveOrder() {
        AbnormalSubmitSupport support = newSupport();

        for (String status : StatusEnum.PurchaseOrderStatus.INACTIVE_VALUES) {
            PurchaseOrder order = new PurchaseOrder();
            order.setId(500L);
            order.setStatus(status);

            AbnormalSubmitVO vo = new AbnormalSubmitVO();
            vo.setAbnormalType("QUANTITY");
            vo.setDescription("少件");

            when(purchaseOrderMapper.selectByIdForUpdate(500L)).thenReturn(order);

            BusinessException exception = assertThrows(BusinessException.class,
                    () -> support.adminMarkAbnormal(500L, vo), status + " 状态不应允许标记异常");
            assertEquals("INVALID_STATUS", exception.getErrorCode());
        }
        verifyNoInteractions(abnormalMapper, receivingRecordMapper, sysNotificationService);
    }

    private AbnormalSubmitSupport newSupport() {
        return new AbnormalSubmitSupport(abnormalMapper, purchaseOrderMapper, purchaseOrderItemMapper,
                receivingRecordMapper, storeMapper, supplierManagementService, sysNotificationService,
                transactionTemplate, receivingStatusUpdater, singleStoreSupport);
    }

    private void runAsOperator(Runnable action) {
        try (MockedStatic<LoginUserUtil> loginUser = mockStatic(LoginUserUtil.class)) {
            loginUser.when(LoginUserUtil::getOperatorId).thenReturn(OPERATOR_ID);
            loginUser.when(LoginUserUtil::getOperatorName).thenReturn(OPERATOR_NAME);
            action.run();
        }
    }
}
