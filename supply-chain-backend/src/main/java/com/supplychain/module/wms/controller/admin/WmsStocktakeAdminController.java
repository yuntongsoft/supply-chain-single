package com.supplychain.module.wms.controller.admin;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.common.annotation.OperationLog;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.module.wms.dto.WmsStocktakeOrderDTO;
import com.supplychain.module.wms.service.WmsStocktakeService;
import com.supplychain.module.wms.vo.WmsStocktakeAuditVO;
import com.supplychain.module.wms.vo.WmsStocktakeCountVO;
import com.supplychain.module.wms.vo.WmsStocktakeQueryVO;
import com.supplychain.module.wms.vo.WmsStocktakeSaveVO;
import com.supplychain.module.wms.vo.WmsStocktakeSubmitVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 盘点单 Controller
 * 管理后台与门店小程序共用这一组接口：门店现场登记与全盘补录从两端都能提，
 * 发起渠道按会话来源落 source_type，差异审核只看 wmsStocktake:audit
 *
 * @author supply-chain
 * @since 2026-11-21
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/wms/stocktake")
@Tag(name = "盘点单登记与审核")
@SaCheckPermission("wmsStocktake:view")
@RequiredArgsConstructor
public class WmsStocktakeAdminController {

    private final WmsStocktakeService wmsStocktakeService;

    @GetMapping("/list")
    @Operation(summary = "盘点单列表")
    public Result<PageResult<WmsStocktakeOrderDTO>> list(@Valid PageParam param, WmsStocktakeQueryVO query) {
        return Result.success(wmsStocktakeService.pageStocktake(param, query));
    }

    @GetMapping("/{id}")
    @Operation(summary = "盘点单详情")
    public Result<WmsStocktakeOrderDTO> detail(@PathVariable Long id) {
        return Result.success(wmsStocktakeService.detail(id));
    }

    @PostMapping("/create")
    @SaCheckPermission("wmsStocktake:create")
    @Operation(summary = "登记盘点单；发起渠道按会话来源记录")
    @OperationLog(module = "盘点单", operationType = "新增", description = "登记盘点单")
    public Result<Long> create(@RequestBody WmsStocktakeSaveVO saveVO) {
        return Result.success(wmsStocktakeService.create(saveVO));
    }

    @PostMapping("/{id}/save")
    @SaCheckPermission("wmsStocktake:create")
    @Operation(summary = "保存全盘实盘数量，可分批续录")
    @OperationLog(module = "盘点单", operationType = "修改", description = "保存全盘清点，ID: #{#id}")
    public Result<Void> saveCount(@PathVariable Long id, @RequestBody WmsStocktakeCountVO countVO) {
        wmsStocktakeService.saveCount(id, countVO);
        return Result.success();
    }

    @PostMapping("/{id}/submit")
    @SaCheckPermission("wmsStocktake:create")
    @Operation(summary = "提交全盘结果等待审核，有未盘项时需带 confirmMissed")
    @OperationLog(module = "盘点单", operationType = "提交", description = "提交全盘结果，ID: #{#id}")
    public Result<Void> submit(@PathVariable Long id,
                               @RequestBody(required = false) WmsStocktakeSubmitVO submitVO) {
        wmsStocktakeService.submit(id, submitVO);
        return Result.success();
    }

    @PostMapping("/{id}/audit")
    @SaCheckPermission("wmsStocktake:audit")
    @Operation(summary = "审核盘点单")
    @OperationLog(module = "盘点单", operationType = "审核", description = "审核盘点单，ID: #{#id}")
    public Result<Void> audit(@PathVariable Long id, @RequestBody WmsStocktakeAuditVO auditVO) {
        wmsStocktakeService.audit(id, auditVO);
        return Result.success();
    }

    @PostMapping("/{id}/cancel")
    @SaCheckPermission("wmsStocktake:cancel")
    @Operation(summary = "作废盘点中或待审核的盘点单")
    @OperationLog(module = "盘点单", operationType = "作废", description = "作废盘点单，ID: #{#id}")
    public Result<Void> cancel(@PathVariable Long id) {
        wmsStocktakeService.cancel(id);
        return Result.success();
    }
}
