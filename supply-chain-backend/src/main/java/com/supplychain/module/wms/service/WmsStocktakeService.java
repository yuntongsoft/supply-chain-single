package com.supplychain.module.wms.service;

import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.module.wms.vo.WmsStocktakeAuditVO;
import com.supplychain.module.wms.vo.WmsStocktakeCountVO;
import com.supplychain.module.wms.dto.WmsStocktakeOrderDTO;
import com.supplychain.module.wms.vo.WmsStocktakeSaveVO;
import com.supplychain.module.wms.vo.WmsStocktakeSubmitVO;
import com.supplychain.module.wms.vo.WmsStocktakeQueryVO;

/**
 * 盘点单 Service 接口
 *
 * @author supply-chain
 * @since 2026-11-21
 */
public interface WmsStocktakeService {

    /**
     * 分页查询盘点单，单店版恒定按配置门店过滤
     *
     * @param param 分页参数
     * @param query 过滤条件
     * @return 盘点单分页结果
     */
    PageResult<WmsStocktakeOrderDTO> pageStocktake(PageParam param, WmsStocktakeQueryVO query);

    /**
     * 盘点单详情
     *
     * @param id 盘点单ID
     * @return 盘点单及明细
     */
    WmsStocktakeOrderDTO detail(Long id);

    /**
     * 登记盘点单：抽盘直接进入待审核；全盘按门店仓在库商品生成明细并停留在盘点中，
     * 由门店分批补录实盘数量后再提交
     *
     * @param saveVO 盘点单入参，sourceType 标明录入渠道（门店 store、后台 manual）
     * @return 盘点单ID
     */
    Long create(WmsStocktakeSaveVO saveVO);

    /**
     * 全盘补录实盘数量：可分批保存，支持追加商品，单据保持盘点中
     *
     * @param id      盘点单ID
     * @param countVO 本次保存的实盘行
     */
    void saveCount(Long id, WmsStocktakeCountVO countVO);

    /**
     * 全盘提交审核：仍有未盘项时须确认按账面保留，提交后进入待审核
     *
     * @param id       盘点单ID
     * @param submitVO 提交入参
     */
    void submit(Long id, WmsStocktakeSubmitVO submitVO);

    /**
     * 审核盘点单：通过则按审核时的实时库存调整账存并生成盘盈盘亏流水，驳回则只改状态
     *
     * @param id       盘点单ID
     * @param auditVO 审核结果与意见
     */
    void audit(Long id, WmsStocktakeAuditVO auditVO);

    /**
     * 作废盘点中或待审核的盘点单，门店撤回与后台作废共用；已生效单据不在此出口，需重新盘点冲回
     *
     * @param id 盘点单ID
     */
    void cancel(Long id);
}
