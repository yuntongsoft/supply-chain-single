-- ============================================================
-- 通知开关口径统一：列值一律 0-开启、1-关闭
--   1) sys_notice_config 的三个渠道列与 store_account / supplier_account 的
--      notification_enabled 原先按「0-关闭 1-开启」写注释，代码读的却是反的
--      （StatusEnum.CommontStatus：0 启用、1 禁用，与 status 列同向）。
--      注释不改，照着注释填值就是把开关拨反，界面上的勾选也会与库里相反
--   2) 默认值跟着改：站内信是唯一有发送实现的渠道，默认开启；短信与邮件没有网关，
--      默认关闭，绕过界面直接建配置时不会得到一个「站内信关闭」的行
--   3) 演示供应商的偏好按更正后的口径重写：只留佳美生鲜关闭，其余四家开启
--   4) 门店员工账号补进 sys_user：小程序员工端与管理后台同一套账号，
--      老库里只有 store_account 一行的话小程序登不进去
--   5) sys_user.notification_enabled 缺列时补列，与基线同一条定义
--
-- 升级后必须清一次 Redis 会话：loginId 已从裸数字改成 u_{id} / s_{id}，
-- 旧 Token 继续按裸数字解析会把员工和同号供应商混成同一个操作人
--   redis-cli --scan --pattern 'supply-chain:satoken:*' | xargs -n 100 redis-cli del
--
-- 依赖：已导入 supply_chain.sql（sys_notice_config / supplier_account / sys_user / sys_role 在前期结构里）
-- 执行方式：整段可重复执行，列定义按 information_schema 判断，种子按唯一键判重
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检（先看 status 再往下执行）
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '通知配置表 sys_notice_config' AS dependency,
           IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'sys_notice_config'),
             'OK', 'MISSING：库缺少前期结构，请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '供应商账号表 supplier_account',
           IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'supplier_account'),
             'OK', 'MISSING：第 2 节的列注释与第 3 节的偏好回填都会跳过')
    UNION ALL
    SELECT 3, '门店管理员角色 STORE_MGR',
           IF(EXISTS(SELECT 1 FROM `sys_role` WHERE `role_code` = 'STORE_MGR' AND `deleted` = 0),
             'OK', 'MISSING：第 4 节的员工账号没有角色可挂')
    UNION ALL
    SELECT 4, '站内信渠道仍为关闭的配置（sys_enabled = 1）',
           IF(EXISTS(SELECT 1 FROM `sys_notice_config` WHERE `deleted` = 0 AND `sys_enabled` = '1'),
             'EXISTS：这些通知发不出去，到「系统管理-消息通知」里勾回站内信', '无')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 列注释更正：取值域与代码同向，说明短信与邮件为何默认关
-- ------------------------------------------------------------
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'sys_notice_config'),
  'ALTER TABLE `sys_notice_config` '
    'MODIFY COLUMN `sms_enabled` varchar(32) NULL DEFAULT ''1'' COMMENT ''短信通知: 0-开启 1-关闭（未接短信网关，默认关闭）'', '
    'MODIFY COLUMN `sys_enabled` varchar(32) NULL DEFAULT ''0'' COMMENT ''系统站内信: 0-开启（默认） 1-关闭'', '
    'MODIFY COLUMN `email_enabled` varchar(32) NULL DEFAULT ''1'' COMMENT ''邮件推送: 0-开启 1-关闭（未接邮件网关，默认关闭）''',
  'SELECT ''SKIP：sys_notice_config 不存在'' AS step_1_notice_config');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'supplier_account'),
  'ALTER TABLE `supplier_account` MODIFY COLUMN `notification_enabled` varchar(32) NULL '
    'DEFAULT ''0'' COMMENT ''消息通知开关: 0-开启（默认） 1-关闭''',
  'SELECT ''SKIP：supplier_account 不存在'' AS step_1_supplier_account');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- store_account 自本版本起不再有业务读写（账号统一在 sys_user），这里只把注释拨正
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'store_account'),
  'ALTER TABLE `store_account` MODIFY COLUMN `notification_enabled` varchar(32) NULL '
    'DEFAULT ''0'' COMMENT ''消息通知开关: 0-开启（默认） 1-关闭''',
  'SELECT ''SKIP：store_account 不存在'' AS step_1_store_account');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2) sys_user 通知偏好列：缺失才加，定义与基线一致
-- ------------------------------------------------------------
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'sys_user'),
  IF((SELECT COUNT(*) FROM information_schema.columns
      WHERE table_schema = DATABASE() AND table_name = 'sys_user'
        AND column_name = 'notification_enabled') = 0,
     'ALTER TABLE `sys_user` ADD COLUMN `notification_enabled` varchar(32) NULL DEFAULT ''0'' '
       'COMMENT ''消息通知开关: 0-开启（默认） 1-关闭'' AFTER `status`',
     'SELECT ''SKIP：sys_user.notification_enabled 已存在'' AS step_2_user_column'),
  'SELECT ''SKIP：sys_user 不存在'' AS step_2_user_table');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) 演示供应商偏好回填：老库里这些行是按反了的注释种的，
--    '1' 在代码里是关闭，四家主力供应商因此一条通知都收不到
-- ------------------------------------------------------------
UPDATE `supplier_account` SET `notification_enabled` = '0', `update_time` = NOW()
WHERE `deleted` = 0 AND `account` IN ('supp_xinyuan', 'supp_hengtong', 'supp_huanan', 'supp_wangwang')
  AND `notification_enabled` <> '0';

UPDATE `supplier_account` SET `notification_enabled` = '1', `update_time` = NOW()
WHERE `deleted` = 0 AND `account` = 'supp_jiamei'
  AND `notification_enabled` <> '1';

-- ------------------------------------------------------------
-- 4) 门店员工系统账号：口令与其他演示账号一致（123456），角色 STORE_MGR
--    uk_username 含 IF(deleted=0,0,NULL)，按活动行判重即可，重跑不会插第二行
-- ------------------------------------------------------------
INSERT INTO `sys_user`
    (`username`, `password`, `real_name`, `phone`, `email`, `role_id`, `status`,
     `notification_enabled`, `create_time`, `update_time`, `deleted`)
SELECT 'store_bj_cy', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi',
       '张三', '***', NULL, r.`id`, '0', '0', NOW(), NOW(), 0
FROM `sys_role` r
WHERE r.`role_code` = 'STORE_MGR' AND r.`deleted` = 0
  AND NOT EXISTS (SELECT 1 FROM `sys_user` u WHERE u.`username` = 'store_bj_cy' AND u.`deleted` = 0);

SELECT CONCAT('门店员工系统账号：本次新增 ', ROW_COUNT(), ' 个（已有则为 0）') AS step_4_employee_seed;

-- ------------------------------------------------------------
-- 5) 执行结果自检
-- ------------------------------------------------------------
SELECT item, cnt, status FROM (
    SELECT 1 AS ord, '仍按「0-关闭 1-开启」注释的开关列' AS item,
           (SELECT COUNT(*) FROM information_schema.columns
             WHERE table_schema = DATABASE()
               AND ((table_name = 'sys_notice_config' AND column_name IN ('sms_enabled', 'sys_enabled', 'email_enabled'))
                 OR (table_name IN ('sys_user', 'supplier_account', 'store_account') AND column_name = 'notification_enabled'))
               AND column_comment LIKE '%0-关闭 1-开启%') AS cnt,
           IF((SELECT COUNT(*) FROM information_schema.columns
                WHERE table_schema = DATABASE()
                  AND ((table_name = 'sys_notice_config' AND column_name IN ('sms_enabled', 'sys_enabled', 'email_enabled'))
                    OR (table_name IN ('sys_user', 'supplier_account', 'store_account') AND column_name = 'notification_enabled'))
                  AND column_comment LIKE '%0-关闭 1-开启%') = 0,
              'OK', 'CHECK：第 1 节未生效') AS status
    UNION ALL
    SELECT 2, '关闭消息通知的演示供应商（应为 1）',
           (SELECT COUNT(*) FROM `supplier_account`
             WHERE `deleted` = 0 AND `notification_enabled` = '1'),
           IF((SELECT COUNT(*) FROM `supplier_account`
                WHERE `deleted` = 0 AND `notification_enabled` = '1') = 1,
              'OK', 'CHECK：第 3 节未生效')
    UNION ALL
    SELECT 3, '门店员工系统账号（应为 1）',
           (SELECT COUNT(*) FROM `sys_user` u
             JOIN `sys_role` r ON r.`id` = u.`role_id` AND r.`role_code` = 'STORE_MGR'
            WHERE u.`deleted` = 0 AND u.`username` = 'store_bj_cy'),
           IF((SELECT COUNT(*) FROM `sys_user` u
                JOIN `sys_role` r ON r.`id` = u.`role_id` AND r.`role_code` = 'STORE_MGR'
               WHERE u.`deleted` = 0 AND u.`username` = 'store_bj_cy') = 1,
              'OK', 'CHECK：第 4 节未生效，小程序员工端无法登录')
) t ORDER BY ord;
