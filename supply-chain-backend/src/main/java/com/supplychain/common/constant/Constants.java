package com.supplychain.common.constant;

/**
 * 通用常量
 *
 * @author LiuShengDong
 * @since 2026-05-11
 */
public interface Constants {

    //已读
    String READ = "1";

    //未读
    String UNREAD = "0";

    //验收结果：0-正常 1-异常
    String ACCEPTANCE_RESULT_NORMAL = "0";
    String ACCEPTANCE_RESULT_EXCEPTION = "1";

    //登录客户端：管理后台 PC，作为 Sa-Token 的 device 隔离两端会话
    String CLIENT_WEB = "web";
    //登录客户端：小程序，门店端与供应商端都用它
    String CLIENT_MINIAPP = "miniapp";

    //会话来源：管理后台，写进 sys_log.source，同时决定单据的发起渠道
    String SESSION_SOURCE_ADMIN = "admin";
    //会话来源：门店小程序（员工端），与 sys_user 是同一账号，只是从哪个客户端登录
    String SESSION_SOURCE_STORE = "store";
    //会话来源：供应商小程序，落在 supplier_account 上
    String SESSION_SOURCE_SUPPLIER = "supplier";
}
