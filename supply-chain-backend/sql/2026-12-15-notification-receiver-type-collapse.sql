-- ============================================================
-- 消息接收者类型收敛：receiver_type 只剩 0-门店员工 / 1-供应商账号
--   1) 管理员这一类接收者被取消：历史上 receiver_type=2 的行是 receiver_id=0 的
--      单条广播，无法按人记已读，未读角标也就无从算起，改为按员工逐人落行后这些行没人认领
--   2) receiver_type=0 的行一直存的是 sys_user.id（发送侧按启用员工逐个落行），
--      语义未变，不需要改写数据
--   3) 字典项按 category_code + item_value 定位，不写死主键
-- 依赖：已导入 supply_chain.sql（sys_notification 与 receiver_type 字典在前期结构里）
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检（先跑这段，看 status 列再往下执行）
--    缺表缺分类时后面的 UPDATE 只会显示 Affected rows: 0，
--    分不清是没跑迁移还是已经执行过，所以先把缺项摊开。
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '消息表 sys_notification' AS dependency,
           IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'sys_notification'),
             'OK', 'MISSING：库缺少前期结构，请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '接收类型字典分类 category_code = receiver_type',
           IF(EXISTS(SELECT 1 FROM sys_dict_category WHERE deleted = 0 AND category_code = 'receiver_type'),
             'OK', 'MISSING：第 2 节的字典改名与退役都会跳过')
    UNION ALL
    SELECT 3, '仍在按管理员广播的历史消息（receiver_type = 2）',
           IF(EXISTS(SELECT 1 FROM sys_notification WHERE deleted = 0 AND receiver_type = 2),
             'EXISTS：第 3 节会把这些行逻辑删除', '无（已执行过或从未投递）')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 列注释归一：取值域只剩两类，注释里不能再留「2-平台管理员」
--    MODIFY 重复执行结果一致，不需要条件守卫
-- ------------------------------------------------------------
ALTER TABLE `sys_notification`
    MODIFY COLUMN `receiver_type` tinyint NULL DEFAULT 0
        COMMENT '接收人类型: 0-门店员工 1-供应商账号，与 receiver_id 共同定位收件人',
    MODIFY COLUMN `receiver_id` bigint NOT NULL
        COMMENT '接收人ID: 员工取 sys_user.id，供应商取 supplier_account.id，两类共用一段数值空间';

-- ------------------------------------------------------------
-- 2) 字典项：两类接收者按枚举名称对齐，管理员项退役
--    发送通知弹窗的「接收对象」直接渲染这份字典，留着 '2' 就会多出一个发不出去的选项
-- ------------------------------------------------------------
UPDATE `sys_dict_item` i
    JOIN `sys_dict_category` c ON c.id = i.category_id AND c.category_code = 'receiver_type'
SET i.item_label = '门店员工', i.item_code = '0', i.sort_order = 1
WHERE i.deleted = 0 AND i.item_value = '0';

UPDATE `sys_dict_item` i
    JOIN `sys_dict_category` c ON c.id = i.category_id AND c.category_code = 'receiver_type'
SET i.item_label = '供应商账号', i.item_code = '1', i.sort_order = 2
WHERE i.deleted = 0 AND i.item_value = '1';

UPDATE `sys_dict_item` i
    JOIN `sys_dict_category` c ON c.id = i.category_id AND c.category_code = 'receiver_type'
SET i.deleted = 1
WHERE i.deleted = 0 AND i.item_value = '2';

-- ------------------------------------------------------------
-- 3) 管理员广播行逻辑删除：新代码读写都带 receiver_type IN ('0','1')，
--    这些行既不会出现在任何人的收件箱，也不该继续计入消息总量
-- ------------------------------------------------------------
UPDATE `sys_notification` SET `deleted` = 1
WHERE `deleted` = 0 AND `receiver_type` = 2;

-- ------------------------------------------------------------
-- 4) 通知配置的触发说明同步改口径：单店版里「通知管理员」与「通知门店」是同一批人
-- ------------------------------------------------------------
UPDATE `sys_notice_config` SET `trigger_rule` = '要货申请提交后提醒员工审核；审核通过或驳回后把结果发给员工'
WHERE `notice_code` = 'PURCHASE_REQUEST';

UPDATE `sys_notice_config` SET `trigger_rule` = '询价单创建时通知供应商；供应商提交报价时提醒员工比价；评标完成时通知供应商中标/未中标'
WHERE `notice_code` = 'INQUIRY';

UPDATE `sys_notice_config` SET `trigger_rule` = '采购单创建时通知供应商；供应商发货后提醒员工收货；确认收货后通知供应商；履约异常时通知供应商与员工'
WHERE `notice_code` = 'PURCHASE_ORDER';

-- ------------------------------------------------------------
-- 5) 执行结果自检
-- ------------------------------------------------------------
SELECT item, cnt, status FROM (
    SELECT 1 AS ord, '未删除的管理员广播消息' AS item,
           (SELECT COUNT(*) FROM sys_notification WHERE deleted = 0 AND receiver_type = 2) AS cnt,
           IF((SELECT COUNT(*) FROM sys_notification WHERE deleted = 0 AND receiver_type = 2) = 0,
              'OK', 'CHECK：第 3 节未生效') AS status
    UNION ALL
    SELECT 2, '仍在用的 receiver_type 字典项',
           (SELECT COUNT(*) FROM sys_dict_item i
              JOIN sys_dict_category c ON c.id = i.category_id AND c.category_code = 'receiver_type'
             WHERE i.deleted = 0),
           IF((SELECT COUNT(*) FROM sys_dict_item i
                 JOIN sys_dict_category c ON c.id = i.category_id AND c.category_code = 'receiver_type'
                WHERE i.deleted = 0) = 2, 'OK', 'CHECK：应只剩门店员工与供应商账号两项')
) t ORDER BY ord;
