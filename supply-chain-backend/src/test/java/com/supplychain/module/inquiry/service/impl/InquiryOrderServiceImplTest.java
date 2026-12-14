package com.supplychain.module.inquiry.service.impl;

import com.supplychain.common.enums.StatusEnum;
import com.supplychain.module.inquiry.entity.InquiryOrder;
import com.supplychain.module.inquiry.mapper.InquiryOrderMapper;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.verify;

/**
 * 关单只覆盖状态列：其余字段留空由 updateById 跳过，误把整行写回会覆盖期间被别处改过的数据。
 *
 * @author supply-chain
 * @since 2026-12-05
 */
@ExtendWith(MockitoExtension.class)
class InquiryOrderServiceImplTest {

    private static final long INQUIRY_ID = 12L;

    @Mock
    private InquiryOrderMapper inquiryOrderMapper;

    @InjectMocks
    private InquiryOrderServiceImpl service;

    @Test
    void closeMustStampOnlyTheClosedStatus() {
        service.closeInquiry(INQUIRY_ID);

        ArgumentCaptor<InquiryOrder> patch = ArgumentCaptor.forClass(InquiryOrder.class);
        verify(inquiryOrderMapper).updateById(patch.capture());
        assertEquals(INQUIRY_ID, patch.getValue().getId().longValue());
        assertEquals(StatusEnum.InquiryStatus.CLOSED.getValue(), patch.getValue().getStatus());
    }
}
