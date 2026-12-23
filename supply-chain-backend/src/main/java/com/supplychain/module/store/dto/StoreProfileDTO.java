package com.supplychain.module.store.dto;

import io.swagger.v3.oas.annotations.media.Schema;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 单店资料 DTO
 *
 * @author LiuShengDong
 * @since 2026-12-14
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Schema(description = "单店资料")
public class StoreProfileDTO {

    @Schema(description = "门店ID")
    private Long id;

    @Schema(description = "门店编码")
    private String storeCode;

    @Schema(description = "门店名称")
    private String storeName;

    @Schema(description = "门店地址")
    private String address;

    @Schema(description = "联系人")
    private String contactName;

    @Schema(description = "联系电话")
    private String contactPhone;

    @Schema(description = "门店状态：0-启用 1-禁用")
    private String status;

    @Schema(description = "备注")
    private String remark;
}
