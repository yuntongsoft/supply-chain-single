package com.supplychain.module.supplier.controller.supplier;

import com.supplychain.common.dto.NotificationPreferenceVO;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.common.enums.ReceiverTypeEnum;
import com.supplychain.common.util.LoginUserUtil;
import com.supplychain.module.system.entity.SysNotification;
import com.supplychain.module.system.service.SysNotificationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 供应商小程序端 - 消息通知 Controller
 *
 * <p>与员工端 /api/admin/system/notification 的自助接口同构，只是收件人换成供应商账号。
 *
 * @author supply-chain
 * @since 2026-07-08
 */
@Slf4j
@RestController
@RequestMapping("/api/supplier/notification")
@Tag(name = "供应商端消息通知")
@RequiredArgsConstructor
public class SupplierNotificationController {

    /** 系统通知服务，负责通知分页查询、已读状态与通知偏好 */
    private final SysNotificationService sysNotificationService;

    @GetMapping("/list")
    @Operation(summary = "供应商消息列表")
    public Result<PageResult<SysNotification>> list(@Valid PageParam param) {
        return Result.success(sysNotificationService.page(param, ReceiverTypeEnum.SUPPLIER.getCode(),
                currentAccountId(), null, null, null));
    }

    @PostMapping("/{id}/read")
    @Operation(summary = "标记已读")
    public Result<Void> markRead(@PathVariable Long id) {
        sysNotificationService.markRead(id, ReceiverTypeEnum.SUPPLIER.getCode(), currentAccountId());
        return Result.success();
    }

    @GetMapping("/unread-count")
    @Operation(summary = "未读消息数")
    public Result<Long> unreadCount() {
        return Result.success(sysNotificationService.countUnread(ReceiverTypeEnum.SUPPLIER.getCode(), currentAccountId()));
    }

    @PostMapping("/read-all")
    @Operation(summary = "全部标记已读")
    public Result<Integer> readAll() {
        return Result.success(sysNotificationService.markAllRead(ReceiverTypeEnum.SUPPLIER.getCode(),
                currentAccountId(), null, null));
    }

    // 通知偏好

    @GetMapping("/preference")
    @Operation(summary = "获取通知偏好")
    public Result<Map<String, Object>> getPreference() {
        return Result.success(Map.of("notificationEnabled",
                sysNotificationService.notificationEnabled(ReceiverTypeEnum.SUPPLIER.getCode(), currentAccountId())));
    }

    @PostMapping("/preference")
    @Operation(summary = "更新通知偏好")
    public Result<Void> updatePreference(@Valid @RequestBody NotificationPreferenceVO body) {
        sysNotificationService.updateNotificationEnabled(ReceiverTypeEnum.SUPPLIER.getCode(),
                currentAccountId(), body.getNotificationEnabled());
        return Result.success();
    }

    /**
     * 当前登录的供应商账号ID，员工凭证取不到时直接拒绝
     */
    private Long currentAccountId() {
        return LoginUserUtil.getSupplierAccountId();
    }
}
