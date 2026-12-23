package com.supplychain.module.purchase.service;

import com.supplychain.module.purchase.dto.ReplenishmentGenerateResultDTO;

/**
 * 补货建议生成：按库存、在途与近期待办需求算出建议行，生成与忽略都落在这个模块。
 *
 * @author LiuShengDong
 * @since 2026-12-07
 */
public interface ReplenishmentService {

    /**
     * 管理端手动生成，与每日定时任务共用同一把锁；锁被占用时直接报「正在生成」。
     */
    ReplenishmentGenerateResultDTO generate();
}
