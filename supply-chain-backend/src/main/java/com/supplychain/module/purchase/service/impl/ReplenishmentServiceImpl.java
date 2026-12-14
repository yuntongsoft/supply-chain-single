package com.supplychain.module.purchase.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.supplychain.common.util.DistributedLock;
import com.supplychain.module.product.entity.Product;
import com.supplychain.module.product.entity.ProductSupplierBinding;
import com.supplychain.module.product.mapper.ProductMapper;
import com.supplychain.module.product.mapper.ProductSupplierBindingMapper;
import com.supplychain.module.purchase.dto.ReplenishmentGenerateResultDTO;
import com.supplychain.module.purchase.entity.ReplenishmentPolicy;
import com.supplychain.module.purchase.entity.ReplenishmentSuggestion;
import com.supplychain.module.purchase.mapper.ReplenishmentDataMapper;
import com.supplychain.module.purchase.mapper.ReplenishmentPolicyMapper;
import com.supplychain.module.purchase.mapper.ReplenishmentSuggestionMapper;
import com.supplychain.module.purchase.service.ReplenishmentService;
import com.supplychain.module.purchase.support.ReplenishmentDemandSupport;
import com.supplychain.module.purchase.support.ReplenishmentDemandSupport.Input;
import com.supplychain.module.purchase.support.ReplenishmentDemandSupport.Received;
import com.supplychain.module.purchase.support.ReplenishmentDemandSupport.Result;
import com.supplychain.module.purchase.support.ReplenishmentDemandSupport.StoreProductKey;
import com.supplychain.module.purchase.support.ReplenishmentPolicySupport;
import com.supplychain.module.purchase.support.ReplenishmentPolicySupport.EffectivePolicy;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.StoreMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * 补货建议生成：规则行在锁内一次算完并落库。
 * <p>
 * 锁只护住「算与落库」，一次生成覆盖全部门店；冷却期内的门店商品直接跳过，且不动同日已采纳/已忽略的行。
 *
 * @author supply-chain
 * @since 2026-12-07
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ReplenishmentServiceImpl implements ReplenishmentService {

    private static final String LOCK_KEY = "generateReplenishment";

    private final ReplenishmentDataMapper dataMapper;
    private final ReplenishmentPolicyMapper policyMapper;
    private final ReplenishmentSuggestionMapper suggestionMapper;
    private final StoreMapper storeMapper;
    private final ProductMapper productMapper;
    private final ProductSupplierBindingMapper bindingMapper;
    private final ReplenishmentDemandSupport demandSupport;
    private final ReplenishmentPolicySupport policySupport;
    private final DistributedLock distributedLock;
    private final TransactionTemplate transactionTemplate;

    @Override
    public ReplenishmentGenerateResultDTO generate() {
        return distributedLock.executeWithLock(LOCK_KEY, "补货建议正在生成，请稍后再试", this::run);
    }

    /**
     * 每日 02:20 生成，避开 02:00 的逾期订单检查；多实例只有一个能拿到锁。
     */
    @Scheduled(cron = "0 20 2 * * ?")
    public void generateDaily() {
        boolean executed = distributedLock.tryExecuteWithLock(LOCK_KEY, this::run);
        if (!executed) {
            log.warn("[补货建议] 其他实例正在生成，跳过本次调度");
        }
    }

    private ReplenishmentGenerateResultDTO run() {
        LocalDate asOf = LocalDate.now();
        List<ReplenishmentPolicy> policies = enabledPolicies();
        int maxLookback = maxLookback(policies);

        List<Store> stores = storeMapper.selectList(new LambdaQueryWrapper<Store>()
                .eq(Store::getStatus, "0"));
        Map<Long, Store> storeById = stores.stream()
                .collect(Collectors.toMap(Store::getId, store -> store, (left, right) -> left));
        if (storeById.isEmpty()) {
            return summary(asOf, 0, 0, 0, 0);
        }

        LocalDate windowStart = asOf.minusDays(maxLookback - 1L);
        Map<StoreProductKey, Map<LocalDate, BigDecimal>> dailyNet =
                demandSupport.dailyNet(dataMapper.selectDailyNetQty(windowStart.atStartOfDay(),
                        asOf.plusDays(1).atStartOfDay()));
        if (dailyNet.isEmpty()) {
            return summary(asOf, 0, 0, 0, 0);
        }

        Map<StoreProductKey, BigDecimal> available = demandSupport.availableQty(dataMapper.selectAvailableQty());
        Map<StoreProductKey, BigDecimal> pending = demandSupport.pendingReceipts(dataMapper.selectOpenOrderReceipts());
        Map<StoreProductKey, Received> received = demandSupport.received(dataMapper.selectReceivedRows(windowStart.atStartOfDay()));
        Map<StoreProductKey, LocalDate> firstSale = demandSupport.firstSaleDates(dataMapper.selectFirstSaleDates());
        Map<StoreProductKey, List<Long>> leadSamples = demandSupport.leadSamples(dataMapper.selectLeadTimeSamples());

        Set<StoreProductKey> cooling = policySupport.coolingDown(suggestionMapper.selectList(
                new LambdaQueryWrapper<ReplenishmentSuggestion>()
                        .select(ReplenishmentSuggestion::getStoreId, ReplenishmentSuggestion::getProductId,
                                ReplenishmentSuggestion::getIgnoredUntil)
                        .eq(ReplenishmentSuggestion::getStatus, ReplenishmentSuggestion.STATUS_IGNORED)
                        .gt(ReplenishmentSuggestion::getIgnoredUntil, asOf)), asOf);
        Map<StoreProductKey, ReplenishmentSuggestion> existing = suggestionMapper.selectList(
                        new LambdaQueryWrapper<ReplenishmentSuggestion>()
                                .eq(ReplenishmentSuggestion::getAsOfDate, asOf))
                .stream()
                .collect(Collectors.toMap(key -> new StoreProductKey(key.getStoreId(), key.getProductId()),
                        row -> row, (left, right) -> left));

        Map<Long, Product> products = products(dailyNet.keySet().stream().map(StoreProductKey::productId)
                .distinct().toList());
        Map<Long, List<ProductSupplierBinding>> bindings = bindings(products.keySet());

        List<PlannedRow> plans = new ArrayList<>();
        int coolingSkipped = 0;
        int settledRows = 0;
        List<StoreProductKey> keys = dailyNet.keySet().stream()
                .sorted(Comparator.comparing(StoreProductKey::storeId).thenComparing(StoreProductKey::productId))
                .toList();
        for (StoreProductKey key : keys) {
            Store store = storeById.get(key.storeId());
            Product product = products.get(key.productId());
            if (store == null || product == null || "1".equals(product.getStatus())) {
                continue;
            }
            if (cooling.contains(key)) {
                coolingSkipped++;
                continue;
            }
            ReplenishmentSuggestion today = existing.get(key);
            // 同日已采纳/已忽略的行不被重新生成覆盖：采纳挂在真实要货单上，改回待处理会让门店重复建单
            if (today != null && today.getStatus() != null
                    && today.getStatus() != ReplenishmentSuggestion.STATUS_INSUFFICIENT
                    && today.getStatus() != ReplenishmentSuggestion.STATUS_PENDING) {
                settledRows++;
                continue;
            }
            EffectivePolicy policy = policySupport.resolve(policies, key.storeId(), key.productId(),
                    product.getCategoryId());
            Received period = received.getOrDefault(key, new Received(BigDecimal.ZERO, BigDecimal.ZERO));
            Result result = demandSupport.calculate(Input.builder()
                    .asOfDate(asOf)
                    .lookbackDays(policy.lookbackDays())
                    .reviewDays(policy.reviewDays())
                    .serviceLevel(policy.serviceLevel())
                    .minOrderQty(policy.minOrderQty())
                    .dailyNetQty(dailyNet.get(key))
                    .firstSaleDate(firstSale.get(key))
                    .availableQty(available.getOrDefault(key, BigDecimal.ZERO))
                    .pendingRecvQty(pending.getOrDefault(key, BigDecimal.ZERO))
                    .receivedQty(period.qualified())
                    .damagedQty(period.damaged())
                    .leadDays(demandSupport.resolveLeadDays(bindings.get(key.productId()), leadSamples.get(key)))
                    .build());
            plans.add(new PlannedRow(key, product, result, today));
        }

        int[] saved = {0};
        int[] pendingRows = {0};
        transactionTemplate.executeWithoutResult(status -> {
            for (PlannedRow plan : plans) {
                if (save(plan, asOf) == null) {
                    continue;
                }
                saved[0]++;
                if (plan.result().getStatus() == ReplenishmentSuggestion.STATUS_PENDING
                        && plan.result().getSuggestedQty() != null
                        && plan.result().getSuggestedQty().signum() > 0) {
                    pendingRows[0]++;
                }
            }
        });
        log.info("[补货建议] 生成完成: asOf={}, saved={}, pending={}, coolingSkipped={}, settled={}",
                asOf, saved[0], pendingRows[0], coolingSkipped, settledRows);
        return summary(asOf, saved[0], pendingRows[0], coolingSkipped, settledRows);
    }

    /**
     * 同日覆盖只更新计算列；已采纳/已忽略的行在上游已被排除，这里再按状态条件更新兜一次。
     *
     * @return 行 ID，条件更新未命中（状态被并发改走）时为 null
     */
    private Long save(PlannedRow plan, LocalDate asOf) {
        Result result = plan.result();
        if (plan.existing() == null) {
            ReplenishmentSuggestion row = new ReplenishmentSuggestion();
            row.setAsOfDate(asOf);
            row.setStoreId(plan.key().storeId());
            row.setProductId(plan.key().productId());
            row.setAvgDailyQty(result.getAvgDailyQty());
            row.setDailyStddev(result.getDailyStddev());
            row.setLeadDays(result.getLeadDays());
            row.setAvailableQty(result.getAvailableQty());
            row.setPendingRecvQty(result.getPendingRecvQty());
            row.setReceivedQty(result.getReceivedQty());
            row.setDamagedQty(result.getDamagedQty());
            row.setSafetyQty(result.getSafetyQty());
            row.setSuggestedQty(result.getSuggestedQty());
            row.setStatus(result.getStatus());
            suggestionMapper.insert(row);
            return row.getId();
        }
        LambdaUpdateWrapper<ReplenishmentSuggestion> update = new LambdaUpdateWrapper<ReplenishmentSuggestion>()
                .eq(ReplenishmentSuggestion::getId, plan.existing().getId())
                .in(ReplenishmentSuggestion::getStatus, ReplenishmentSuggestion.STATUS_INSUFFICIENT,
                        ReplenishmentSuggestion.STATUS_PENDING)
                .set(ReplenishmentSuggestion::getAvgDailyQty, result.getAvgDailyQty())
                .set(ReplenishmentSuggestion::getDailyStddev, result.getDailyStddev())
                .set(ReplenishmentSuggestion::getLeadDays, result.getLeadDays())
                .set(ReplenishmentSuggestion::getAvailableQty, result.getAvailableQty())
                .set(ReplenishmentSuggestion::getPendingRecvQty, result.getPendingRecvQty())
                .set(ReplenishmentSuggestion::getReceivedQty, result.getReceivedQty())
                .set(ReplenishmentSuggestion::getDamagedQty, result.getDamagedQty())
                .set(ReplenishmentSuggestion::getSafetyQty, result.getSafetyQty())
                .set(ReplenishmentSuggestion::getSuggestedQty, result.getSuggestedQty())
                .set(ReplenishmentSuggestion::getStatus, result.getStatus());
        return suggestionMapper.update(null, update) > 0 ? plan.existing().getId() : null;
    }

    private List<ReplenishmentPolicy> enabledPolicies() {
        try {
            return policyMapper.selectList(new LambdaQueryWrapper<ReplenishmentPolicy>()
                    .eq(ReplenishmentPolicy::getEnabled, 1));
        } catch (Exception e) {
            // 表未迁移时不阻断规则建议：全部按默认参数计算
            log.warn("[补货建议] 读取策略失败，按默认参数生成: {}", e.toString());
            return List.of();
        }
    }

    private int maxLookback(List<ReplenishmentPolicy> policies) {
        int max = ReplenishmentPolicySupport.DEFAULT_LOOKBACK_DAYS;
        for (ReplenishmentPolicy policy : policies) {
            Integer lookback = policy.getLookbackDays();
            if (lookback != null && lookback > max) {
                max = lookback;
            }
        }
        return max;
    }

    private Map<Long, Product> products(List<Long> productIds) {
        if (productIds.isEmpty()) {
            return Collections.emptyMap();
        }
        return productMapper.selectBatchIds(productIds).stream()
                .collect(Collectors.toMap(Product::getId, product -> product, (left, right) -> left));
    }

    private Map<Long, List<ProductSupplierBinding>> bindings(Set<Long> productIds) {
        if (productIds.isEmpty()) {
            return Collections.emptyMap();
        }
        Map<Long, List<ProductSupplierBinding>> result = new LinkedHashMap<>();
        for (ProductSupplierBinding binding : bindingMapper.selectList(
                new LambdaQueryWrapper<ProductSupplierBinding>()
                        .in(ProductSupplierBinding::getProductId, productIds)
                        .eq(ProductSupplierBinding::getStatus, "0"))) {
            result.computeIfAbsent(binding.getProductId(), id -> new ArrayList<>()).add(binding);
        }
        return result;
    }

    private ReplenishmentGenerateResultDTO summary(LocalDate asOf, int suggestionCount, int pendingCount,
                                                   int coolingSkipped, int settledRows) {
        return ReplenishmentGenerateResultDTO.builder()
                .asOfDate(asOf)
                .suggestionCount(suggestionCount)
                .pendingCount(pendingCount)
                .coolingSkipped(coolingSkipped)
                .settledRows(settledRows)
                .build();
    }

    private record PlannedRow(StoreProductKey key, Product product, Result result,
                              ReplenishmentSuggestion existing) {
    }
}
