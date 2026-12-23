package com.supplychain.module.purchase.service.impl;

import cn.hutool.core.util.IdUtil;
import cn.hutool.json.JSONUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.baomidou.mybatisplus.extension.plugins.pagination.Page;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.util.CostVisibilityUtil;
import com.supplychain.common.util.DecimalScale;
import com.supplychain.common.util.DistributedLock;
import com.supplychain.common.util.LoginUserUtil;
import com.supplychain.common.util.ProductSummaryUtil;
import com.supplychain.module.inquiry.entity.InquiryOrder;
import com.supplychain.module.inquiry.entity.InquiryOrderItem;
import com.supplychain.module.inquiry.entity.Quote;
import com.supplychain.module.inquiry.entity.QuoteItem;
import com.supplychain.module.inquiry.mapper.InquiryOrderItemMapper;
import com.supplychain.module.inquiry.mapper.InquiryOrderMapper;
import com.supplychain.module.inquiry.mapper.QuoteItemMapper;
import com.supplychain.module.inquiry.mapper.QuoteMapper;
import com.supplychain.module.product.entity.Product;
import com.supplychain.module.product.mapper.ProductMapper;
import com.supplychain.module.purchase.dto.AggregateProductDTO;
import com.supplychain.module.purchase.dto.PurchaseRequestDetailDTO;
import com.supplychain.module.purchase.dto.PurchaseRequestItemDTO;
import com.supplychain.module.purchase.dto.PurchaseRequestTimelineDTO;
import com.supplychain.module.purchase.entity.*;
import com.supplychain.module.purchase.mapper.*;
import com.supplychain.module.purchase.service.PurchaseRequestService;
import com.supplychain.module.purchase.service.ReplenishmentSuggestionService;
import com.supplychain.module.purchase.vo.ImportAggregateResultVO;
import com.supplychain.module.purchase.vo.PurchaseRequestCreateVO;
import com.supplychain.module.purchase.vo.PurchaseRequestQueryVO;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.supplier.entity.Supplier;
import com.supplychain.module.supplier.mapper.SupplierMapper;
import com.supplychain.module.system.service.SysNotificationService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.apache.poi.hssf.usermodel.HSSFWorkbook;
import org.apache.poi.ss.usermodel.Cell;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.ss.usermodel.Workbook;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.multipart.MultipartFile;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

/**
 * 要货单 Service 实现
 *
 * @author LiuShengDong
 * @since 2026-06-02
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PurchaseRequestServiceImpl implements PurchaseRequestService {

    /** 单次导入允许的最大数据行数，防止超大文件长时间占用数据库连接 */
    private static final int MAX_IMPORT_ROWS = 5000;

    /**
     * 要货单 Mapper
     */
    private final PurchaseRequestMapper purchaseRequestMapper;
    /**
     * 要货单明细 Mapper
     */
    private final PurchaseRequestItemMapper purchaseRequestItemMapper;
    /**
     * 审核日志 Mapper，记录每次审核的操作人、结果与驳回原因
     */
    private final PurchaseRequestReviewLogMapper reviewLogMapper;
    /**
     * 需求汇总主表 Mapper
     */
    private final DemandAggregateMapper demandAggregateMapper;
    /**
     * 需求汇总明细 Mapper
     */
    private final DemandAggregateItemMapper demandAggregateItemMapper;
    /**
     * 商品 Mapper，用于补齐汇总明细的分类等信息
     */
    private final ProductMapper productMapper;
    /**
     * 门店 Mapper，用于回填要货单的门店名称
     */
    private final StoreMapper storeMapper;
    /**
     * 系统通知服务，审核结果通知门店
     */
    private final SysNotificationService sysNotificationService;
    /**
     * 分布式锁，防止并发触发需求汇总产生重复汇总记录
     */
    private final DistributedLock distributedLock;
    /** 事务模板，锁内执行，事务提交后才释放锁 */
    private final TransactionTemplate transactionTemplate;
    /** 驳回时把该单采纳的补货建议退回待处理 */
    private final ReplenishmentSuggestionService replenishmentSuggestionService;
    /** 单店边界：列表与写入的门店 ID 恒取配置，跨店单据直接拒绝 */
    private final SingleStoreSupport singleStoreSupport;
    /** 供应商 Mapper，时间轴上的报价供应商名称 */
    private final SupplierMapper supplierMapper;
    /** 询价单 Mapper，时间轴沿汇总 ID 反查询价节点 */
    private final InquiryOrderMapper inquiryOrderMapper;
    /** 询价明细 Mapper，用于认定询价是否覆盖本单商品 */
    private final InquiryOrderItemMapper inquiryOrderItemMapper;
    /** 报价单 Mapper，时间轴报价节点 */
    private final QuoteMapper quoteMapper;
    /** 报价明细 Mapper，由报价回溯采购单 */
    private final QuoteItemMapper quoteItemMapper;
    /** 采购单 Mapper，时间轴的采购与履约节点 */
    private final PurchaseOrderMapper purchaseOrderMapper;
    /** 采购单明细 Mapper，由报价明细关联到采购单 */
    private final PurchaseOrderItemMapper purchaseOrderItemMapper;

    private static final DateTimeFormatter TIMELINE_FORMATTER = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    // 列表与详情

    /**
     * 要货单分页查询：恒定限定配置门店，支持单号关键字、状态、紧急程度与创建时间区间过滤，
     * 每行连同明细、驳回原因与商品摘要一起返回，列表与详情读同一份结构
     *
     * @param param   分页参数
     * @param queryVO 查询条件
     * @return 要货单分页结果
     */
    @Override
    public PageResult<PurchaseRequestDetailDTO> page(PageParam param, PurchaseRequestQueryVO queryVO) {
        Long storeId = singleStoreSupport.currentStoreId();
        Page<PurchaseRequest> page = new Page<>(param.getPageNum(), param.getPageSize());
        LambdaQueryWrapper<PurchaseRequest> wrapper = new LambdaQueryWrapper<PurchaseRequest>()
                .eq(PurchaseRequest::getStoreId, storeId)
                .like(isNotBlank(queryVO.getKeyword()), PurchaseRequest::getRequestNo, queryVO.getKeyword())
                .eq(isNotBlank(queryVO.getStatus()), PurchaseRequest::getStatus, queryVO.getStatus())
                .eq(isNotBlank(queryVO.getUrgency()), PurchaseRequest::getUrgentLevel, queryVO.getUrgency())
                .ge(queryVO.getStartTime() != null, PurchaseRequest::getCreateTime, queryVO.getStartTime())
                .le(queryVO.getEndTime() != null, PurchaseRequest::getCreateTime, queryVO.getEndTime())
                .orderByDesc(PurchaseRequest::getCreateTime);
        // 已读过的驳回单仍留在「全部 / 已驳回」里可回看，只是不再计入门店首页待办
        if (Integer.valueOf(1).equals(queryVO.getRejectedUnread())) {
            wrapper.eq(PurchaseRequest::getStatus, StatusEnum.AuditStatus.REJECTED.getValue())
                    .isNull(PurchaseRequest::getRejectAckTime);
        }
        Page<PurchaseRequest> result = purchaseRequestMapper.selectPage(page, wrapper);
        if (result.getRecords().isEmpty()) {
            return PageResult.of(Collections.emptyList(), result.getTotal(), param.getPageNum(), param.getPageSize());
        }

        List<Long> requestIds = result.getRecords().stream().map(PurchaseRequest::getId).collect(Collectors.toList());
        Map<Long, List<PurchaseRequestItem>> itemsByRequestId = purchaseRequestItemMapper.selectList(
                        new LambdaQueryWrapper<PurchaseRequestItem>().in(PurchaseRequestItem::getRequestId, requestIds))
                .stream().collect(Collectors.groupingBy(PurchaseRequestItem::getRequestId));
        Map<Long, String> rejectReasonByRequestId = latestRejectReasons(requestIds);

        List<PurchaseRequestDetailDTO> records = result.getRecords().stream().map(request -> {
            PurchaseRequestDetailDTO dto = convertToDetailDTO(request);
            List<PurchaseRequestItem> items = itemsByRequestId.getOrDefault(request.getId(), Collections.emptyList());
            applyItems(dto, items);
            dto.setRejectReason(rejectReasonByRequestId.get(request.getId()));
            return dto;
        }).collect(Collectors.toList());

        return PageResult.of(records, result.getTotal(), param.getPageNum(), param.getPageSize());
    }

    /**
     * 要货单详情：校验归属本店，装载明细与流程时间轴
     *
     * @param id 要货单 ID
     * @return 要货单详情
     */
    @Override
    public PurchaseRequestDetailDTO detail(Long id) {
        PurchaseRequest request = purchaseRequestMapper.selectById(id);
        if (request == null) {
            throw new BusinessException("PURCHASE_REQUEST_NOT_FOUND", "要货单不存在");
        }
        singleStoreSupport.requireStoreId(request.getStoreId());

        PurchaseRequestDetailDTO dto = convertToDetailDTO(request);
        List<PurchaseRequestItem> items = purchaseRequestItemMapper.selectList(
                new LambdaQueryWrapper<PurchaseRequestItem>().eq(PurchaseRequestItem::getRequestId, id));
        applyItems(dto, items);
        String rejectReason = latestRejectReasons(List.of(id)).get(id);
        dto.setRejectReason(rejectReason);
        dto.setTimeline(buildTimeline(request, items, rejectReason));
        return dto;
    }

    /**
     * 新建要货单：生成 PR 前缀单号，状态置为待审核，逐条写入明细并快照商品信息，
     * 再向后台推送提交通知
     *
     * @param vo 要货单创建参数，含期望到货时间、紧急程度、备注与商品明细
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void create(PurchaseRequestCreateVO vo) {
        Long storeId = singleStoreSupport.currentStoreId();

        PurchaseRequest request = new PurchaseRequest();
        request.setRequestNo("PR" + IdUtil.getSnowflakeNextIdStr());
        request.setStoreId(storeId);
        Store store = storeMapper.selectById(storeId);
        request.setStoreName(store != null ? store.getStoreName() : "");
        request.setExpectedArrivalTime(vo.getExpectedArrivalTime());
        request.setUrgentLevel(vo.getUrgentLevel() != null ? vo.getUrgentLevel() : "NORMAL");
        request.setRemark(vo.getRemark() != null ? vo.getRemark() : "");
        request.setStatus(StatusEnum.AuditStatus.PENDING_AUDIT.getValue());
        purchaseRequestMapper.insert(request);

        // 批量查询商品信息，避免循环内逐条查询
        List<Long> productIds = vo.getItems().stream()
                .map(PurchaseRequestCreateVO.ItemVO::getProductId)
                .distinct()
                .collect(Collectors.toList());
        Map<Long, Product> productMap = productMapper.selectBatchIds(productIds).stream()
                .collect(Collectors.toMap(Product::getId, product -> product));

        for (PurchaseRequestCreateVO.ItemVO itemVO : vo.getItems()) {
            PurchaseRequestItem item = new PurchaseRequestItem();
            item.setRequestId(request.getId());
            item.setProductId(itemVO.getProductId());
            Product product = productMap.get(itemVO.getProductId());
            if (product == null) {
                throw new BusinessException("PRODUCT_NOT_FOUND", "商品不存在，请重新选择");
            }
            // 下架商品不再收新需求：补货建议与询价候选都已按状态过滤，建单是最后一道闸
            if (StatusEnum.CommontStatus.DISABLED.getValue().equals(product.getStatus())) {
                throw new BusinessException("PRODUCT_DISABLED", "商品已下架，请重新选择");
            }
            item.setProductName(product.getProductName());
            item.setProductCode(product.getProductCode());
            item.setSpecification(product.getSpecification());
            item.setUnit(product.getUnit());
            item.setReferencePrice(product.getReferencePrice());
            item.setQuantity(DecimalScale.quantity(itemVO.getQuantity()));
            item.setRemark(itemVO.getRemark() != null ? itemVO.getRemark() : "");
            purchaseRequestItemMapper.insert(item);
        }

        // 建议行与明细商品一一对应：同一商品重复出现时只认第一条，避免一个建议被两条明细共用
        Map<Long, Long> suggestionByProduct = new LinkedHashMap<>();
        for (PurchaseRequestCreateVO.ItemVO itemVO : vo.getItems()) {
            if (itemVO.getSuggestionId() != null) {
                suggestionByProduct.putIfAbsent(itemVO.getProductId(), itemVO.getSuggestionId());
            }
        }
        replenishmentSuggestionService.adopt(storeId, suggestionByProduct, request.getId());

        sysNotificationService.notifyRequestSubmitted(request.getStoreName(),
                request.getRequestNo(), vo.getItems().size());
        log.info("[要货单新建] 完成，ID: {}, 单号: {}", request.getId(), request.getRequestNo());
    }

    /**
     * 撤回待审核的要货单，后台已审核的单据不允许撤回
     *
     * @param id 要货单 ID
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void withdraw(Long id) {
        PurchaseRequest request = requireOwnRequest(id);
        if (!StatusEnum.AuditStatus.PENDING_AUDIT.getValue().equals(request.getStatus())) {
            throw new BusinessException("OPERATION_NOT_ALLOWED", "仅待审核状态的要货单可以撤回");
        }
        // 条件更新防并发：后台刚好审核通过时撤回不得生效
        int affected = purchaseRequestMapper.update(null, new LambdaUpdateWrapper<PurchaseRequest>()
                .eq(PurchaseRequest::getId, id)
                .eq(PurchaseRequest::getStatus, StatusEnum.AuditStatus.PENDING_AUDIT.getValue())
                .set(PurchaseRequest::getStatus, StatusEnum.AuditStatus.WITHDRAWN.getValue()));
        if (affected != 1) {
            throw new BusinessException("OPERATION_NOT_ALLOWED", "要货单状态已变更，请刷新后重试");
        }
        log.info("[要货单撤回] 完成，ID: {}, 单号: {}", id, request.getRequestNo());
        // 撤回后这张单不再有既成事实可比：已采纳的建议行退回待处置
        replenishmentSuggestionService.invalidateByRequest(request.getStoreId(), id);
    }

    /**
     * 确认已查看驳回原因，用于清零门店首页待办里的驳回提醒
     *
     * @param id 要货单 ID
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public void ackRejected(Long id) {
        PurchaseRequest request = requireOwnRequest(id);
        String rejected = StatusEnum.AuditStatus.REJECTED.getValue();
        // 非驳回单直接忽略：待办清零只针对驳回，误调不该留下标记
        if (!rejected.equals(request.getStatus())) {
            return;
        }
        // 条件更新保幂等：重复确认不覆盖首次查看时间，也就没有「再次已读」这件事可记
        int rows = purchaseRequestMapper.update(null, new LambdaUpdateWrapper<PurchaseRequest>()
                .eq(PurchaseRequest::getId, id)
                .eq(PurchaseRequest::getStatus, rejected)
                .isNull(PurchaseRequest::getRejectAckTime)
                .set(PurchaseRequest::getRejectAckTime, LocalDateTime.now()));
        if (rows > 0) {
            log.info("[要货单驳回已读] ID: {}, 单号: {}", id, request.getRequestNo());
        }
    }

    /**
     * 读取并按本店边界校验要货单
     */
    private PurchaseRequest requireOwnRequest(Long id) {
        PurchaseRequest request = purchaseRequestMapper.selectById(id);
        if (request == null) {
            throw new BusinessException("PURCHASE_REQUEST_NOT_FOUND", "要货单不存在");
        }
        singleStoreSupport.requireStoreId(request.getStoreId());
        return request;
    }

    private PurchaseRequestDetailDTO convertToDetailDTO(PurchaseRequest request) {
        PurchaseRequestDetailDTO dto = new PurchaseRequestDetailDTO();
        dto.setId(request.getId());
        dto.setRequestNo(request.getRequestNo());
        dto.setStoreName(request.getStoreName() != null ? request.getStoreName() : "");
        dto.setExpectedArrivalTime(request.getExpectedArrivalTime());
        dto.setUrgentLevel(request.getUrgentLevel());
        dto.setStatus(request.getStatus());
        dto.setRemark(request.getRemark());
        dto.setCreateTime(request.getCreateTime());
        return dto;
    }

    /**
     * 明细与由明细派生的摘要一起装载，列表与详情走同一段代码；
     * 涉及供应商数只在详情里算，列表没有页面在用，不必每行多查两次绑定表
     */
    private void applyItems(PurchaseRequestDetailDTO dto, List<PurchaseRequestItem> items) {
        boolean costVisible = CostVisibilityUtil.costVisible();
        dto.setItems(items.stream().map(item -> {
            PurchaseRequestItemDTO itemDTO = new PurchaseRequestItemDTO();
            itemDTO.setId(item.getId());
            itemDTO.setProductId(item.getProductId());
            itemDTO.setProductName(item.getProductName());
            itemDTO.setProductCode(item.getProductCode());
            itemDTO.setSpecification(item.getSpecification());
            itemDTO.setUnit(item.getUnit());
            itemDTO.setQuantity(item.getQuantity());
            // 参考进价属成本口径：缺 wmsCost:view 时不下发，门店端与后台同一判定
            itemDTO.setReferencePrice(costVisible ? item.getReferencePrice() : null);
            itemDTO.setRemark(item.getRemark());
            return itemDTO;
        }).collect(Collectors.toList()));
        dto.setItemCount(items.size());
        dto.setProductSummary(ProductSummaryUtil.of(items.stream()
                .map(PurchaseRequestItem::getProductName)
                .collect(Collectors.toList())));
    }

    /**
     * 批量取这些要货单最近一次驳回原因，未驳回或无日志的单不在结果里
     */
    private Map<Long, String> latestRejectReasons(List<Long> requestIds) {
        List<PurchaseRequestReviewLog> logs = reviewLogMapper.selectList(
                new LambdaQueryWrapper<PurchaseRequestReviewLog>()
                        .in(PurchaseRequestReviewLog::getRequestId, requestIds)
                        .eq(PurchaseRequestReviewLog::getReviewResult, 1)
                        .orderByDesc(PurchaseRequestReviewLog::getId));
        Map<Long, String> reasonByRequestId = new HashMap<>();
        for (PurchaseRequestReviewLog log : logs) {
            reasonByRequestId.putIfAbsent(log.getRequestId(), log.getRejectReason());
        }
        return reasonByRequestId;
    }

    private boolean isNotBlank(String value) {
        return value != null && !value.isEmpty();
    }

    /**
     * 构建要货单流程时间轴：要货与审核节点来自单据状态，询价、报价、采购与履约节点
     * 沿「汇总明细 → 询价单 → 报价单 → 采购单」链路批量反查，避免逐节点回表
     *
     * @param request      要货单
     * @param items        要货单明细
     * @param rejectReason 最近一次驳回原因，仅驳回单使用
     * @return 按时间正序排列的节点列表
     */
    private List<PurchaseRequestTimelineDTO> buildTimeline(PurchaseRequest request, List<PurchaseRequestItem> items,
                                                           String rejectReason) {
        List<PurchaseRequestTimelineDTO> timeline = new ArrayList<>();

        timeline.add(PurchaseRequestTimelineDTO.builder()
                .title("提交要货申请")
                .detail("门店提交了要货申请")
                .time(formatDateTime(request.getCreateTime()))
                .active(true)
                .type("request")
                .relatedId(request.getId())
                .relatedNo(request.getRequestNo())
                .build());

        // 逐个状态显式匹配，未知状态不产出审核节点，避免被当成审核通过
        if (StatusEnum.AuditStatus.REJECTED.getValue().equals(request.getStatus())) {
            String detail = "要货申请审核未通过";
            if (isNotBlank(rejectReason)) {
                detail += "，原因：" + rejectReason;
            }
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("审核驳回").detail(detail).time(formatDateTime(request.getUpdateTime()))
                    .active(true).type("audit").build());
        } else if (StatusEnum.AuditStatus.WITHDRAWN.getValue().equals(request.getStatus())) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("撤回要货申请").detail("门店主动撤回了要货申请").time(formatDateTime(request.getUpdateTime()))
                    .active(true).type("audit").build());
        } else if (StatusEnum.AuditStatus.APPROVED.getValue().equals(request.getStatus())) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("审核通过").detail("审核通过，进入需求汇总").time(formatDateTime(request.getUpdateTime()))
                    .active(true).type("audit").build());
        }

        FlowData flowData = batchQueryFlowData(items);

        for (InquiryOrder inquiry : flowData.inquiries) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("发起询价")
                    .detail(String.format("已发起询价，涉及%d个商品",
                            flowData.inquiryItemCountMap.getOrDefault(inquiry.getId(), 0)))
                    .time(formatDateTime(inquiry.getCreateTime()))
                    .active(true)
                    .type("inquiry")
                    .relatedId(inquiry.getId())
                    .relatedNo(inquiry.getInquiryNo())
                    .build());
        }

        for (Quote quote : flowData.quotes) {
            if (quote.getQuoteSubmitTime() == null) {
                continue;
            }
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("供应商报价")
                    .detail(flowData.supplierNameMap.getOrDefault(quote.getSupplierId(), "未知供应商") + " 已提交报价")
                    .time(formatDateTime(quote.getQuoteSubmitTime()))
                    .active(true)
                    .type("quote")
                    .relatedId(quote.getId())
                    .build());
        }

        // 采购金额属于进价口径，无成本权限的角色只看得到单据已生成
        boolean costVisible = CostVisibilityUtil.costVisible();
        for (PurchaseOrder order : flowData.purchaseOrders) {
            String detail = costVisible
                    ? String.format("已生成采购单，总金额￥%.2f",
                    order.getTotalAmount() != null ? order.getTotalAmount() : BigDecimal.ZERO)
                    : "已生成采购单";
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("生成采购单").detail(detail).time(formatDateTime(order.getCreateTime()))
                    .active(true).type("purchase").relatedId(order.getId()).relatedNo(order.getOrderNo())
                    .build());
        }

        addFulfillmentNodes(timeline, flowData.purchaseOrders);

        // 时间字符串格式统一为 yyyy-MM-dd HH:mm，字典序即时间序；履约节点多为「进行中」，无时间的排在末尾
        timeline.sort(Comparator.comparing((PurchaseRequestTimelineDTO node) ->
                isNotBlank(node.getTime()) ? node.getTime() : "9999"));
        return timeline;
    }

    /**
     * 以最新一张采购单的状态追加履约节点：单店一张采购单只有一个当前状态，只产出对应那一个节点
     */
    private void addFulfillmentNodes(List<PurchaseRequestTimelineDTO> timeline, List<PurchaseOrder> orders) {
        if (orders.isEmpty()) {
            return;
        }
        PurchaseOrder latest = orders.stream()
                .max(Comparator.comparing(PurchaseOrder::getCreateTime))
                .orElse(null);
        if (latest == null) {
            return;
        }
        String status = latest.getStatus();
        if (StatusEnum.PurchaseOrderStatus.PICKING.getValue().equals(status)) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("待配货").detail("等待供应商配货").time("")
                    .active(true).type("delivery").build());
        } else if (StatusEnum.PurchaseOrderStatus.PICKED.getValue().equals(status)) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("配货完成").detail("供应商配货完成").time("")
                    .active(true).type("delivery").build());
        } else if (StatusEnum.PurchaseOrderStatus.SHIPPED.getValue().equals(status)
                || StatusEnum.PurchaseOrderStatus.STORE_PENDING_RECEIVE.getValue().equals(status)) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("已发货").detail("供应商已发货，等待门店收货").time("")
                    .active(true).type("delivery").build());
        } else if (StatusEnum.PurchaseOrderStatus.ABNORMAL.getValue().equals(status)) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("履约异常").detail("采购订单异常").time(formatDateTime(latest.getUpdateTime()))
                    .active(true).type("receipt").build());
        } else if (StatusEnum.PurchaseOrderStatus.RECEIVED.getValue().equals(status)) {
            timeline.add(PurchaseRequestTimelineDTO.builder()
                    .title("已收货").detail("门店已签收，流程完成").time(formatDateTime(latest.getUpdateTime()))
                    .active(true).type("receipt").build());
        }
    }

    /**
     * 沿汇总明细反查询价、报价与采购单，一次取回时间轴需要的全过程数据
     */
    private FlowData batchQueryFlowData(List<PurchaseRequestItem> items) {
        FlowData flowData = new FlowData();

        List<Long> requestItemIds = items.stream()
                .map(PurchaseRequestItem::getId)
                .filter(Objects::nonNull)
                .collect(Collectors.toList());
        if (requestItemIds.isEmpty()) {
            return flowData;
        }

        List<DemandAggregateItem> aggregateItems = demandAggregateItemMapper.selectList(
                new LambdaQueryWrapper<DemandAggregateItem>()
                        .in(DemandAggregateItem::getRequestItemId, requestItemIds));
        Set<Long> aggregateItemIds = aggregateItems.stream()
                .map(DemandAggregateItem::getId)
                .collect(Collectors.toSet());
        Set<Long> aggregateIds = aggregateItems.stream()
                .map(DemandAggregateItem::getAggregateId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        if (aggregateIds.isEmpty()) {
            return flowData;
        }

        List<InquiryOrder> inquiries = inquiryOrderMapper.selectList(
                new LambdaQueryWrapper<InquiryOrder>().in(InquiryOrder::getAggregateId, aggregateIds));
        if (inquiries.isEmpty()) {
            return flowData;
        }
        flowData.inquiries = inquiries;

        Set<Long> inquiryIds = inquiries.stream().map(InquiryOrder::getId).collect(Collectors.toSet());
        // 一张询价单覆盖多个需求汇总，只统计明细落在本单汇总条目上的那些行
        Set<Long> relatedInquiryItemIds = new HashSet<>();
        for (InquiryOrderItem inquiryItem : inquiryOrderItemMapper.selectList(
                new LambdaQueryWrapper<InquiryOrderItem>().in(InquiryOrderItem::getInquiryId, inquiryIds))) {
            List<Long> boundAggregateItemIds = parseAggregateItemIds(inquiryItem.getAggregateItemIds());
            if (boundAggregateItemIds.stream().anyMatch(aggregateItemIds::contains)) {
                flowData.inquiryItemCountMap.merge(inquiryItem.getInquiryId(), 1, Integer::sum);
                relatedInquiryItemIds.add(inquiryItem.getId());
            }
        }
        if (relatedInquiryItemIds.isEmpty()) {
            return flowData;
        }

        List<QuoteItem> quoteItems = quoteItemMapper.selectList(
                new LambdaQueryWrapper<QuoteItem>().in(QuoteItem::getInquiryItemId, relatedInquiryItemIds));
        Set<Long> quoteIds = quoteItems.stream().map(QuoteItem::getQuoteId).collect(Collectors.toSet());
        if (quoteIds.isEmpty()) {
            return flowData;
        }

        flowData.quotes = quoteMapper.selectList(new LambdaQueryWrapper<Quote>().in(Quote::getId, quoteIds));
        Set<Long> supplierIds = flowData.quotes.stream()
                .map(Quote::getSupplierId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        if (!supplierIds.isEmpty()) {
            flowData.supplierNameMap = supplierMapper.selectList(
                            new LambdaQueryWrapper<Supplier>().in(Supplier::getId, supplierIds)).stream()
                    .collect(Collectors.toMap(Supplier::getId, Supplier::getSupplierName, (a, b) -> a));
        }

        List<Long> quoteItemIds = quoteItems.stream().map(QuoteItem::getId).collect(Collectors.toList());
        Set<Long> orderIds = purchaseOrderItemMapper.selectList(
                        new LambdaQueryWrapper<PurchaseOrderItem>()
                                .in(PurchaseOrderItem::getQuoteItemId, quoteItemIds)).stream()
                .map(PurchaseOrderItem::getOrderId)
                .filter(Objects::nonNull)
                .collect(Collectors.toSet());
        if (!orderIds.isEmpty()) {
            // 时间轴只讲履约过的主线：待审核、驳回与作废的采购单还没真正买过，列出来会把金额算进已采购
            flowData.purchaseOrders = purchaseOrderMapper.selectList(
                    new LambdaQueryWrapper<PurchaseOrder>()
                            .in(PurchaseOrder::getId, orderIds)
                            .notIn(PurchaseOrder::getStatus, StatusEnum.PurchaseOrderStatus.INACTIVE_VALUES));
        }
        return flowData;
    }

    /**
     * 询价明细的汇总条目关联是 JSON 数组，脏值按空处理，不让一行坏数据打断整条时间轴
     */
    private List<Long> parseAggregateItemIds(String json) {
        if (json == null || json.isEmpty()) {
            return Collections.emptyList();
        }
        try {
            return JSONUtil.toList(json, Long.class);
        } catch (Exception e) {
            log.warn("[要货时间轴] 询价明细汇总关联解析失败: {}", json);
            return Collections.emptyList();
        }
    }

    /**
     * 按 yyyy-MM-dd HH:mm 格式化时间轴时间，入参为空时返回空字符串
     */
    private String formatDateTime(LocalDateTime dateTime) {
        return dateTime == null ? "" : dateTime.format(TIMELINE_FORMATTER);
    }

    /** 时间轴反查到的过程单据 */
    private static class FlowData {
        List<InquiryOrder> inquiries = new ArrayList<>();
        List<Quote> quotes = new ArrayList<>();
        List<PurchaseOrder> purchaseOrders = new ArrayList<>();
        Map<Long, Integer> inquiryItemCountMap = new HashMap<>();
        Map<Long, String> supplierNameMap = new HashMap<>();
    }


    // 审核功能

    /**
     * 审核门店要货单：通过后自动进入需求汇总，驳回必须填写原因。
     * 审核写库先独立提交，再在事务外获取需求汇总锁，避免锁在事务内获取。
     */
    @Override
    public void review(Long id, String result, String rejectReason) {
        transactionTemplate.executeWithoutResult(status -> doReview(id, result, rejectReason));
        if ("pass".equals(result)) {
            getAggregate();
        }
    }

    private void doReview(Long id, String result, String rejectReason) {
        log.info("[要货单审核] 开始，ID: {}, 结果: {}", id, result);

        PurchaseRequest request = purchaseRequestMapper.selectById(id);
        if (request == null) {
            throw new BusinessException("PURCHASE_REQUEST_NOT_FOUND", "要货单不存在");
        }

        // 仅待审核状态可处理，已通过或已驳回的要货单不允许重复审核
        if (!StatusEnum.AuditStatus.PENDING_AUDIT.getValue().equals(request.getStatus())) {
            throw new BusinessException("INVALID_STATUS",
                    "要货单当前状态[" + StatusEnum.AuditStatus.getLabel(request.getStatus()) + "]不允许审核");
        }

        Integer reviewResult;
        String newStatus;

        if ("pass".equals(result)) {
            newStatus = StatusEnum.AuditStatus.APPROVED.getValue();
            reviewResult = 0;
        } else if ("reject".equals(result)) {
            // 驳回必须说明原因，门店据此修改后重新提交
            if (rejectReason == null || rejectReason.trim().isEmpty()) {
                throw new BusinessException("REJECT_REASON_REQUIRED", "驳回原因不能为空");
            }
            newStatus = StatusEnum.AuditStatus.REJECTED.getValue();
            reviewResult = 1;
        } else {
            throw new BusinessException("INVALID_REVIEW_RESULT", "无效的审核结果，仅支持pass/reject");
        }

        //带状态条件更新，并发审核时只有一个请求能推进状态
        int updated = purchaseRequestMapper.update(null, new LambdaUpdateWrapper<PurchaseRequest>()
                .set(PurchaseRequest::getStatus, newStatus)
                .eq(PurchaseRequest::getId, id)
                .eq(PurchaseRequest::getStatus, StatusEnum.AuditStatus.PENDING_AUDIT.getValue()));
        if (updated == 0) {
            throw new BusinessException("INVALID_STATUS", "要货单状态已变更，请刷新后重试");
        }

        saveReviewLog(id, reviewResult, rejectReason);

        // 通过后由调用方在事务外触发需求汇总；两种审核结果都给员工留一条消息
        if ("pass".equals(result)) {
            sysNotificationService.notifyRequestApproved(request.getRequestNo());
        } else {
            // 驳回后这张单不再有既成事实：把该单采纳的补货建议退回待处理
            replenishmentSuggestionService.invalidateByRequest(request.getStoreId(), id);
            sysNotificationService.notifyRequestRejected(request.getRequestNo(), rejectReason);
        }

        log.info("[要货单审核] 完成，ID: {}, 新状态: {}", id, newStatus);
    }

    /**
     * 保存审核日志
     */
    private void saveReviewLog(Long requestId, Integer reviewResult, String rejectReason) {
        PurchaseRequestReviewLog reviewLog = new PurchaseRequestReviewLog();
        reviewLog.setRequestId(requestId);
        reviewLog.setReviewerId(LoginUserUtil.getUserId());
        if (LoginUserUtil.getUser() != null) {
            reviewLog.setReviewerName(LoginUserUtil.getUser().getRealName());
        }
        reviewLog.setReviewResult(reviewResult);
        reviewLog.setRejectReason(reviewResult == 1 ? rejectReason : null);
        reviewLog.setRemark("");
        // MyBatis-Plus 全局逻辑删除配置会自动填充 deleted=0，无需手动设置
        reviewLogMapper.insert(reviewLog);
    }

    /**
     * 批量审核要货单，逐条复用单条审核逻辑，任一单据审核失败则整体回滚；
     * 全部提交后在同一事务外汇总一次，避免每单重复加锁
     *
     * @param ids          要货单 ID 列表
     * @param result       审核结果，pass-通过，reject-驳回
     * @param rejectReason 驳回原因，驳回时必填
     */
    @Override
    public void batchReview(List<Long> ids, String result, String rejectReason) {
        log.info("[批量审核] 开始，数量: {}, 结果: {}", ids.size(), result);

        transactionTemplate.executeWithoutResult(status -> {
            for (Long id : ids) {
                try {
                    doReview(id, result, rejectReason);
                } catch (BusinessException e) {
                    log.error("[批量审核] 要货单[{}]审核失败: {}", id, e.getMessage());
                    throw e;
                }
            }
        });

        if ("pass".equals(result)) {
            getAggregate();
        }

        log.info("[批量审核] 完成，成功数量: {}", ids.size());
    }

    // 需求汇总

    /**
     * 智能需求汇总：把审核通过且未汇总的要货明细按商品聚合，生成需求汇总记录与明细，
     * 并将参与汇总的要货单标记为已汇总
     *
     * @return 新生成的需求汇总明细列表，无可汇总数据时返回空列表
     */
    @Override
    public List<DemandAggregateItem> getAggregate() {
        return distributedLock.executeWithLock("purchase_request:aggregate", "需求汇总正在执行，请稍后重试",
                () -> transactionTemplate.execute(status -> doGetAggregate()));
    }

    private List<DemandAggregateItem> doGetAggregate() {
        log.info("[智能需求汇总] 开始");

        //批量查询所有**未汇总**的审核通过要货单
        List<PurchaseRequest> requests = purchaseRequestMapper.selectList(
                new LambdaQueryWrapper<PurchaseRequest>()
                        .eq(PurchaseRequest::getStatus, StatusEnum.AuditStatus.APPROVED.getValue())
                        .eq(PurchaseRequest::getAggregated, StatusEnum.AggregatedStatus.NOT_AGGREGATED.getValue())); // 使用枚举：0-未汇总

        if (requests.isEmpty()) {
            log.info("[智能需求汇总] 无可汇总的审核通过要货单");
            return Collections.emptyList();
        }

        //批量查询所有要货单明细
        List<Long> requestIds = requests.stream()
                .map(PurchaseRequest::getId)
                .collect(Collectors.toList());

        List<PurchaseRequestItem> allItems = purchaseRequestItemMapper.selectList(
                new LambdaQueryWrapper<PurchaseRequestItem>()
                        .in(PurchaseRequestItem::getRequestId, requestIds));

        if (allItems.isEmpty()) {
            log.info("[智能需求汇总] 要货单明细为空");
            return Collections.emptyList();
        }

        //预查询所有要货单信息，建立映射
        Map<Long, PurchaseRequest> requestMap = requests.stream()
                .collect(Collectors.toMap(PurchaseRequest::getId, request -> request, (a, b) -> a));

        //按商品分组
        Map<Long, List<PurchaseRequestItem>> grouped = allItems.stream()
                .collect(Collectors.groupingBy(PurchaseRequestItem::getProductId));

        DemandAggregate aggregate = createDemandAggregate();
        log.info("[智能需求汇总] 已创建需求汇总记录，ID: {}, 编号: {}",
                aggregate.getId(), aggregate.getAggregateNo());

        //批量创建需求汇总明细（传入requestMap建立关联）
        List<DemandAggregateItem> aggregateItems = createAggregateItemsBatch(aggregate.getId(), grouped, requestMap);

        //条件更新为已汇总：只有仍处于未汇总状态的记录会被更新，抢不到说明已被其他汇总任务消费
        int marked = purchaseRequestMapper.update(null, new LambdaUpdateWrapper<PurchaseRequest>()
                .set(PurchaseRequest::getAggregated, StatusEnum.AggregatedStatus.AGGREGATED.getValue())
                .in(PurchaseRequest::getId, requestIds)
                .eq(PurchaseRequest::getAggregated, StatusEnum.AggregatedStatus.NOT_AGGREGATED.getValue()));
        if (marked != requestIds.size()) {
            throw new BusinessException("OPERATION_NOT_ALLOWED", "部分要货单已被其他汇总任务处理，请刷新后重试");
        }
        log.info("[智能需求汇总] 已标记{}个要货单为已汇总", marked);

        log.info("[智能需求汇总] 完成，共汇总{}种商品，需求汇总ID: {}",
                aggregateItems.size(), aggregate.getId());
        return aggregateItems;
    }

    /**
     * 创建需求汇总主记录
     */
    private DemandAggregate createDemandAggregate() {
        DemandAggregate aggregate = new DemandAggregate();
        aggregate.setAggregateNo(generateAggregateNo());
        demandAggregateMapper.insert(aggregate);
        return aggregate;
    }

    /**
     * 生成唯一的需求汇总编号
     */
    private String generateAggregateNo() {
        return "AGG" + IdUtil.fastSimpleUUID().substring(0, 16).toUpperCase();
    }

    /**
     * 批量创建需求汇总明细
     */
    private List<DemandAggregateItem> createAggregateItemsBatch(Long aggregateId,
                                                                Map<Long, List<PurchaseRequestItem>> grouped,
                                                                Map<Long, PurchaseRequest> requestMap) {
        List<DemandAggregateItem> aggregateItems = new ArrayList<>();

        // 批量查询商品，避免在循环内逐条查询分类
        Map<Long, Product> productMap = grouped.isEmpty() ? Collections.emptyMap()
                : productMapper.selectBatchIds(grouped.keySet()).stream()
                        .collect(Collectors.toMap(Product::getId, product -> product, (a, b) -> a));

        for (Map.Entry<Long, List<PurchaseRequestItem>> entry : grouped.entrySet()) {
            PurchaseRequestItem first = entry.getValue().get(0);
            Long productId = entry.getKey();
            PurchaseRequest request = requestMap.get(first.getRequestId());

            Set<Long> storeIds = entry.getValue().stream()
                    .map(PurchaseRequestItem::getRequestId)
                    .map(requestMap::get)
                    .filter(r -> r != null && r.getStoreId() != null)
                    .map(PurchaseRequest::getStoreId)
                    .collect(Collectors.toSet());

            // 按要货单分组，为每个要货单明细创建汇总记录
            for (PurchaseRequestItem item : entry.getValue()) {
                DemandAggregateItem aggregateItem = new DemandAggregateItem();
                aggregateItem.setAggregateId(aggregateId);
                aggregateItem.setRequestItemId(item.getId()); // 关联要货单明细
                aggregateItem.setRequestId(item.getRequestId()); // 关联要货单
                aggregateItem.setProductId(item.getProductId());
                aggregateItem.setProductName(item.getProductName());
                aggregateItem.setProductCode(item.getProductCode());
                aggregateItem.setSpecification(item.getSpecification());
                aggregateItem.setUnit(item.getUnit());
                aggregateItem.setTotalQuantity(item.getQuantity());
                aggregateItem.setStoreId(request != null ? request.getStoreId() : null);
                aggregateItem.setStoreName(request != null ? request.getStoreName() : null);
                aggregateItem.setStoreCount(storeIds.size());

                Product product = productMap.get(item.getProductId());
                aggregateItem.setCategoryName(product != null && product.getCategoryName() != null
                        ? product.getCategoryName() : "未分类");

                aggregateItem.setInquiryStatus(StatusEnum.DemandAggregateStatus.PENDING.getValue());
                // MyBatis-Plus 全局逻辑删除配置会自动填充 deleted=0，无需手动设置

                demandAggregateItemMapper.insert(aggregateItem);
                aggregateItems.add(aggregateItem);
            }

            log.info("[需求汇总] 商品 {} (ID: {}) 已汇总，关联{}个要货单, 门店数量: {}",
                    first.getProductName(), productId, entry.getValue().size(), storeIds.size());
        }

        return aggregateItems;
    }

    // 需求汇总列表查询
    /**
     * 需求汇总商品列表：按商品维度聚合汇总数量与涉及门店数，支持按商品名称与询价状态过滤
     *
     * @param param         分页参数
     * @param productName   商品名称关键字，可为空
     * @param inquiryStatus 询价状态，为空时默认待询价
     * @return 汇总商品分页结果
     */
    @Override
    public PageResult<AggregateProductDTO> getAggregateProductList(PageParam param, String productName, String inquiryStatus) {
        log.info("[需求汇总商品列表] 开始，询价状态: {}, 商品名称: {}", inquiryStatus, productName);

        Page<AggregateProductDTO> page = new Page<>(param.getPageNum(), param.getPageSize());
        Page<AggregateProductDTO> resultPage = demandAggregateItemMapper.selectProductStatistics(
                page,
                inquiryStatus != null ? inquiryStatus : StatusEnum.DemandAggregateStatus.PENDING.getValue(),
                productName
        );
        log.info("[需求汇总商品列表] 完成，商品数量: {}, 分页后: {}",
                resultPage.getTotal(), resultPage.getRecords().size());
        return PageResult.of(resultPage.getRecords(), resultPage.getTotal(), param.getPageNum(), param.getPageSize());
    }


    // 审核日志查询

    /**
     * 查询审核日志，传入要货单 ID 时只看该单据，否则返回全部，按审核时间倒序
     *
     * @param requestId 要货单 ID，可为空
     * @return 审核日志列表
     */
    @Override
    public List<PurchaseRequestReviewLog> getReviewLogs(Long requestId) {
        log.info("[审核日志查询] 开始查询，要货单ID: {}", requestId);
        
        LambdaQueryWrapper<PurchaseRequestReviewLog> wrapper = new LambdaQueryWrapper<PurchaseRequestReviewLog>()
                .eq(requestId != null, PurchaseRequestReviewLog::getRequestId, requestId)
                .orderByDesc(PurchaseRequestReviewLog::getCreateTime);
        
        List<PurchaseRequestReviewLog> logs = reviewLogMapper.selectList(wrapper);
        
        log.info("[审核日志查询] 查询完成，日志数: {}", logs.size());
        return logs;
    }

    // 要货明细 Excel 导入

    /**
     * 导入要货明细 Excel 生成需求汇总
     * <p>
     * 校验文件格式、大小与表头列顺序（门店编码、门店名称、商品编码、商品名称、数量），
     * 逐行校验门店与商品是否存在、数量是否大于 0，同一门店同一商品的数量合并后写入汇总明细；
     * 存在任何错误行时整体不导入，返回错误明细
     * </p>
     *
     * @param file 上传的 .xls 或 .xlsx 文件，大小不超过 10MB
     * @return 导入结果，含总行数、成功行数、汇总编号与错误明细
     */
    @Override
    @Transactional(rollbackFor = Exception.class)
    public ImportAggregateResultVO importDemandAggregate(MultipartFile file) {
        ImportAggregateResultVO result = new ImportAggregateResultVO();
        List<ImportAggregateResultVO.ImportError> errors = new ArrayList<>();

        if (file == null || file.isEmpty()) {
            errors.add(new ImportAggregateResultVO.ImportError(0, "", "", "文件不能为空"));
            result.setSuccess(false);
            result.setErrors(errors);
            return result;
        }
        String filename = file.getOriginalFilename();
        if (filename == null || (!filename.toLowerCase().endsWith(".xls") && !filename.toLowerCase().endsWith(".xlsx"))) {
            errors.add(new ImportAggregateResultVO.ImportError(0, "", "", "文件格式不正确，仅支持 .xls 或 .xlsx 格式"));
            result.setSuccess(false);
            result.setErrors(errors);
            return result;
        }
        if (file.getSize() > 10L * 1024 * 1024) {
            errors.add(new ImportAggregateResultVO.ImportError(0, "", "", "文件大小不能超过10MB"));
            result.setSuccess(false);
            result.setErrors(errors);
            return result;
        }

        Map<String, Store> storeCodeMap = new HashMap<>();
        List<Store> allStores = storeMapper.selectList(new LambdaQueryWrapper<Store>()
                .eq(Store::getStatus, StatusEnum.CommontStatus.ENABLED.getValue()));
        for (Store store : allStores) {
            storeCodeMap.put(store.getStoreCode(), store);
        }

        List<ImportRow> parsedRows = new ArrayList<>();
        try (Workbook workbook = createWorkbook(file)) {
            Sheet sheet = workbook.getSheetAt(0);
            if (sheet == null) {
                errors.add(new ImportAggregateResultVO.ImportError(0, "", "", "Excel文件无有效工作表"));
                result.setSuccess(false);
                result.setErrors(errors);
                return result;
            }
            int lastRowNum = sheet.getLastRowNum();
            if (lastRowNum > MAX_IMPORT_ROWS) {
                errors.add(new ImportAggregateResultVO.ImportError(0, "", "",
                        "导入行数不能超过" + MAX_IMPORT_ROWS + "行"));
                result.setSuccess(false);
                result.setErrors(errors);
                return result;
            }
            for (int i = 1; i <= lastRowNum; i++) {
                Row row = sheet.getRow(i);
                if (row == null) continue;

                String storeCode = getCellStringValue(row.getCell(0));
                String storeName = getCellStringValue(row.getCell(1));
                String productCode = getCellStringValue(row.getCell(2));
                String productName = getCellStringValue(row.getCell(3));
                String quantityStr = getCellStringValue(row.getCell(4));

                if (storeCode.contains("合计") || storeName.contains("合计") || productName.contains("合计")) {
                    continue;
                }
                if (storeCode.isEmpty() && productCode.isEmpty() && quantityStr.isEmpty()) {
                    continue;
                }
                parsedRows.add(new ImportRow(i + 1, storeCode, storeName, productCode, productName, quantityStr));
            }
        } catch (Exception e) {
            log.error("[要货导入] Excel文件解析失败", e);
            errors.add(new ImportAggregateResultVO.ImportError(0, "", "", "Excel文件解析失败，请检查文件格式后重试"));
            result.setSuccess(false);
            result.setErrors(errors);
            return result;
        }

        result.setTotalRows(parsedRows.size());
        if (parsedRows.isEmpty()) {
            errors.add(new ImportAggregateResultVO.ImportError(0, "", "", "Excel中无有效数据行"));
            result.setSuccess(false);
            result.setErrors(errors);
            return result;
        }

        Map<String, Product> productCodeMap = new HashMap<>();
        Set<String> productCodes = parsedRows.stream()
                .map(row -> row.productCode)
                .filter(code -> !code.isEmpty())
                .collect(Collectors.toSet());
        if (!productCodes.isEmpty()) {
            List<Product> matchedProducts = productMapper.selectList(
                    new LambdaQueryWrapper<Product>().in(Product::getProductCode, productCodes));
            for (Product product : matchedProducts) {
                productCodeMap.put(product.getProductCode(), product);
            }
        }

        Map<String, MergedImportItem> mergedMap = new LinkedHashMap<>();
        for (ImportRow row : parsedRows) {
            boolean rowValid = true;

            if (row.storeCode.isEmpty()) {
                errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode, "门店编码不能为空"));
                rowValid = false;
            }
            Store store = storeCodeMap.get(row.storeCode);
            if (store == null) {
                errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode,
                        String.format("门店编码 [%s] 在系统中不存在", row.storeCode)));
                rowValid = false;
            }

            if (row.productCode.isEmpty()) {
                errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode, "商品编码不能为空"));
                rowValid = false;
            }
            Product product = productCodeMap.get(row.productCode);
            if (product == null) {
                errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode,
                        String.format("商品编码 [%s] 在系统中不存在", row.productCode)));
                rowValid = false;
            }

            java.math.BigDecimal quantity = null;
            try {
                if (row.quantityStr.isEmpty()) {
                    errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode, "数量不能为空"));
                    rowValid = false;
                } else {
                    quantity = new java.math.BigDecimal(row.quantityStr);
                    if (quantity.compareTo(java.math.BigDecimal.ZERO) <= 0) {
                        errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode, "数量必须大于0"));
                        rowValid = false;
                    }
                }
            } catch (NumberFormatException e) {
                errors.add(new ImportAggregateResultVO.ImportError(row.rowNum, row.storeCode, row.productCode,
                        String.format("数量格式不正确: %s", row.quantityStr)));
                rowValid = false;
            }

            if (!rowValid) continue;

            String key = store.getId() + "_" + product.getId();
            MergedImportItem merged = mergedMap.get(key);
            if (merged == null) {
                merged = new MergedImportItem();
                merged.store = store;
                merged.product = product;
                merged.quantity = quantity;
                mergedMap.put(key, merged);
            } else {
                merged.quantity = merged.quantity.add(quantity);
            }
        }

        if (!errors.isEmpty()) {
            result.setSuccess(false);
            result.setErrors(errors);
            result.setImportedRows(0);
            return result;
        }

        DemandAggregate aggregate = createDemandAggregate();
        result.setAggregateNo(aggregate.getAggregateNo());

        int importedCount = 0;
        for (MergedImportItem merged : mergedMap.values()) {
            DemandAggregateItem item = new DemandAggregateItem();
            item.setAggregateId(aggregate.getId());
            item.setStoreId(merged.store.getId());
            item.setStoreName(merged.store.getStoreName());
            item.setProductId(merged.product.getId());
            item.setProductName(merged.product.getProductName());
            item.setProductCode(merged.product.getProductCode());
            item.setSpecification(merged.product.getSpecification());
            item.setUnit(merged.product.getUnit());
            item.setTotalQuantity(merged.quantity);
            item.setStoreCount(1);
            item.setCategoryName(merged.product.getCategoryName() != null ? merged.product.getCategoryName() : "未分类");
            item.setInquiryStatus(StatusEnum.DemandAggregateStatus.PENDING.getValue());
            demandAggregateItemMapper.insert(item);
            importedCount++;
        }

        result.setSuccess(true);
        result.setImportedRows(importedCount);
        result.setErrors(errors);
        log.info("[要货导入] 导入完成，汇总编号: {}，导入明细数: {}", aggregate.getAggregateNo(), importedCount);
        return result;
    }

    /**
     * 按扩展名创建 Excel 工作簿，xlsx 走 XSSF，其余按 xls 处理
     *
     * @param file 上传文件
     * @return 可读取的 Workbook
     * @throws Exception 读取文件流失败时抛出
     */
    private Workbook createWorkbook(MultipartFile file) throws Exception {
        String filename = file.getOriginalFilename();
        if (filename != null && filename.toLowerCase().endsWith(".xlsx")) {
            return new XSSFWorkbook(file.getInputStream());
        }
        return new HSSFWorkbook(file.getInputStream());
    }

    /**
     * 读取单元格为字符串，数字型整数值去掉小数位，空单元格返回空字符串
     *
     * @param cell 单元格
     * @return 单元格文本
     */
    private String getCellStringValue(Cell cell) {
        if (cell == null) return "";
        return switch (cell.getCellType()) {
            case STRING -> cell.getStringCellValue().trim();
            case NUMERIC -> {
                double val = cell.getNumericCellValue();
                if (val == Math.floor(val) && !Double.isInfinite(val)) {
                    yield String.valueOf((long) val);
                }
                yield String.valueOf(val);
            }
            case BOOLEAN -> String.valueOf(cell.getBooleanCellValue());
            case FORMULA -> {
                try {
                    yield String.valueOf(cell.getNumericCellValue());
                } catch (Exception e) {
                    yield cell.getStringCellValue().trim();
                }
            }
            default -> "";
        };
    }

    private record ImportRow(int rowNum, String storeCode, String storeName, String productCode, String productName, String quantityStr) {}

    private static class MergedImportItem {
        /**
         * 匹配到的门店
         */
        Store store;
        /**
         * 匹配到的商品
         */
        Product product;
        /**
         * 合并后的要货数量
         */
        java.math.BigDecimal quantity;
    }
}
