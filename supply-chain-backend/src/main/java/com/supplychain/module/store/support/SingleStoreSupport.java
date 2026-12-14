package com.supplychain.module.store.support;

import cn.dev33.satoken.stp.StpUtil;
import com.supplychain.common.config.SingleStoreProperties;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.store.entity.StoreAccount;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

/**
 * 单店版本的门店边界
 * 单店版所有请求都归到配置的唯一门店，避免请求体里夹带其他门店ID越权读写
 *
 * @author supply-chain
 * @since 2026-12-14
 */
@Component
@RequiredArgsConstructor
public class SingleStoreSupport {

    private final SingleStoreProperties properties;

    public boolean isEnabled() {
        return properties.isEnabled();
    }

    /**
     * 当前会话所属门店：单店版固定为配置门店，多店源码沿用会话里的门店
     */
    public Long currentStoreId() {
        if (properties.isEnabled()) {
            return properties.getStoreId();
        }
        if (StpUtil.isLogin()) {
            Object account = StpUtil.getTokenSession().get("account");
            if (account instanceof StoreAccount storeAccount) {
                return storeAccount.getStoreId();
            }
        }
        return properties.getStoreId();
    }

    /**
     * 校验请求携带的门店与当前门店一致；单店版拒绝任何指向其他门店的写操作
     */
    public void requireStoreId(Long requested) {
        if (!properties.isEnabled() || requested == null) {
            return;
        }
        if (!properties.getStoreId().equals(requested)) {
            throw new BusinessException("STORE_SCOPE_DENIED", "当前版本只能操作本店数据");
        }
    }

    /**
     * 写入前归一门店：未带门店落到唯一门店，带了别的门店直接拒绝。
     * 单店版前端不再选门店，这里兜住空值，避免单据写进空门店
     */
    public Long coerceStoreId(Long requested) {
        if (!properties.isEnabled()) {
            return requested;
        }
        if (requested == null) {
            return properties.getStoreId();
        }
        requireStoreId(requested);
        return requested;
    }
}
