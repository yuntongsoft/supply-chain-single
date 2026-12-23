package com.supplychain.module.system.vo;

import lombok.Data;

/**
 * 系统通知查询条件 VO
 *
 * <p>管理端按全量投递记录查看，收件人维度由自助接口固定，不作为查询条件开放。
 *
 * @author LiuShengDong
 * @since 2026-06-01
 */
@Data
public class SysNotificationQueryVO {

    /**
     * 通知类型
     */
    private String notifyType;

    /**
     * 关键词（标题/内容）
     */
    private String keyword;

    /**
     * 是否已读（0-未读，1-已读）
     */
    private String isRead;
}