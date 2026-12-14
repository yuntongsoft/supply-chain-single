package com.supplychain.module.store.controller.store;

import cn.dev33.satoken.stp.StpUtil;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.dto.NotificationPreferenceVO;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.common.enums.ReceiverTypeEnum;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.module.system.entity.SysNotification;
import com.supplychain.module.system.entity.SysUser;
import com.supplychain.module.system.mapper.SysUserMapper;
import com.supplychain.module.system.service.SysNotificationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 门店小程序端 - 消息通知 Controller
 *
 * @author supply-chain
 * @since 2026-06-26
 */
@Slf4j
@RestController
@RequestMapping("/api/store/notification")
@Tag(name = "门店端消息通知")
@RequiredArgsConstructor
public class StoreNotificationController {

    /** 系统通知服务，负责通知分页查询与已读状态维护 */
    private final SysNotificationService sysNotificationService;
    /** 系统账号 Mapper，用于读取和更新当前账号的通知偏好 */
    private final SysUserMapper sysUserMapper;

    @GetMapping("/list")
    @Operation(summary = "门店消息列表")
    public Result<PageResult<SysNotification>> list(@Valid PageParam param,
                                                    @RequestParam(required = false) String notifyType,
                                                    @RequestParam(required = false) Boolean unreadOnly) {
        Long receiverId = getCurrentAccountId();

        // 门店接收者类型为 0
        return Result.success(sysNotificationService.page(param, ReceiverTypeEnum.STORE.getCode(), receiverId, notifyType, unreadOnly,null,null));
    }

    @PostMapping("/{id}/read")
    @Operation(summary = "标记已读")
    public Result<Void> markRead(@PathVariable Long id) {
        Long receiverId = getCurrentAccountId();
        sysNotificationService.markRead(id, receiverId);
        return Result.success();
    }

    @GetMapping("/unread-count")
    @Operation(summary = "未读消息数")
    public Result<Long> unreadCount() {
        Long receiverId = getCurrentAccountId();
        return Result.success(sysNotificationService.countUnread(ReceiverTypeEnum.STORE.getCode(), receiverId));
    }

    @PostMapping("/read-all")
    @Operation(summary = "全部标记已读")
    public Result<Void> readAll() {
        Long receiverId = getCurrentAccountId();
        sysNotificationService.markAllRead(receiverId, ReceiverTypeEnum.STORE.getCode());
        return Result.success();
    }

    // 通知偏好

    @GetMapping("/preference")
    @Operation(summary = "获取通知偏好")
    public Result<Map<String, Object>> getPreference() {
        SysUser user = sysUserMapper.selectById(StpUtil.getLoginIdAsLong());
        if (user == null) throw new BusinessException("未登录或登录已过期");
        String enabled = user.getNotificationEnabled() != null ? user.getNotificationEnabled() : StatusEnum.CommontStatus.ENABLED.getValue();
        return Result.success(Map.of("notificationEnabled", enabled));
    }

    @PostMapping("/preference")
    @Operation(summary = "更新通知偏好")
    public Result<Void> updatePreference(@Valid @RequestBody NotificationPreferenceVO body) {
        Long userId = StpUtil.getLoginIdAsLong();
        String enabled = body.getNotificationEnabled();
        SysUser update = new SysUser();
        update.setId(userId);
        update.setNotificationEnabled(enabled);
        sysUserMapper.updateById(update);
        log.info("门店通知偏好更新: userId={}, enabled={}", userId, enabled);
        return Result.success();
    }

    /**
     * 当前登录账号 ID；单店版门店接收者与系统账号同源
     */
    private Long getCurrentAccountId() {
        return StpUtil.getLoginIdAsLong();
    }
}
