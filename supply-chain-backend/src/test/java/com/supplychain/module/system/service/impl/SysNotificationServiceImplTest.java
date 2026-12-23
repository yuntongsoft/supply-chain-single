package com.supplychain.module.system.service.impl;

import com.baomidou.mybatisplus.core.MybatisConfiguration;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.core.metadata.TableInfoHelper;
import com.baomidou.mybatisplus.core.toolkit.LambdaUtils;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.common.constant.Constants;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.enums.ReceiverTypeEnum;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.supplier.entity.SupplierAccount;
import com.supplychain.module.supplier.mapper.SupplierAccountMapper;
import com.supplychain.module.supplier.mapper.SupplierMapper;
import com.supplychain.module.system.entity.SysNoticeConfig;
import com.supplychain.module.system.entity.SysNotification;
import com.supplychain.module.system.entity.SysUser;
import com.supplychain.module.system.mapper.SysNotificationMapper;
import com.supplychain.module.system.mapper.SysNoticeConfigMapper;
import com.supplychain.module.system.mapper.SysUserMapper;
import com.supplychain.module.system.vo.AdminSendNoticeVO;
import org.apache.ibatis.builder.MapperBuilderAssistant;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.isNull;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

/**
 * 消息一切读写都以「收件人」为边界：角标与列表同一谓词、已读只动自己那条、偏好缺省算开启。
 * 角标一旦与列表脱钩，员工按数字点进去对不上条数，就再不会信首页的任何计数。
 *
 * @author LiuShengDong
 * @since 2026-12-08
 */
@ExtendWith(MockitoExtension.class)
class SysNotificationServiceImplTest {

    private static final Long RECEIVER_ID = 7L;
    private static final String STORE = ReceiverTypeEnum.STORE.getCode();

    @Mock
    private SysNotificationMapper sysNotificationMapper;

    @Mock
    private SysNoticeConfigMapper sysNoticeConfigMapper;

    @Mock
    private SysUserMapper sysUserMapper;

    @Mock
    private SupplierAccountMapper supplierAccountMapper;

    @Mock
    private SupplierMapper supplierMapper;

    private SysNotificationServiceImpl service;

    /**
     * 脱离 MyBatis-Plus 容器时 lambda 列缓存不会装填，
     * 解析 is_read 这类列名会直接抛「can not find lambda cache」
     */
    @BeforeAll
    static void installColumnCache() {
        MapperBuilderAssistant assistant = new MapperBuilderAssistant(new MybatisConfiguration(), "");
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, SysNotification.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, SysNoticeConfig.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, SysUser.class));
        LambdaUtils.installCache(TableInfoHelper.initTableInfo(assistant, SupplierAccount.class));
    }

    @BeforeEach
    void setUp() {
        service = new SysNotificationServiceImpl(sysNotificationMapper, sysNoticeConfigMapper,
                sysUserMapper, supplierAccountMapper, supplierMapper);
    }

    /**
     * 角标数就是列表里的未读条数：两侧都要带接收人、接收者类型与未读标记三个条件，
     * 少掉 is_read 会把已读历史一并算进角标。
     */
    @Test
    void unreadCountSharesThePredicateWithTheUnreadList() {
        when(sysNotificationMapper.selectCount(any())).thenReturn(3L);
        assertEquals(3L, service.countUnread(STORE, RECEIVER_ID));

        LambdaQueryWrapper<SysNotification> counted = captureCountWrapper();
        String countSql = counted.getSqlSegment();
        List<Object> countParams = List.copyOf(counted.getParamNameValuePairs().values());
        assertTrue(countParams.contains(Constants.UNREAD), "计数没带未读标记: " + countSql);

        when(sysNotificationMapper.selectPage(any(), any())).thenReturn(new Page<SysNotification>());
        service.page(new PageParam(), STORE, RECEIVER_ID, null, Constants.UNREAD, null);
        LambdaQueryWrapper<SysNotification> listed = captureListWrapper();
        String listSql = listed.getSqlSegment();

        for (String column : List.of("receiver_type", "receiver_id", "is_read")) {
            assertTrue(countSql.contains(column), "计数缺少 " + column + ": " + countSql);
            assertTrue(listSql.contains(column), "列表缺少 " + column + ": " + listSql);
        }
        assertTrue(listed.getParamNameValuePairs().values().contains(Constants.UNREAD),
                "列表没按未读筛: " + listSql);
    }

    /**
     * 单条已读必须把收件人写进 WHERE：消息行按人拆开，只按主键更新等于谁都能替别人清未读
     */
    @Test
    void markReadOnlyUpdatesThisReceiverUnreadRow() {
        service.markRead(21L, STORE, RECEIVER_ID);
        LambdaUpdateWrapper<SysNotification> wrapper = captureUpdateWrapper();

        String where = wrapper.getSqlSegment();
        for (String column : List.of("id", "receiver_type", "receiver_id", "is_read")) {
            assertTrue(where.contains(column), "已读条件缺少 " + column + ": " + where);
        }
        List<Object> params = List.copyOf(wrapper.getParamNameValuePairs().values());
        assertTrue(params.contains(21L), "已读条件没有按消息主键: " + params);
        assertTrue(params.contains(RECEIVER_ID), "已读条件没有按收件人: " + params);
        assertTrue(params.contains(Constants.UNREAD), "已读条件没有限定未读: " + params);
        assertTrue(wrapper.getSqlSet().contains("is_read="), "已读没有改写 is_read: " + wrapper.getSqlSet());
    }

    /**
     * 全部已读同样按人收口，返回受影响行数供前端刷新角标
     */
    @Test
    void markAllReadIsScopedToTheReceiver() {
        when(sysNotificationMapper.update(isNull(), any())).thenReturn(4);
        assertEquals(4, service.markAllRead(STORE, RECEIVER_ID, null, null));

        LambdaUpdateWrapper<SysNotification> wrapper = captureUpdateWrapper();
        String where = wrapper.getSqlSegment();
        for (String column : List.of("is_read", "receiver_type", "receiver_id")) {
            assertTrue(where.contains(column), "批量已读缺少 " + column + ": " + where);
        }
        assertTrue(wrapper.getParamNameValuePairs().values().contains(STORE),
                "批量已读没带接收者类型: " + wrapper.getParamNameValuePairs());
    }

    /**
     * 拿不到收件人时不能退化成全表已读
     */
    @Test
    void markAllReadWithoutReceiverDoesNothing() {
        assertEquals(0, service.markAllRead(STORE, null, null, null));
        verifyNoInteractions(sysNotificationMapper);
    }

    /**
     * 偏好列只有显式 '1' 才是关闭：历史行与账号不存在都必须按开启处理，
     * 否则升级后没人动过开关的用户会静默收不到消息
     */
    @Test
    void notificationPreferenceTreatsOnlyExplicitValueAsOff() {
        assertEquals(StatusEnum.CommontStatus.ENABLED.getValue(),
                service.notificationEnabled(STORE, RECEIVER_ID));

        SysUser off = new SysUser();
        off.setId(RECEIVER_ID);
        off.setNotificationEnabled(StatusEnum.CommontStatus.DISABLED.getValue());
        when(sysUserMapper.selectById(RECEIVER_ID)).thenReturn(off);
        assertEquals(StatusEnum.CommontStatus.DISABLED.getValue(),
                service.notificationEnabled(STORE, RECEIVER_ID));

        SupplierAccount supplierOff = new SupplierAccount();
        supplierOff.setId(RECEIVER_ID);
        supplierOff.setNotificationEnabled(StatusEnum.CommontStatus.DISABLED.getValue());
        when(supplierAccountMapper.selectById(RECEIVER_ID)).thenReturn(supplierOff);
        assertEquals(StatusEnum.CommontStatus.DISABLED.getValue(),
                service.notificationEnabled(ReceiverTypeEnum.SUPPLIER.getCode(), RECEIVER_ID));
    }

    /**
     * 写回偏好要把空值归一成开启，库里不能同时留下 null 与 '0' 两种「开」
     */
    @Test
    void updatePreferenceNormalizesBlankToEnabled() {
        service.updateNotificationEnabled(STORE, RECEIVER_ID, null);

        ArgumentCaptor<SysUser> captor = ArgumentCaptor.forClass(SysUser.class);
        verify(sysUserMapper).updateById(captor.capture());
        assertEquals(StatusEnum.CommontStatus.ENABLED.getValue(), captor.getValue().getNotificationEnabled());
    }

    /**
     * 指定接收者却没选人时直接报错，不能静默发出一条谁都收不到的消息
     */
    @Test
    void sendNoticeWithoutReceiversIsRejected() {
        SysNoticeConfig config = new SysNoticeConfig();
        config.setNoticeCode("SYSTEM");
        config.setNoticeType("system");
        config.setStatus(StatusEnum.CommontStatus.ENABLED.getValue());
        config.setSysEnabled(StatusEnum.CommontStatus.ENABLED.getValue());
        when(sysNoticeConfigMapper.selectOne(any())).thenReturn(config);

        AdminSendNoticeVO vo = new AdminSendNoticeVO();
        vo.setNotifyCode("SYSTEM");
        vo.setTitle("系统维护");
        vo.setContent("明早 6 点升级");
        vo.setReceiverType(STORE);

        BusinessException error = assertThrows(BusinessException.class, () -> service.sendNotice(vo));
        assertEquals("RECEIVER_REQUIRED", error.getErrorCode());
        verifyNoInteractions(sysNotificationMapper);
    }

    @SuppressWarnings("unchecked")
    private LambdaUpdateWrapper<SysNotification> captureUpdateWrapper() {
        ArgumentCaptor<LambdaUpdateWrapper<SysNotification>> captor =
                ArgumentCaptor.forClass(LambdaUpdateWrapper.class);
        verify(sysNotificationMapper).update(isNull(), captor.capture());
        return captor.getValue();
    }

    @SuppressWarnings("unchecked")
    private LambdaQueryWrapper<SysNotification> captureCountWrapper() {
        ArgumentCaptor<LambdaQueryWrapper<SysNotification>> captor = ArgumentCaptor.forClass(LambdaQueryWrapper.class);
        verify(sysNotificationMapper).selectCount(captor.capture());
        return captor.getValue();
    }

    @SuppressWarnings("unchecked")
    private LambdaQueryWrapper<SysNotification> captureListWrapper() {
        ArgumentCaptor<LambdaQueryWrapper<SysNotification>> captor = ArgumentCaptor.forClass(LambdaQueryWrapper.class);
        verify(sysNotificationMapper).selectPage(any(), captor.capture());
        return captor.getValue();
    }
}
