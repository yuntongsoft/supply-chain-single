package com.supplychain.module.purchase.service.impl;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.conditions.Wrapper;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.baomidou.mybatisplus.core.toolkit.LambdaUtils;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.module.product.entity.Product;
import com.supplychain.module.product.mapper.ProductMapper;
import com.supplychain.module.purchase.dto.PurchaseRequestDetailDTO;
import com.supplychain.module.purchase.entity.PurchaseRequest;
import com.supplychain.module.purchase.entity.PurchaseRequestItem;
import com.supplychain.module.purchase.entity.PurchaseRequestReviewLog;
import com.supplychain.module.purchase.mapper.PurchaseRequestItemMapper;
import com.supplychain.module.purchase.mapper.PurchaseRequestMapper;
import com.supplychain.module.purchase.mapper.PurchaseRequestReviewLogMapper;
import com.supplychain.module.purchase.service.ReplenishmentSuggestionService;
import com.supplychain.module.purchase.vo.PurchaseRequestCreateVO;
import com.supplychain.module.purchase.vo.PurchaseRequestQueryVO;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.system.service.SysNotificationService;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyLong;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mockStatic;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 要货单读写链的单元测试：明细的参考进价按 wmsCost:view 下发，
 * 建单快照、撤回与驳回已读都走条件更新，重放不能改坏状态
 */
@ExtendWith(MockitoExtension.class)
class PurchaseRequestServiceImplTest {

    @Mock
    private PurchaseRequestMapper purchaseRequestMapper;
    @Mock
    private PurchaseRequestItemMapper purchaseRequestItemMapper;
    @Mock
    private PurchaseRequestReviewLogMapper reviewLogMapper;
    @Mock
    private ProductMapper productMapper;
    @Mock
    private StoreMapper storeMapper;
    @Mock
    private SysNotificationService sysNotificationService;
    @Mock
    private ReplenishmentSuggestionService replenishmentSuggestionService;
    @Mock
    private SingleStoreSupport singleStoreSupport;

    @InjectMocks
    private PurchaseRequestServiceImpl service;

    /**
     * 单元测试没有 Spring 容器，条件构造器要的列名缓存得自己装，否则一取 lambda 就报找不到实体
     */
    @BeforeAll
    static void installColumnCache() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, PurchaseRequest.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, PurchaseRequestItem.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, PurchaseRequestReviewLog.class));
    }

    private PurchaseRequest pendingRequest(Long id, String status) {
        PurchaseRequest request = new PurchaseRequest();
        request.setId(id);
        request.setRequestNo("PR1001");
        request.setStoreId(1L);
        request.setStatus(status);
        return request;
    }

    private PurchaseRequestItem item(Long productId, String referencePrice) {
        PurchaseRequestItem item = new PurchaseRequestItem();
        item.setId(productId);
        item.setRequestId(10L);
        item.setProductId(productId);
        item.setProductName("土豆");
        item.setUnit("kg");
        item.setQuantity(new BigDecimal("5"));
        item.setReferencePrice(new BigDecimal(referencePrice));
        return item;
    }

    @Test
    void pageHidesReferencePriceWithoutCostPermission() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        Page<PurchaseRequest> page = new Page<>(1, 10);
        page.setRecords(List.of(pendingRequest(10L, StatusEnum.AuditStatus.PENDING_AUDIT.getValue())));
        page.setTotal(1);
        when(purchaseRequestMapper.selectPage(any(), any())).thenReturn(page);
        when(purchaseRequestItemMapper.selectList(any())).thenReturn(List.of(item(100L, "3.50")));
        when(reviewLogMapper.selectList(any())).thenReturn(List.of());

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::isLogin).thenReturn(true);
            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(false);

            PurchaseRequestDetailDTO dto = service.page(new PageParam(), new PurchaseRequestQueryVO()).getRecords().get(0);
            assertEquals(1, dto.getItems().size());
            assertNull(dto.getItems().get(0).getReferencePrice());
            assertEquals(new BigDecimal("5"), dto.getItems().get(0).getQuantity());
        }
    }

    @Test
    void pageKeepsReferencePriceWithCostPermission() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        Page<PurchaseRequest> page = new Page<>(1, 10);
        page.setRecords(List.of(pendingRequest(10L, StatusEnum.AuditStatus.PENDING_AUDIT.getValue())));
        page.setTotal(1);
        when(purchaseRequestMapper.selectPage(any(), any())).thenReturn(page);
        when(purchaseRequestItemMapper.selectList(any())).thenReturn(List.of(item(100L, "3.50")));
        when(reviewLogMapper.selectList(any())).thenReturn(List.of());

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::isLogin).thenReturn(true);
            stpUtil.when(() -> StpUtil.hasPermission(CostVisibilityUtil.COST_PERMISSION)).thenReturn(true);

            PurchaseRequestDetailDTO dto = service.page(new PageParam(), new PurchaseRequestQueryVO()).getRecords().get(0);
            assertEquals(new BigDecimal("3.50"), dto.getItems().get(0).getReferencePrice());
        }
    }

    @Test
    void createSnapshotsProductPriceAndNotifies() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        Store store = new Store();
        store.setId(1L);
        store.setStoreName("中心店");
        when(storeMapper.selectById(1L)).thenReturn(store);
        Product product = new Product();
        product.setId(100L);
        product.setProductName("土豆");
        product.setProductCode("P100");
        product.setUnit("kg");
        product.setReferencePrice(new BigDecimal("3.50"));
        when(productMapper.selectBatchIds(List.of(100L))).thenReturn(List.of(product));

        PurchaseRequestCreateVO vo = new PurchaseRequestCreateVO();
        PurchaseRequestCreateVO.ItemVO itemVO = new PurchaseRequestCreateVO.ItemVO();
        itemVO.setProductId(100L);
        itemVO.setQuantity(new BigDecimal("5"));
        vo.setItems(List.of(itemVO));

        service.create(vo);

        ArgumentCaptor<PurchaseRequestItem> captor = ArgumentCaptor.forClass(PurchaseRequestItem.class);
        verify(purchaseRequestItemMapper).insert(captor.capture());
        PurchaseRequestItem saved = captor.getValue();
        assertEquals(new BigDecimal("3.50"), saved.getReferencePrice());
        assertEquals("土豆", saved.getProductName());
        assertEquals("kg", saved.getUnit());
        verify(sysNotificationService).notifyRequestSubmitted(eq("中心店"), anyString(), eq(1));
    }

    @Test
    void createRejectsUnknownProduct() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        Store store = new Store();
        store.setId(1L);
        store.setStoreName("中心店");
        when(storeMapper.selectById(1L)).thenReturn(store);
        when(productMapper.selectBatchIds(List.of(999L))).thenReturn(List.of());

        PurchaseRequestCreateVO vo = new PurchaseRequestCreateVO();
        PurchaseRequestCreateVO.ItemVO itemVO = new PurchaseRequestCreateVO.ItemVO();
        itemVO.setProductId(999L);
        itemVO.setQuantity(new BigDecimal("1"));
        vo.setItems(List.of(itemVO));

        BusinessException error = assertThrows(BusinessException.class, () -> service.create(vo));
        assertEquals("PRODUCT_NOT_FOUND", error.getErrorCode());
        verify(sysNotificationService, never()).notifyRequestSubmitted(anyString(), anyString(), anyInt());
    }

    @Test
    void createRejectsOffShelfProduct() {
        when(singleStoreSupport.currentStoreId()).thenReturn(1L);
        Store store = new Store();
        store.setId(1L);
        store.setStoreName("中心店");
        when(storeMapper.selectById(1L)).thenReturn(store);
        Product product = new Product();
        product.setId(100L);
        product.setStatus(StatusEnum.CommontStatus.DISABLED.getValue());
        when(productMapper.selectBatchIds(List.of(100L))).thenReturn(List.of(product));

        PurchaseRequestCreateVO vo = new PurchaseRequestCreateVO();
        PurchaseRequestCreateVO.ItemVO itemVO = new PurchaseRequestCreateVO.ItemVO();
        itemVO.setProductId(100L);
        itemVO.setQuantity(new BigDecimal("1"));
        vo.setItems(List.of(itemVO));

        BusinessException error = assertThrows(BusinessException.class, () -> service.create(vo));
        assertEquals("PRODUCT_DISABLED", error.getErrorCode());
        verify(purchaseRequestItemMapper, never()).insert(any(PurchaseRequestItem.class));
    }

    @Test
    void withdrawOnlyMovesPendingRequestAndReturnsSuggestions() {
        when(purchaseRequestMapper.selectById(10L))
                .thenReturn(pendingRequest(10L, StatusEnum.AuditStatus.PENDING_AUDIT.getValue()));
        when(purchaseRequestMapper.update(any(), any(Wrapper.class))).thenReturn(1);

        service.withdraw(10L);

        verify(replenishmentSuggestionService).invalidateByRequest(1L, 10L);
    }

    @Test
    void withdrawFailsWhenReviewedConcurrently() {
        when(purchaseRequestMapper.selectById(10L))
                .thenReturn(pendingRequest(10L, StatusEnum.AuditStatus.PENDING_AUDIT.getValue()));
        when(purchaseRequestMapper.update(any(), any(Wrapper.class))).thenReturn(0);

        BusinessException error = assertThrows(BusinessException.class, () -> service.withdraw(10L));
        assertEquals("OPERATION_NOT_ALLOWED", error.getErrorCode());
        verify(replenishmentSuggestionService, never()).invalidateByRequest(anyLong(), anyLong());
    }

    @Test
    void ackRejectedLeavesNonRejectedRequestUntouched() {
        when(purchaseRequestMapper.selectById(10L))
                .thenReturn(pendingRequest(10L, StatusEnum.AuditStatus.PENDING_AUDIT.getValue()));

        service.ackRejected(10L);

        verify(purchaseRequestMapper, never()).update(any(), any(Wrapper.class));
    }

    @Test
    void ackRejectedMarksOnlyFirstRead() {
        when(purchaseRequestMapper.selectById(10L))
                .thenReturn(pendingRequest(10L, StatusEnum.AuditStatus.REJECTED.getValue()));
        // 第二次确认时 reject_ack_time 已非空，条件更新命中 0 行
        when(purchaseRequestMapper.update(any(), any(Wrapper.class))).thenReturn(1, 0);

        service.ackRejected(10L);
        service.ackRejected(10L);
    }
}
