package com.supplychain.module.store.service;

import com.supplychain.module.store.dto.StoreProfileDTO;
import com.supplychain.module.store.vo.StoreProfileUpdateVO;

/**
 * 单店资料 Service 接口
 *
 * @author LiuShengDong
 * @since 2026-06-17
 */
public interface StoreService {

    /**
     * 读取唯一门店资料
     */
    StoreProfileDTO getProfile();

    /**
     * 更新唯一门店资料
     */
    void updateProfile(StoreProfileUpdateVO vo);
}
