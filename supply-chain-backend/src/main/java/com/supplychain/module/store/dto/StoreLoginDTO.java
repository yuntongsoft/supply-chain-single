package com.supplychain.module.store.dto;

import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.entity.StoreAccount;
import com.supplychain.module.system.dto.AdminUserDTO;
import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

/**
 * 门店登录响应 DTO
 *
 * @author supply-chain
 * @since 2026-06-08
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "门店登录响应")
public class StoreLoginDTO {

    @Schema(description = "Token")
    private String token;

    @Schema(description = "账号信息")
    private StoreAccount account;

    @Schema(description = "系统账号信息")
    private AdminUserDTO user;

    @Schema(description = "门店信息")
    private Store store;

    @Schema(description = "门店ID")
    private Long storeId;

    @Schema(description = "功能权限编码，用于小程序按钮与入口显隐")
    private List<String> permissions;
}
