package com.supplychain.module.system.controller.admin;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.common.annotation.OperationLog;
import com.supplychain.common.dto.NotificationPreferenceVO;
import com.supplychain.common.dto.PageParam;
import com.supplychain.common.dto.PageResult;
import com.supplychain.common.dto.Result;
import com.supplychain.common.enums.ReceiverTypeEnum;
import com.supplychain.common.util.LoginUserUtil;
import com.supplychain.module.system.entity.SysNotification;
import com.supplychain.module.system.service.SysNotificationService;
import com.supplychain.module.system.vo.AdminSendNoticeVO;
import com.supplychain.module.system.vo.SysNotificationQueryVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * 管理后台 - 系统消息 Controller
 *
 * <p>两类接口共用一张消息表：/list 与 /send-notice 是带权限码的管理动作，看的是全量投递记录；
 * /my-list 及已读、偏好是收件人自助接口，只看得到发给自己的行，因此不挂功能权限码——
 * 小程序端的员工没有 system:message:view 也要能看自己的消息。
 *
 * @author supply-chain
 * @since 2026-06-12
 */
@Slf4j
@RestController
@RequestMapping("/api/admin/system/notification")
@Tag(name = "系统消息管理")
@RequiredArgsConstructor
public class SysNotificationController {

    /** 消息服务，负责消息查询、已读标记与发送 */
    private final SysNotificationService sysNotificationService;

    // 管理端：全量查看与发送

    @GetMapping("/list")
    @SaCheckPermission("system:message:view")
    @Operation(summary = "消息列表（全量投递记录）")
    public Result<PageResult<SysNotification>> list(@Valid PageParam param,
                                                    @ModelAttribute SysNotificationQueryVO queryVO) {
        PageResult<SysNotification> result = sysNotificationService.page(param, null, null,
                queryVO.getNotifyType(), queryVO.getIsRead(), queryVO.getKeyword());
        // 填充接收人信息
        sysNotificationService.enrichWithReceiverInfo(result.getRecords());
        return Result.success(result);
    }

    @PostMapping("/send-notice")
    @SaCheckPermission("system:message:send")
    @Operation(summary = "发送通知（管理后台简化接口）")
    @OperationLog(module = "消息管理", operationType = "发送通知", description = "发送通知: #{#vo.title}")
    public Result<Void> sendNotice(@Valid @RequestBody AdminSendNoticeVO vo) {
        sysNotificationService.sendNotice(vo);
        return Result.success();
    }

    // 收件人自助：只看得到发给自己的消息

    @GetMapping("/my-list")
    @Operation(summary = "我的消息列表")
    public Result<PageResult<SysNotification>> myList(@Valid PageParam param) {
        return Result.success(sysNotificationService.page(param, ReceiverTypeEnum.STORE.getCode(),
                LoginUserUtil.getUserId(), null, null, null));
    }

    @GetMapping("/unread-count")
    @Operation(summary = "我的未读消息数")
    public Result<Long> unreadCount() {
        return Result.success(sysNotificationService.countUnread(ReceiverTypeEnum.STORE.getCode(),
                LoginUserUtil.getUserId()));
    }

    @PostMapping("/{id}/read")
    @Operation(summary = "标记我的单条消息已读")
    public Result<Void> read(@PathVariable Long id) {
        sysNotificationService.markRead(id, ReceiverTypeEnum.STORE.getCode(), LoginUserUtil.getUserId());
        return Result.success();
    }

    @PostMapping("/read-all")
    @Operation(summary = "我的消息全部标记已读")
    public Result<Integer> readAll() {
        return Result.success(sysNotificationService.markAllRead(ReceiverTypeEnum.STORE.getCode(),
                LoginUserUtil.getUserId(), null, null));
    }

    @GetMapping("/preference")
    @Operation(summary = "获取我的通知偏好")
    public Result<Map<String, Object>> getPreference() {
        String enabled = sysNotificationService.notificationEnabled(ReceiverTypeEnum.STORE.getCode(),
                LoginUserUtil.getUserId());
        return Result.success(Map.of("notificationEnabled", enabled));
    }

    @PostMapping("/preference")
    @Operation(summary = "更新我的通知偏好")
    public Result<Void> updatePreference(@Valid @RequestBody NotificationPreferenceVO body) {
        sysNotificationService.updateNotificationEnabled(ReceiverTypeEnum.STORE.getCode(),
                LoginUserUtil.getUserId(), body.getNotificationEnabled());
        return Result.success();
    }
}
