package com.supplychain.module.system.vo;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.Data;

import jakarta.validation.constraints.NotBlank;

/**
 * 管理员登录请求 VO
 *
 * @author LiuShengDong
 * @since 2026-05-29
 */
@Data
@Schema(description = "管理员登录请求")
public class AdminLoginVO {

    @NotBlank(message = "用户名不能为空")
    @Schema(description = "用户名", required = true)
    private String username;

    @NotBlank(message = "密码不能为空")
    @Schema(description = "密码", required = true)
    private String password;

    @Schema(description = "登录客户端：web-管理后台（缺省）、miniapp-小程序；只影响会话设备与日志归因，不参与授权")
    private String client;
}
