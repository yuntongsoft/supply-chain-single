package com.supplychain.module.store.support;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.supplychain.common.config.SingleStoreProperties;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.StoreMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.stereotype.Component;

/**
 * 单店版启动自检
 * 门店基数在运行期不再由界面维护，启动时确认库里只有配置的那一家，否则直接拒绝启动
 *
 * @author supply-chain
 * @since 2026-12-14
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class SingleStoreStartupCheck implements ApplicationRunner {

    private final SingleStoreProperties properties;
    private final StoreMapper storeMapper;

    @Override
    public void run(ApplicationArguments args) {
        if (!properties.isEnabled()) {
            return;
        }
        Long configuredId = properties.getStoreId();
        Store store = configuredId == null ? null : storeMapper.selectById(configuredId);
        if (store == null) {
            throw new IllegalStateException("单店版启动失败：未找到配置的门店 store-id=" + configuredId
                    + "，请先执行单店基线脚本 supply_chain.sql");
        }
        Long count = storeMapper.selectCount(new LambdaQueryWrapper<Store>());
        if (count == null || count == 0) {
            throw new IllegalStateException("单店版启动失败：门店表为空");
        }
        if (count > 1) {
            throw new IllegalStateException("单店版启动失败：检测到 " + count + " 家门店，单店版只允许一家");
        }
        log.info("[单店版] 门店校验通过，storeId={}, storeName={}", store.getId(), store.getStoreName());
    }
}
