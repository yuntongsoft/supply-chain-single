package com.supplychain.module.purchase.controller.admin;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.common.annotation.OperationLog;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.module.purchase.dto.PendingReceivingOrderDTO;
import com.supplychain.module.purchase.dto.ReceivingRecordDTO;
import com.supplychain.module.purchase.service.ReceivingService;
import com.supplychain.module.purchase.vo.ReceivingConfirmVO;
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

import java.util.List;

/**
 * 收货管理 Controller：管理后台与小程序共用同一份收货接口面，
 * 能不能收货由角色权限码决定，不按访问端区分
 *
 * @author LiuShengDong
 * @since 2026-12-15
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/receiving")
@SaCheckPermission("purchaseOrder:view")
@Tag(name = "收货管理")
@RequiredArgsConstructor
public class ReceivingController {

    /**
     * 收货服务，负责待收货列表、确认收货与收货记录查询
     */
    private final ReceivingService receivingService;

    @GetMapping("/pending-list")
    @Operation(summary = "待收货列表")
    public Result<PageResult<PendingReceivingOrderDTO>> pendingList(@Valid PageParam param,
                                                                    @RequestParam(required = false) String status) {
        return Result.success(receivingService.pendingPage(param, status));
    }

    @GetMapping("/{orderId}/records")
    @Operation(summary = "采购单收货记录")
    public Result<List<ReceivingRecordDTO>> records(@PathVariable Long orderId) {
        return Result.success(receivingService.listByOrder(orderId));
    }

    @PostMapping("/{orderId}/confirm")
    @SaCheckPermission("purchaseOrder:receive")
    @Operation(summary = "确认收货")
    @OperationLog(module = "采购管理", operationType = "确认收货", description = "确认收货，订单ID: #{#orderId}")
    public Result<Void> confirm(@PathVariable Long orderId, @Valid @RequestBody ReceivingConfirmVO vo) {
        log.info("[确认收货] 订单ID: {}, 明细数: {}", orderId, vo.getItems() == null ? 0 : vo.getItems().size());
        receivingService.confirm(orderId, vo);
        return Result.success();
    }
}
