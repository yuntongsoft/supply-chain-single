package com.supplychain.module.store.service.impl;

import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.store.dto.StoreProfileDTO;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.service.StoreService;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.store.vo.StoreProfileUpdateVO;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 单店资料 Service 实现
 * 单店版门店档案固定一家，只读写配置门店的基本信息
 *
 * @author LiuShengDong
 * @since 2026-06-15
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class StoreServiceImpl implements StoreService {

    private final StoreMapper storeMapper;
    private final SingleStoreSupport singleStoreSupport;

    @Override
    public StoreProfileDTO getProfile() {
        Store store = requireStore();
        return StoreProfileDTO.builder()
                .id(store.getId())
                .storeCode(store.getStoreCode())
                .storeName(store.getStoreName())
                .address(store.getAddress())
                .contactName(store.getContactName())
                .contactPhone(store.getContactPhone())
                .status(store.getStatus())
                .remark(store.getRemark())
                .build();
    }

    @Override
    @Transactional(rollbackFor = Exception.class)
    public void updateProfile(StoreProfileUpdateVO vo) {
        Store store = requireStore();
        Store update = new Store();
        update.setId(store.getId());
        update.setStoreName(vo.getStoreName());
        update.setAddress(vo.getAddress());
        update.setContactName(vo.getContactName());
        update.setContactPhone(vo.getContactPhone());
        update.setRemark(vo.getRemark());
        storeMapper.updateById(update);
        log.info("[门店资料] 门店ID: {} 资料已更新", store.getId());
    }

    private Store requireStore() {
        Store store = storeMapper.selectById(singleStoreSupport.currentStoreId());
        if (store == null) {
            throw new BusinessException("STORE_NOT_FOUND", "门店不存在");
        }
        return store;
    }
}
