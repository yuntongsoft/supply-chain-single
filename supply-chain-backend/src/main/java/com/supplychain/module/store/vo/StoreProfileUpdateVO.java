package com.supplychain.module.store.vo;

import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Data;

/**
 * 单店资料更新请求 VO
 *
 * @author supply-chain
 * @since 2026-12-14
 */
@Data
@Schema(description = "单店资料更新请求")
public class StoreProfileUpdateVO {

    @NotBlank(message = "门店名称不能为空")
    @Size(max = 100, message = "门店名称不能超过 100 个字符")
    @Schema(description = "门店名称", required = true)
    private String storeName;

    @Size(max = 200, message = "门店地址不能超过 200 个字符")
    @Schema(description = "门店地址")
    private String address;

    @Size(max = 50, message = "联系人不能超过 50 个字符")
    @Schema(description = "联系人")
    private String contactName;

    @Size(max = 20, message = "联系电话不能超过 20 个字符")
    @Schema(description = "联系电话")
    private String contactPhone;

    @Size(max = 500, message = "备注不能超过 500 个字符")
    @Schema(description = "备注")
    private String remark;
}
