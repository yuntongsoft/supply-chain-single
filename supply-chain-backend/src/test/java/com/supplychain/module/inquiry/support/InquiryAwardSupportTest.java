package com.supplychain.module.inquiry.support;

import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.baomidou.mybatisplus.core.toolkit.LambdaUtils;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.inquiry.entity.InquiryOrder;
import com.supplychain.module.inquiry.entity.Quote;
import com.supplychain.module.inquiry.entity.QuoteItem;
import com.supplychain.module.inquiry.mapper.InquiryOrderMapper;
import com.supplychain.module.inquiry.mapper.QuoteItemMapper;
import com.supplychain.module.inquiry.mapper.QuoteMapper;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.supplier.service.SupplierManagementService;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * 定标与取消中标的业务边界：命中之后要回算供应商履约指标；
 * 明细没命中或已生成采购单时必须拦在本层，不能留下半截状态。
 *
 * @author supply-chain
 * @since 2026-12-05
 */
@ExtendWith(MockitoExtension.class)
class InquiryAwardSupportTest {

    private static final long QUOTE_ID = 3L;
    private static final long INQUIRY_ID = 12L;
    private static final long PRODUCT_ID = 20L;
    private static final long SUPPLIER_ID = 7L;

    @Mock
    private QuoteMapper quoteMapper;
    @Mock
    private QuoteItemMapper quoteItemMapper;
    @Mock
    private InquiryOrderMapper inquiryOrderMapper;
    @Mock
    private PurchaseOrderMapper purchaseOrderMapper;
    @Mock
    private SupplierManagementService supplierManagementService;

    @InjectMocks
    private InquiryAwardSupport support;

    @BeforeAll
    static void installColumnCache() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        for (Class<?> entity : List.of(Quote.class, QuoteItem.class, InquiryOrder.class, PurchaseOrder.class)) {
            LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, entity));
        }
    }

    @Test
    void awardMustMarkItemWonAndRecalculateSupplierStats() {
        givenAwardable(0L);
        when(quoteItemMapper.update(isNull(), any())).thenReturn(1);
        when(quoteMapper.selectList(any())).thenReturn(List.of());
        when(quoteItemMapper.selectList(any())).thenReturn(List.of(wonItem()));

        support.selectQuote(QUOTE_ID, PRODUCT_ID, 100);

        verify(quoteItemMapper).update(isNull(), any());
        verify(supplierManagementService).recalculateSupplierStats(SUPPLIER_ID);
    }

    @Test
    void awardMustFailWhenTheQuoteItemWasNotUpdated() {
        givenAwardable(0L);
        when(quoteItemMapper.update(isNull(), any())).thenReturn(0);

        BusinessException error = assertThrows(BusinessException.class,
                () -> support.selectQuote(QUOTE_ID, PRODUCT_ID, 100));

        assertEquals("QUOTE_ITEM_NOT_FOUND", error.getErrorCode());
        verify(supplierManagementService, never()).recalculateSupplierStats(any());
    }

    @Test
    void awardMustRefuseWhenTheInquiryAlreadyProducedAPurchaseOrder() {
        givenAwardable(1L);

        BusinessException error = assertThrows(BusinessException.class,
                () -> support.selectQuote(QUOTE_ID, PRODUCT_ID, 100));

        assertEquals("OPERATION_NOT_ALLOWED", error.getErrorCode());
        verify(quoteItemMapper, never()).update(any(), any());
    }

    @Test
    void cancelMustResetItemAndRecalculateSupplierStats() {
        givenAwardable(0L);
        when(quoteItemMapper.update(isNull(), any())).thenReturn(1);
        when(quoteItemMapper.selectList(any())).thenReturn(List.of(wonItem()));

        support.cancelQuoteSelection(QUOTE_ID, PRODUCT_ID);

        verify(quoteItemMapper).update(isNull(), any());
        verify(supplierManagementService).recalculateSupplierStats(SUPPLIER_ID);
    }

    @Test
    void cancelMustRefuseWhenTheInquiryAlreadyProducedAPurchaseOrder() {
        givenAwardable(1L);

        BusinessException error = assertThrows(BusinessException.class,
                () -> support.cancelQuoteSelection(QUOTE_ID, PRODUCT_ID));

        assertEquals("OPERATION_NOT_ALLOWED", error.getErrorCode());
        verify(quoteItemMapper, never()).update(any(), any());
    }

    private QuoteItem wonItem() {
        QuoteItem item = new QuoteItem();
        item.setQuoteId(QUOTE_ID);
        item.setProductId(PRODUCT_ID);
        item.setStatus(StatusEnum.QuoteStatus.WON.getValue());
        return item;
    }

    private void givenAwardable(long purchaseOrderCount) {
        Quote quote = new Quote();
        quote.setId(QUOTE_ID);
        quote.setInquiryId(INQUIRY_ID);
        quote.setSupplierId(SUPPLIER_ID);
        quote.setStatus(StatusEnum.QuoteStatus.QUOTED.getValue());
        when(quoteMapper.selectById(QUOTE_ID)).thenReturn(quote);

        InquiryOrder inquiry = new InquiryOrder();
        inquiry.setId(INQUIRY_ID);
        inquiry.setStatus(StatusEnum.InquiryStatus.EVALUATING.getValue());
        when(inquiryOrderMapper.selectOne(any())).thenReturn(inquiry);
        when(purchaseOrderMapper.selectCount(any())).thenReturn(purchaseOrderCount);
    }
}
