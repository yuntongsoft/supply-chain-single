package com.supplychain.module.wms.controller.admin;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.common.annotation.OperationLog;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.module.file.service.FileUploadInfoService;
import com.supplychain.module.wms.dto.WmsOutboundOrderDTO;
import com.supplychain.module.wms.service.WmsOutboundService;
import com.supplychain.module.wms.vo.WmsOutboundAuditVO;
import com.supplychain.module.wms.vo.WmsOutboundQueryVO;
import com.supplychain.module.wms.vo.WmsOutboundSaveVO;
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
import org.springframework.web.bind.annotation.RestController;

/**
 * 出库单 Controller
 * 管理后台与门店小程序共用这一组接口：发起渠道按会话来源落 source_type，
 * 门店报损、领用、其他出库从两端都能提，采购退货只认管理后台（web 会话）发起
 *
 * @author supply-chain
 * @since 2026-11-19
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/wms/outbound")
@Tag(name = "出库单登记与审核")
@SaCheckPermission("wmsOutbound:view")
@RequiredArgsConstructor
public class WmsOutboundAdminController {

    private final WmsOutboundService wmsOutboundService;
    private final FileUploadInfoService fileUploadService;

    @GetMapping("/list")
    @Operation(summary = "出库单列表")
    public Result<PageResult<WmsOutboundOrderDTO>> list(@Valid PageParam param, WmsOutboundQueryVO query) {
        return Result.success(wmsOutboundService.pageOutbound(param, query));
    }

    @GetMapping("/{id}")
    @Operation(summary = "出库单详情")
    public Result<WmsOutboundOrderDTO> detail(@PathVariable Long id) {
        return Result.success(wmsOutboundService.detail(id));
    }

    @PostMapping("/create")
    @SaCheckPermission("wmsOutbound:create")
    @Operation(summary = "登记出库单，提交即进入待审核；发起渠道按会话来源记录")
    @OperationLog(module = "出库单", operationType = "新增", description = "登记出库单")
    public Result<Long> create(@RequestBody WmsOutboundSaveVO saveVO) {
        return Result.success(wmsOutboundService.create(saveVO));
    }

    @PostMapping("/{id}/audit")
    @SaCheckPermission("wmsOutbound:audit")
    @Operation(summary = "审核出库单")
    @OperationLog(module = "出库单", operationType = "审核", description = "审核出库单，ID: #{#id}")
    public Result<Void> audit(@PathVariable Long id, @RequestBody WmsOutboundAuditVO auditVO) {
        wmsOutboundService.audit(id, auditVO);
        return Result.success();
    }

    @PostMapping("/{id}/cancel")
    @SaCheckPermission("wmsOutbound:cancel")
    @Operation(summary = "作废出库单，已出库单据反向冲销库存")
    @OperationLog(module = "出库单", operationType = "作废", description = "作废出库单，ID: #{#id}")
    public Result<Void> cancel(@PathVariable Long id) {
        wmsOutboundService.cancel(id);
        return Result.success();
    }

    @GetMapping("/material/getFilePreviewUrl")
    @Operation(summary = "获取出库凭证预览地址，只放开登记在该单凭证里的文件")
    public Result<String> getFilePreviewUrl(@RequestParam Long orderId, @RequestParam Long id) {
        if (!wmsOutboundService.canAccessEvidence(orderId, id)) {
            throw new BusinessException("FILE_ACCESS_DENIED", "无权访问该文件");
        }
        return Result.success(fileUploadService.getFilePreviewUrl(id));
    }
}
