package com.supplychain.module.purchase.service.impl;

import cn.dev33.satoken.stp.StpUtil;
import cn.hutool.core.util.StrUtil;
import cn.hutool.json.JSONArray;
import cn.hutool.json.JSONUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.util.LoginUserUtil;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalDTO;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalStatisticsDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import com.supplychain.module.purchase.mapper.PurchaseOrderAbnormalMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.purchase.service.PurchaseOrderAbnormalService;
import com.supplychain.module.purchase.support.AbnormalHandleSupport;
import com.supplychain.module.purchase.support.AbnormalQuerySupport;
import com.supplychain.module.purchase.support.AbnormalSchedulerSupport;
import com.supplychain.module.purchase.support.AbnormalSubmitSupport;
import com.supplychain.module.purchase.vo.AbnormalSubmitVO;
import com.supplychain.module.purchase.vo.AdminAbnormalHandleVO;
import com.supplychain.module.purchase.vo.SupplierAbnormalResponseVO;
import com.supplychain.module.supplier.entity.SupplierAccount;
import com.supplychain.module.system.service.SysNotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Objects;

/**
 * 采购单异常 Service 实现
 *
 * @author LiuShengDong
 * @since 2026-06-22
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PurchaseOrderAbnormalServiceImpl implements PurchaseOrderAbnormalService {

    /**
     * 采购单异常 Mapper
     */
    private final PurchaseOrderAbnormalMapper abnormalMapper;
    /**
     * 采购单 Mapper
     */
    private final PurchaseOrderMapper purchaseOrderMapper;
    /**
     * 系统通知服务，异常响应后通知门店
     */
    private final SysNotificationService sysNotificationService;
    /**
     * 异常提交支撑，门店提报与管理员标记异常
     */
    private final AbnormalSubmitSupport abnormalSubmitSupport;
    /**
     * 异常处理支撑，管理员按处理方式办结异常
     */
    private final AbnormalHandleSupport abnormalHandleSupport;
    /**
     * 异常查询支撑，异常分页、详情与统计
     */
    private final AbnormalQuerySupport abnormalQuerySupport;
    /**
     * 异常定时任务支撑，逾期检测与异常升级
     */
    private final AbnormalSchedulerSupport abnormalSchedulerSupport;

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void submitAbnormal(Long orderId, AbnormalSubmitVO vo) {
        abnormalSubmitSupport.submitAbnormal(orderId, vo);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void adminMarkAbnormal(Long orderId, AbnormalSubmitVO vo) {
        abnormalSubmitSupport.adminMarkAbnormal(orderId, vo);
    }

    /**
     * 供应商响应异常：仅待处理或已升级的异常可响应，响应后状态置为处理中并记录响应内容与时间
     *
     * @param abnormalId 异常记录 ID
     * @param vo         供应商响应内容
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void supplierRespond(Long abnormalId, SupplierAbnormalResponseVO vo) {
        log.info("[供应商响应异常] 异常ID: {}", abnormalId);

        PurchaseOrderAbnormal abnormal = abnormalMapper.selectById(abnormalId);
        if (abnormal == null) {
            throw new BusinessException("ABNORMAL_NOT_FOUND", "异常记录不存在");
        }

        PurchaseOrder order = purchaseOrderMapper.selectById(abnormal.getOrderId());
        if (order == null) {
            throw new BusinessException("ORDER_NOT_FOUND", "采购单不存在");
        }
        // 供应商只能响应本单异常，避免遍历 ID 操作他人异常；员工账号代响应不受此限制
        Object sessionAccount = StpUtil.getTokenSession().get("account");
        if (LoginUserUtil.isSupplierAccount() && sessionAccount instanceof SupplierAccount supplierAccount) {
            if (!Objects.equals(order.getSupplierId(), supplierAccount.getSupplierId())) {
                // 不区分「不存在」与「无权限」，避免暴露异常归属
                throw new BusinessException("ABNORMAL_NOT_FOUND", "异常记录不存在");
            }
        } else if (!LoginUserUtil.isStaffAccount()) {
            // 既不是供应商也不是员工：凭证不认识，不放行
            throw new BusinessException("FORBIDDEN", "无权操作该异常");
        }

        // 已升级仍允许供应商响应，升级只代表超时提醒，不关闭响应入口
        String abnormalStatus = abnormal.getAbnormalStatus();
        boolean respondable = StatusEnum.AbnormalStatus.PENDING.getCode().equals(abnormalStatus)
                || StatusEnum.AbnormalStatus.ESCALATED.getCode().equals(abnormalStatus);
        if (!respondable) {
            throw new BusinessException("INVALID_STATUS", "异常状态不正确，无法响应");
        }

        abnormal.setAbnormalStatus(StatusEnum.AbnormalStatus.PROCESSING.getCode());
        abnormal.setSupplierResponse(vo.getResponse());
        abnormal.setSupplierResponseTime(LocalDateTime.now());
        abnormalMapper.updateById(abnormal);

        sysNotificationService.notifyAbnormalResponded(order.getOrderNo());
        log.info("[供应商响应异常] 完成");
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void adminHandleAbnormal(Long abnormalId, AdminAbnormalHandleVO vo) {
        abnormalHandleSupport.adminHandleAbnormal(abnormalId, vo);
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void closeAbnormal(Long abnormalId, String reason) {
        abnormalHandleSupport.closeAbnormal(abnormalId, reason);
    }

    @Override
    public PageResult<PurchaseOrderAbnormalDTO> page(PageParam param, Integer abnormalStatus,
                                                    Integer statusBucket, String keyword) {
        return abnormalQuerySupport.page(param, abnormalStatus, statusBucket, keyword);
    }

    @Override
    public PageResult<PurchaseOrderAbnormalDTO> pageBySupplier(PageParam param, Integer statusBucket, String keyword) {
        return abnormalQuerySupport.pageBySupplier(param, statusBucket, keyword);
    }

    @Override
    public PurchaseOrderAbnormalDTO getById(Long id) {
        return abnormalQuerySupport.getById(id);
    }

    @Override
    public List<PurchaseOrderAbnormalDTO> getByOrderId(Long orderId) {
        return abnormalQuerySupport.getByOrderId(orderId);
    }

    @Override
    public PurchaseOrderAbnormalDTO getSupplierDetail(Long id) {
        return abnormalQuerySupport.getSupplierDetail(id);
    }

    @Override
    public List<PurchaseOrderAbnormalDTO> getSupplierByOrderId(Long orderId) {
        return abnormalQuerySupport.getSupplierByOrderId(orderId);
    }

    /**
     * 当前供应商是否可查看该异常证据文件：限定在本供应商采购单下的异常证据，
     * 避免按文件 ID 枚举他人证据。员工侧的证据预览走文件模块接口，由菜单权限控制
     */
    @Override
    public boolean canAccessEvidence(Long fileId) {
        if (fileId == null) {
            return false;
        }
        Object account = StpUtil.getTokenSession().get("account");
        if (!(account instanceof SupplierAccount supplierAccount) || supplierAccount.getSupplierId() == null) {
            return false;
        }

        String target = String.valueOf(fileId);
        List<PurchaseOrderAbnormal> abnormals = abnormalMapper.selectList(
                new LambdaQueryWrapper<PurchaseOrderAbnormal>()
                        .select(PurchaseOrderAbnormal::getEvidenceImages, PurchaseOrderAbnormal::getEvidenceFiles)
                        .apply("order_id IN (SELECT id FROM purchase_order WHERE supplier_id = {0} AND deleted = 0)",
                                supplierAccount.getSupplierId())
                        .and(w -> w.like(PurchaseOrderAbnormal::getEvidenceImages, target)
                                .or().like(PurchaseOrderAbnormal::getEvidenceFiles, target)));
        return abnormals.stream().anyMatch(abnormal ->
                containsFileId(abnormal.getEvidenceImages(), fileId)
                        || containsFileId(abnormal.getEvidenceFiles(), fileId));
    }

    private boolean containsFileId(String json, Long fileId) {
        if (StrUtil.isBlank(json)) {
            return false;
        }
        String target = String.valueOf(fileId);
        try {
            JSONArray array = JSONUtil.parseArray(json);
            for (Object value : array) {
                if (target.equals(String.valueOf(value))) {
                    return true;
                }
            }
            return false;
        } catch (Exception e) {
            return json.trim().equals(target);
        }
    }

    @Override
    @Scheduled(cron = "0 0 2 * * ?")
    public void checkOverdueOrders() {
        abnormalSchedulerSupport.checkOverdueOrders();
    }

    @Override
    @Scheduled(cron = "0 0 */4 * * ?")
    public void escalateAbnormals() {
        abnormalSchedulerSupport.escalateAbnormals();
    }

    @Override
    public PurchaseOrderAbnormalStatisticsDTO getSupplierStatistics() {
        return abnormalQuerySupport.getSupplierStatistics();
    }

    @Override
    public PurchaseOrderAbnormalStatisticsDTO getStatistics() {
        return abnormalQuerySupport.getStatistics();
    }
}
