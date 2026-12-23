package com.supplychain.module.store.controller.admin;

import cn.dev33.satoken.annotation.SaCheckPermission;
import com.supplychain.common.annotation.OperationLog;
import com.supplychain.common.dto.Result;
import com.supplychain.module.store.dto.StoreProfileDTO;
import com.supplychain.module.store.service.StoreService;
import com.supplychain.module.store.vo.StoreProfileUpdateVO;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 单店资料 Controller
 * 单店版不再维护门店基数，只保留一条门店资料的读取与保存
 *
 * @author LiuShengDong
 * @since 2026-12-14
 */
@RestController
@RequestMapping("/api/admin/store")
@Tag(name = "门店资料")
@RequiredArgsConstructor
public class StoreProfileController {

    private final StoreService storeService;

    /**
     * 单店版这就是「我的门店」，任何登录员工都可读，小程序首页与「我的」都靠它显示门店名；
     * 保存资料仍要 store:profile:edit
     */
    @GetMapping("/profile")
    @Operation(summary = "读取门店资料")
    public Result<StoreProfileDTO> profile() {
        return Result.success(storeService.getProfile());
    }

    @PutMapping("/profile")
    @SaCheckPermission("store:profile:edit")
    @Operation(summary = "保存门店资料")
    @OperationLog(module = "门店资料", operationType = "修改", description = "修改门店资料: #{#vo.storeName}")
    public Result<Void> updateProfile(@Valid @RequestBody StoreProfileUpdateVO vo) {
        storeService.updateProfile(vo);
        return Result.success();
    }
}
