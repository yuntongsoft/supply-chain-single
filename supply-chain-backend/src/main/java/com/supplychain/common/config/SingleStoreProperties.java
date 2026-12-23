package com.supplychain.common.config;

import lombok.Data;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * 单店版本进程参数
 * 单店发行版把门店档案收敛为一家，业务数据统一落到 store-id 指向的门店
 *
 * @author LiuShengDong
 * @since 2026-12-14
 */
@Data
@Component
@ConfigurationProperties(prefix = "supply-chain.single-store")
public class SingleStoreProperties {

    /** 是否启用单店约束；多店源码复用同一套代码，单店发行版开启 */
    private boolean enabled = false;

    /** 唯一门店的主键，门店档案与全部业务数据都归到这家门店 */
    private Long storeId = 1L;
}
