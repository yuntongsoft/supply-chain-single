package com.supplychain.module.purchase.support;

import cn.dev33.satoken.session.SaSession;
import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalDTO;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalStatisticsDTO;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import com.supplychain.module.purchase.mapper.PurchaseOrderAbnormalMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.supplier.entity.SupplierAccount;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.MockedStatic;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.mockStatic;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 异常查询支撑单测：状态列表收口、统计口径与关联采购单缺失时的兜底
 *
 * @author supply-chain
 * @since 2026-12-15
 */
@ExtendWith(MockitoExtension.class)
class AbnormalQuerySupportTest {

    @Mock
    private PurchaseOrderAbnormalMapper abnormalMapper;
    @Mock
    private PurchaseOrderMapper purchaseOrderMapper;

    @InjectMocks
    private AbnormalQuerySupport querySupport;

    /** 展示桶换成状态列表下推后，桶成员必须与枚举一致，否则 App 三段标签漏掉已升级 */
    @Test
    void statusBucketIsResolvedToBucketMembersFromEnum() {
        when(abnormalMapper.pageWithKeyword(any(), any(), any())).thenReturn(emptyPage());

        querySupport.page(new PageParam(), null, 1, null);

        assertEquals(List.of(StatusEnum.AbnormalStatus.PROCESSING.getCode(),
                StatusEnum.AbnormalStatus.ESCALATED.getCode()), captureStatuses());
    }

    /** 管理后台的状态下拉是原始状态，不能被当成展示桶 */
    @Test
    void rawStatusIsUsedWhenBucketIsAbsent() {
        when(abnormalMapper.pageWithKeyword(any(), any(), any())).thenReturn(emptyPage());

        querySupport.page(new PageParam(), 4, null, null);

        assertEquals(List.of("4"), captureStatuses());
    }

    /** 两个状态入参都为空时不下推状态条件，返回全量 */
    @Test
    void noStatusFilterMeansEmptyList() {
        when(abnormalMapper.pageWithKeyword(any(), any(), any())).thenReturn(emptyPage());

        PageResult<PurchaseOrderAbnormalDTO> result = querySupport.page(new PageParam(), null, null, null);

        assertEquals(List.of(), captureStatuses());
        assertEquals(0L, result.getTotal());
    }

    /** 统计按原始状态返回，各状态之和即总数 */
    @Test
    void statisticsSumsRawStatusCounts() {
        when(abnormalMapper.countGroupByStatus(null)).thenReturn(List.of(
                Map.of("abnormalStatus", "0", "total", 3L),
                Map.of("abnormalStatus", "1", "total", 2L),
                Map.of("abnormalStatus", "4", "total", 1L)
        ));
        when(abnormalMapper.countCreatedSince(any(LocalDateTime.class), isNull())).thenReturn(2L);

        PurchaseOrderAbnormalStatisticsDTO statistics = querySupport.getStatistics();

        assertEquals(6L, statistics.getTotal());
        assertEquals(3L, statistics.getPending());
        assertEquals(2L, statistics.getProcessing());
        assertEquals(1L, statistics.getEscalated());
        assertEquals(0L, statistics.getClosed());
        assertEquals(2L, statistics.getTodayNew());
    }

    /** 供应商统计把范围下推到 SQL，不再把异常全量读进内存分组 */
    @Test
    void supplierStatisticsScopesCountQueryToSupplier() {
        SupplierAccount account = new SupplierAccount();
        account.setSupplierId(30L);
        SaSession session = mock(SaSession.class);
        when(session.get("account")).thenReturn(account);

        try (MockedStatic<StpUtil> stpUtil = mockStatic(StpUtil.class)) {
            stpUtil.when(StpUtil::getTokenSession).thenReturn(session);
            when(abnormalMapper.countGroupByStatus(30L)).thenReturn(List.of());
            when(abnormalMapper.countCreatedSince(any(LocalDateTime.class), eq(30L))).thenReturn(0L);

            assertEquals(0L, querySupport.getSupplierStatistics().getTotal());
        }
    }

    /** 证据关联的采购单可能已删除，详情不能因为取不到订单就空指针 */
    @Test
    void detailWithoutOrderStillConverts() {
        PurchaseOrderAbnormal abnormal = new PurchaseOrderAbnormal();
        abnormal.setId(50L);
        abnormal.setAbnormalStatus(StatusEnum.AbnormalStatus.PENDING.getCode());
        when(abnormalMapper.selectById(50L)).thenReturn(abnormal);

        PurchaseOrderAbnormalDTO dto = querySupport.getById(50L);

        assertEquals(50L, dto.getId());
        assertEquals("", dto.getOrderNo());
    }

    @Test
    void missingAbnormalThrows() {
        when(abnormalMapper.selectById(7L)).thenReturn(null);

        BusinessException error = assertThrows(BusinessException.class, () -> querySupport.getById(7L));
        assertEquals("ABNORMAL_NOT_FOUND", error.getErrorCode());
    }

    private List<String> captureStatuses() {
        ArgumentCaptor<List<String>> captor = ArgumentCaptor.forClass(List.class);
        verify(abnormalMapper).pageWithKeyword(any(), captor.capture(), isNull());
        return captor.getValue();
    }

    private Page<PurchaseOrderAbnormal> emptyPage() {
        Page<PurchaseOrderAbnormal> page = new Page<>(1, 10);
        page.setRecords(List.of());
        page.setTotal(0);
        return page;
    }
}
