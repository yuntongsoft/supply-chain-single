package com.supplychain.module.purchase.support;

import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalDTO;
import com.supplychain.module.purchase.dto.PurchaseOrderAbnormalStatisticsDTO;
import com.supplychain.module.purchase.entity.PurchaseOrder;
import com.supplychain.module.purchase.entity.PurchaseOrderAbnormal;
import com.supplychain.module.purchase.mapper.PurchaseOrderAbnormalMapper;
import com.supplychain.module.purchase.mapper.PurchaseOrderMapper;
import com.supplychain.module.supplier.entity.SupplierAccount;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 采购单异常查询支撑：异常分页、详情、按单查询与统计
 *
 * @author LiuShengDong
 * @since 2026-11-05
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class AbnormalQuerySupport {

    /**
     * 采购单异常 Mapper
     */
    private final PurchaseOrderAbnormalMapper abnormalMapper;
    /**
     * 采购单 Mapper
     */
    private final PurchaseOrderMapper purchaseOrderMapper;

    /**
     * 异常分页查询：后台按原始状态过滤，两端 App 的三段标签按展示桶过滤
     *
     * @param param          分页参数
     * @param abnormalStatus 原始异常状态，可为空
     * @param statusBucket   展示桶（0 待处理 / 1 处理中 / 2 已解决），可为空
     * @param keyword        查询关键字，可为空
     * @return 异常分页结果
     */
    public PageResult<PurchaseOrderAbnormalDTO> page(PageParam param, Integer abnormalStatus,
                                                    Integer statusBucket, String keyword) {
        log.info("[异常列表查询] 页码: {}, 每页数量: {}, 状态: {}, 状态桶: {}, 关键词: {}",
                param.getPageNum(), param.getPageSize(), abnormalStatus, statusBucket, keyword);

        Page<PurchaseOrderAbnormal> page = new Page<>(param.getPageNum(), param.getPageSize());
        Page<PurchaseOrderAbnormal> result = abnormalMapper.pageWithKeyword(
                page, resolveStatuses(abnormalStatus, statusBucket), keyword);

        return PageResult.of(toDTOList(result.getRecords()), result.getTotal(),
                param.getPageNum(), param.getPageSize());
    }

    /**
     * 供应商端异常分页查询，供应商 ID 取自当前登录会话
     *
     * @param param        分页参数
     * @param statusBucket 展示桶，可为空
     * @param keyword      查询关键字，可为空
     * @return 当前供应商的异常分页结果
     */
    public PageResult<PurchaseOrderAbnormalDTO> pageBySupplier(PageParam param, Integer statusBucket, String keyword) {
        log.info("[供应商异常列表查询] 页码: {}, 每页数量: {}, 状态桶: {}, 关键词: {}",
                param.getPageNum(), param.getPageSize(), statusBucket, keyword);

        Page<PurchaseOrderAbnormal> page = new Page<>(param.getPageNum(), param.getPageSize());
        Page<PurchaseOrderAbnormal> result = abnormalMapper.pageBySupplier(
                page, currentSupplierId(), resolveStatuses(null, statusBucket), keyword);

        return PageResult.of(toDTOList(result.getRecords()), result.getTotal(),
                param.getPageNum(), param.getPageSize());
    }

    /**
     * 查询异常详情，异常不存在时抛出业务异常
     *
     * @param id 异常记录 ID
     * @return 异常详情，含关联采购单的单号与供应商名称
     */
    public PurchaseOrderAbnormalDTO getById(Long id) {
        PurchaseOrderAbnormal abnormal = abnormalMapper.selectById(id);
        if (abnormal == null) {
            throw new BusinessException("ABNORMAL_NOT_FOUND", "异常记录不存在");
        }
        return toDTO(abnormal, loadOrder(abnormal.getOrderId()));
    }

    /**
     * 查询指定采购单下的全部异常记录，按创建时间倒序
     *
     * @param orderId 采购单 ID
     * @return 异常列表，无记录时返回空列表
     */
    public List<PurchaseOrderAbnormalDTO> getByOrderId(Long orderId) {
        List<PurchaseOrderAbnormal> abnormals = abnormalMapper.selectList(
                new LambdaQueryWrapper<PurchaseOrderAbnormal>()
                        .eq(PurchaseOrderAbnormal::getOrderId, orderId)
                        .orderByDesc(PurchaseOrderAbnormal::getCreateTime)
        );
        return toDTOList(abnormals);
    }

    /**
     * 供应商查看异常详情：校验采购单归属当前供应商
     *
     * @param id 异常记录 ID
     * @return 异常详情
     */
    public PurchaseOrderAbnormalDTO getSupplierDetail(Long id) {
        Long supplierId = currentSupplierId();
        PurchaseOrderAbnormal abnormal = abnormalMapper.selectById(id);
        if (abnormal == null) {
            throw new BusinessException("ABNORMAL_NOT_FOUND", "异常记录不存在");
        }
        PurchaseOrder order = loadOrder(abnormal.getOrderId());
        if (order == null || !supplierId.equals(order.getSupplierId())) {
            throw new BusinessException("PERMISSION_DENIED", "无权查看该异常记录");
        }
        return toDTO(abnormal, order);
    }

    /**
     * 供应商按采购单查询异常：先校验采购单归属
     *
     * @param orderId 采购单 ID
     * @return 异常列表
     */
    public List<PurchaseOrderAbnormalDTO> getSupplierByOrderId(Long orderId) {
        Long supplierId = currentSupplierId();
        PurchaseOrder order = loadOrder(orderId);
        if (order == null || !supplierId.equals(order.getSupplierId())) {
            throw new BusinessException("PERMISSION_DENIED", "无权查看该采购单");
        }
        return getByOrderId(orderId);
    }

    /**
     * 管理端异常统计：全量口径，含各状态数量与今日新增
     *
     * @return 异常统计数据
     */
    public PurchaseOrderAbnormalStatisticsDTO getStatistics() {
        return statistics(null);
    }

    /**
     * 供应商端异常统计：只统计本供应商的异常
     *
     * @return 异常统计数据
     */
    public PurchaseOrderAbnormalStatisticsDTO getSupplierStatistics() {
        return statistics(currentSupplierId());
    }

    /**
     * 按状态分组统计，supplierId 为空即全量口径；展示分桶由调用方按状态数量自行合并
     *
     * @param supplierId 供应商 ID，可为空
     * @return 各状态数量与今日新增
     */
    private PurchaseOrderAbnormalStatisticsDTO statistics(Long supplierId) {
        Map<String, Long> counts = new HashMap<>();
        long total = 0L;
        for (Map<String, Object> row : abnormalMapper.countGroupByStatus(supplierId)) {
            long count = ((Number) row.get("total")).longValue();
            counts.put(Objects.toString(row.get("abnormalStatus"), ""), count);
            total += count;
        }

        PurchaseOrderAbnormalStatisticsDTO statistics = PurchaseOrderAbnormalStatisticsDTO.builder()
                .total(total)
                .pending(counts.getOrDefault(StatusEnum.AbnormalStatus.PENDING.getCode(), 0L))
                .processing(counts.getOrDefault(StatusEnum.AbnormalStatus.PROCESSING.getCode(), 0L))
                .resolved(counts.getOrDefault(StatusEnum.AbnormalStatus.RESOLVED.getCode(), 0L))
                .closed(counts.getOrDefault(StatusEnum.AbnormalStatus.CLOSED.getCode(), 0L))
                .escalated(counts.getOrDefault(StatusEnum.AbnormalStatus.ESCALATED.getCode(), 0L))
                .todayNew(abnormalMapper.countCreatedSince(
                        LocalDateTime.now().toLocalDate().atStartOfDay(), supplierId))
                .build();

        log.info("[异常统计] 供应商: {}, 结果: {}", supplierId, statistics);
        return statistics;
    }

    /**
     * 状态过滤统一收成分状态列表，SQL 只认列表：调整桶成员不必改 mapper XML
     *
     * @param abnormalStatus 原始状态，可为空
     * @param statusBucket   展示桶，优先于原始状态
     * @return 状态编码列表，空列表表示不限状态
     */
    private List<String> resolveStatuses(Integer abnormalStatus, Integer statusBucket) {
        if (statusBucket != null) {
            return StatusEnum.AbnormalStatus.bucketMembers(statusBucket);
        }
        return abnormalStatus == null
                ? Collections.emptyList()
                : List.of(String.valueOf(abnormalStatus));
    }

    /**
     * 从 Session 获取当前供应商 ID
     *
     * @return 供应商 ID
     */
    private Long currentSupplierId() {
        Object account = StpUtil.getTokenSession().get("account");
        if (!(account instanceof SupplierAccount supplierAccount)) {
            throw new BusinessException("PERMISSION_DENIED", "只有供应商用户可以查看异常");
        }
        return supplierAccount.getSupplierId();
    }

    /**
     * 批量转换异常记录，预加载采购单避免 N+1
     *
     * @param abnormals 异常记录
     * @return 异常 DTO 列表
     */
    private List<PurchaseOrderAbnormalDTO> toDTOList(List<PurchaseOrderAbnormal> abnormals) {
        if (abnormals == null || abnormals.isEmpty()) {
            return Collections.emptyList();
        }
        Set<Long> orderIds = abnormals.stream()
                .map(PurchaseOrderAbnormal::getOrderId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        Map<Long, PurchaseOrder> orderMap = orderIds.isEmpty() ? Collections.emptyMap()
                : purchaseOrderMapper.selectBatchIds(orderIds).stream()
                        .collect(Collectors.toMap(PurchaseOrder::getId, order -> order));
        return abnormals.stream()
                .map(abnormal -> toDTO(abnormal, orderMap.get(abnormal.getOrderId())))
                .collect(Collectors.toList());
    }

    private PurchaseOrder loadOrder(Long orderId) {
        return orderId == null ? null : purchaseOrderMapper.selectById(orderId);
    }

    /**
     * 转换单条异常，关联采购单由调用方给出（详情单查、列表批量预加载）
     */
    private PurchaseOrderAbnormalDTO toDTO(PurchaseOrderAbnormal abnormal, PurchaseOrder order) {
        return PurchaseOrderAbnormalDTO.builder()
                .id(abnormal.getId())
                .orderId(abnormal.getOrderId())
                .orderNo(order != null ? order.getOrderNo() : "")
                .supplierName(order != null ? order.getSupplierName() : "")
                .abnormalType(abnormal.getAbnormalType())
                .description(abnormal.getDescription())
                .handleMethod(abnormal.getHandleMethod())
                .handleResult(abnormal.getHandleResult())
                .abnormalStatus(abnormal.getAbnormalStatus())
                .evidenceImages(abnormal.getEvidenceImages())
                .evidenceFiles(abnormal.getEvidenceFiles())
                .supplierResponse(abnormal.getSupplierResponse())
                .supplierResponseTime(abnormal.getSupplierResponseTime())
                .adminRemark(abnormal.getAdminRemark())
                .adminHandleTime(abnormal.getAdminHandleTime())
                .refundAmount(abnormal.getRefundAmount())
                .compensationAmount(abnormal.getCompensationAmount())
                .resolveTime(abnormal.getResolveTime())
                .resolveMethod(abnormal.getResolveMethod())
                .escalationCount(abnormal.getEscalationCount())
                .lastEscalationTime(abnormal.getLastEscalationTime())
                .operatorId(abnormal.getOperatorId())
                .operatorName(abnormal.getOperatorName())
                .createTime(abnormal.getCreateTime())
                .updateTime(abnormal.getUpdateTime())
                .build();
    }
}
