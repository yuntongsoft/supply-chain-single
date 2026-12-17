package com.supplychain.module.purchase.vo;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import lombok.Data;

/**
 * 异常提报 VO：门店提报与管理员标记共用同一份入参
 *
 * @author supply-chain
 * @since 2026-06-18
 */
@Data
@Schema(description = "异常提报")
public class AbnormalSubmitVO {

    @NotBlank(message = "异常类型不能为空")
    @Schema(description = "异常类型", requiredMode = Schema.RequiredMode.REQUIRED)
    private String abnormalType;

    @NotBlank(message = "异常描述不能为空")
    @Schema(description = "异常描述", requiredMode = Schema.RequiredMode.REQUIRED)
    private String description;

    @Schema(description = "证据图片(JSON数组)")
    private String evidenceImages;

    @Schema(description = "证据文件(JSON数组)")
    private String evidenceFiles;
}
