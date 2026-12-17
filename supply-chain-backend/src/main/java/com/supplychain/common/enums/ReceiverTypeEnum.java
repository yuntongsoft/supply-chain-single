package com.supplychain.common.enums;

import lombok.AllArgsConstructor;
import lombok.Getter;

/**
 * 消息接收者类型枚举
 * 接收者只有两套账号：0-门店员工（sys_user）、1-供应商账号（supplier_account）
 *
 * @author supply-chain
 * @since 2026-05-12
 */
@Getter
@AllArgsConstructor
public enum ReceiverTypeEnum {
    STORE("0", "门店员工"),
    SUPPLIER("1", "供应商账号");

    /** 接收者类型编码：0 员工、1 供应商账号 */
    private final String code;
    /** 接收者类型名称，用于消息接收方展示 */
    private final String name;
}
