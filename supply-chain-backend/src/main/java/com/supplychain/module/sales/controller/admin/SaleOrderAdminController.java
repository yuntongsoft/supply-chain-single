package com.supplychain.module.sales.controller.admin;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.common.annotation.OperationLog;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.module.sales.dto.SaleOrderDTO;
import com.supplychain.module.sales.service.SaleOrderService;
import com.supplychain.module.sales.vo.SaleImportMappingVO;
import com.supplychain.module.sales.vo.SaleImportPreviewVO;
import com.supplychain.module.sales.vo.SaleImportResultVO;
import com.supplychain.module.sales.vo.SaleOrderQueryVO;
import com.supplychain.module.sales.vo.SaleOrderSaveVO;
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
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

/**
 * 销售单 Controller
 * 管理后台与门店小程序共用这一组接口：查看、登记（门店登记或后台补录）、导入外部销售数据、作废错单
 *
 * @author LiuShengDong
 * @since 2026-11-29
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/sales/order")
@Tag(name = "销售单登记、导入与作废")
@SaCheckPermission("saleOrder:view")
@RequiredArgsConstructor
public class SaleOrderAdminController {

    private final SaleOrderService saleOrderService;

    @GetMapping("/list")
    @Operation(summary = "销售单列表")
    public Result<PageResult<SaleOrderDTO>> list(@Valid PageParam param, SaleOrderQueryVO query) {
        return Result.success(saleOrderService.pageSales(param, query));
    }

    @GetMapping("/{id}")
    @Operation(summary = "销售单详情")
    public Result<SaleOrderDTO> detail(@PathVariable Long id) {
        return Result.success(saleOrderService.detail(id));
    }

    @PostMapping("/create")
    @SaCheckPermission("saleOrder:create")
    @Operation(summary = "登记销售单，提交即出库；录入渠道按会话来源记录门店登记或后台补录")
    @OperationLog(module = "销售单", operationType = "新增", description = "登记销售单")
    public Result<Long> create(@RequestBody SaleOrderSaveVO saveVO) {
        return Result.success(saleOrderService.create(saveVO));
    }

    @PostMapping("/{id}/cancel")
    @SaCheckPermission("saleOrder:cancel")
    @Operation(summary = "作废销售单并回滚库存")
    @OperationLog(module = "销售单", operationType = "作废", description = "作废销售单，ID: #{#id}")
    public Result<Void> cancel(@PathVariable Long id) {
        saleOrderService.cancel(id);
        return Result.success();
    }

    @PostMapping("/import/preview")
    @SaCheckPermission("saleOrder:import")
    @Operation(summary = "预检 Excel 表头映射与待修正行，不写业务表")
    public Result<SaleImportPreviewVO> previewImport(@RequestParam("file") MultipartFile file) {
        return Result.success(saleOrderService.previewImport(file));
    }

    @PostMapping("/import")
    @SaCheckPermission("saleOrder:import")
    @Operation(summary = "Excel 导入销售单，同一外部单号合并为一张单")
    @OperationLog(module = "销售单", operationType = "导入", description = "Excel 导入销售单")
    public Result<SaleImportResultVO> importSales(@RequestParam("file") MultipartFile file,
                                                  @RequestPart(value = "mapping", required = false)
                                                  SaleImportMappingVO mapping) {
        return Result.success(saleOrderService.importSales(file, mapping));
    }
}
