-- ============================================================
-- 单店版初始化脚本（全集）
-- 本文件 = 基线 + 各期次迁移，按文档顺序自上而下执行；
-- 每段均可重复执行，缺前置数据时会输出 MISSING/SKIP 自检行。
-- 全新库：mysql -uroot -p gitee_supply_chain_single < supply_chain.sql
-- ============================================================

/*
 Navicat Premium Dump SQL

 Source Server         : 127.0.0.1
 Source Server Type    : MySQL
 Source Server Version : 80045 (8.0.45)
 Source Host           : 127.0.0.1:3306
 Source Schema         : supply_chain

 Target Server Type    : MySQL
 Target Server Version : 80045 (8.0.45)
 File Encoding         : 65001

 Date: 16/06/2026 18:06:26
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for demand_aggregate
-- ----------------------------
DROP TABLE IF EXISTS `demand_aggregate`;
CREATE TABLE `demand_aggregate`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '汇总ID',
  `aggregate_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '汇总编号',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '汇总说明',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_aggregate_no`(`aggregate_no` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 57 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '需求汇总表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of demand_aggregate
-- ----------------------------
INSERT INTO `demand_aggregate` VALUES (54, 'AGGF0C1BBB5475442EC', NULL, '2026-06-15 14:17:38', '2026-06-15 14:17:38', 0);
INSERT INTO `demand_aggregate` VALUES (55, 'AGG612515FB767649E8', NULL, '2026-06-15 14:18:36', '2026-06-15 14:18:36', 0);
INSERT INTO `demand_aggregate` VALUES (56, 'AGG4C712542C71B49DC', NULL, '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0);

-- ----------------------------
-- Table structure for demand_aggregate_item
-- ----------------------------
DROP TABLE IF EXISTS `demand_aggregate_item`;
CREATE TABLE `demand_aggregate_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '汇总明细ID',
  `aggregate_id` bigint NOT NULL COMMENT '需求汇总ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品编码',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `total_quantity` decimal(10, 2) NOT NULL COMMENT '汇总总数量',
  `inquiry_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '询价状态：0-待询价 1-已询价 2-已采购',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `request_item_id` bigint NULL DEFAULT NULL COMMENT '要货单明细ID（关联purchase_request_item）',
  `request_id` bigint NULL DEFAULT NULL COMMENT '要货单ID（关联purchase_request）',
  `store_id` bigint NULL DEFAULT NULL COMMENT '门店ID（关联store）',
  `store_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '门店名称',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_aggregate`(`aggregate_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 148 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '需求汇总明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of demand_aggregate_item
-- ----------------------------
INSERT INTO `demand_aggregate_item` VALUES (138, 54, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 100.00, '1', '2026-06-15 14:17:38', '2026-06-15 14:17:38', 0, 141, 71, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (139, 54, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 50.00, '1', '2026-06-15 14:17:38', '2026-06-15 14:17:38', 0, 142, 71, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (140, 54, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 200.00, '1', '2026-06-15 14:17:38', '2026-06-15 14:17:38', 0, 143, 71, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (141, 55, 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', 200.00, '1', '2026-06-15 14:18:36', '2026-06-15 14:18:36', 0, 145, 73, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (142, 55, 7, '金龙鱼调和油', 'P0007', '5L*4桶', 'BOX', 100.00, '1', '2026-06-15 14:18:36', '2026-06-15 14:18:36', 0, 146, 73, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (143, 56, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 200.00, '1', '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0, 147, 74, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (144, 56, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 50.00, '1', '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0, 148, 74, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (145, 56, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 100.00, '1', '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0, 149, 74, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (146, 56, 4, '奥利奥饼干', 'P0004', '388g*12盒', 'BOX', 300.00, '1', '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0, 150, 74, 1, '北京朝阳门店');
INSERT INTO `demand_aggregate_item` VALUES (147, 56, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 200.00, '1', '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0, 151, 74, 1, '北京朝阳门店');

-- ----------------------------
-- Table structure for file_storage_config
-- ----------------------------
DROP TABLE IF EXISTS `file_storage_config`;
CREATE TABLE `file_storage_config`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `name` varchar(63) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '配置名',
  `storage` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '存储器类型：local/minio/oss/cos',
  `code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '存储器编号',
  `remark` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NULL DEFAULT NULL COMMENT '备注',
  `master` bit(1) NOT NULL DEFAULT b'0' COMMENT '是否为主配置：0-否 1-是',
  `config` varchar(4096) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '存储配置（JSON格式）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除：0-未删除 1-已删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_name`(`name` ASC) USING BTREE,
  INDEX `idx_storage`(`storage` ASC) USING BTREE,
  INDEX `idx_master`(`master` ASC) USING BTREE,
  INDEX `idx_deleted`(`deleted` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci COMMENT = '文件存储配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of file_storage_config
-- ----------------------------
INSERT INTO `file_storage_config` VALUES (1, '本地存储', 'LOCAL', 'local_01', '本地文件存储配置', b'1', '{\"domain\":\"http://localhost:8081/api/admin/file/file/preview/\",\"basePath\":\"./data/cache/\"}', '2026-06-04 13:54:09', '2026-06-10 10:08:37', 0);

-- ----------------------------
-- Table structure for file_upload_info
-- ----------------------------
DROP TABLE IF EXISTS `file_upload_info`;
CREATE TABLE `file_upload_info`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键',
  `url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件访问地址',
  `size` bigint NULL DEFAULT NULL COMMENT '文件大小，单位字节',
  `filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件名称',
  `original_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '原始文件名',
  `base_path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '基础存储路径',
  `path` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '存储路径',
  `ext` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件扩展名',
  `content_type` varchar(128) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT 'MIME类型',
  `platform` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '存储平台',
  `th_url` varchar(512) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '缩略图访问路径',
  `th_filename` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '缩略图名称',
  `th_size` bigint NULL DEFAULT NULL COMMENT '缩略图大小，单位字节',
  `th_content_type` bigint NULL DEFAULT NULL COMMENT '缩略图MIME类型',
  `object_id` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件所属对象id',
  `object_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件所属对象类型，例如用户头像，评价图片',
  `metadata` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '文件元数据',
  `user_metadata` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '文件用户元数据',
  `th_metadata` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '缩略图元数据',
  `th_user_metadata` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '缩略图用户元数据',
  `attr` text CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL COMMENT '附加属性',
  `file_acl` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '文件ACL',
  `th_file_acl` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '缩略图文件ACL',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除：0-未删除 1-已删除',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_bin NULL DEFAULT NULL COMMENT '状态',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_object_type_time`(`object_type` ASC, `status` ASC, `create_time` ASC) USING BTREE,
  INDEX `idx_object_id_time`(`object_id` ASC, `status` ASC, `create_time` ASC) USING BTREE,
  INDEX `idx_status_time`(`status` ASC, `create_time` ASC) USING BTREE,
  INDEX `idx_filename`(`filename` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 109 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_bin COMMENT = '系统文件记录' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of file_upload_info
-- ----------------------------

-- ----------------------------
-- Table structure for inquiry_order
-- ----------------------------
DROP TABLE IF EXISTS `inquiry_order`;
CREATE TABLE `inquiry_order`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '询价单ID',
  `inquiry_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '询价单编号',
  `aggregate_id` bigint NULL DEFAULT NULL COMMENT '需求汇总ID',
  `deadline` datetime NULL DEFAULT NULL COMMENT '报价截止时间',
  `valid_days` int NULL DEFAULT 7 COMMENT '询价有效期(天)',
  `supply_requirement` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '供货要求',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注说明',
  `inquiry_mode` tinyint NULL DEFAULT 0 COMMENT '询价方式: 0-自动 1-手动',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '询价状态',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `expire_time` datetime NULL DEFAULT NULL COMMENT '失效时间（报价截止后自动失效）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_inquiry_no`(`inquiry_no` ASC) USING BTREE,
  INDEX `idx_aggregate`(`aggregate_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 72 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '询价单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of inquiry_order
-- ----------------------------
INSERT INTO `inquiry_order` VALUES (69, 'INQ8FAEC7BC4B234D1B', 54, '2026-06-30 00:00:00', 7, '保证产品质量', NULL, 0, '3', '2026-06-15 14:33:59', '2026-06-15 14:33:59', 0, NULL);
INSERT INTO `inquiry_order` VALUES (70, 'INQ96623601A69F4428', 54, '2026-06-30 00:00:00', 7, '保证产品品质', NULL, 0, '3', '2026-06-15 14:34:36', '2026-06-15 14:34:36', 0, NULL);
INSERT INTO `inquiry_order` VALUES (71, 'INQC67CE1169D354803', 56, '2026-06-30 00:00:00', 7, '保证产品品质', NULL, 1, '3', '2026-06-15 14:35:02', '2026-06-15 14:35:02', 0, NULL);

-- ----------------------------
-- Table structure for inquiry_order_item
-- ----------------------------
DROP TABLE IF EXISTS `inquiry_order_item`;
CREATE TABLE `inquiry_order_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '明细ID',
  `inquiry_id` bigint NOT NULL COMMENT '询价单ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品编码',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `quantity` decimal(10, 2) NOT NULL COMMENT '询价数量',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `aggregate_item_ids` varchar(2048) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '报价明细ID（关联quote_item）',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_inquiry`(`inquiry_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 130 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '询价单明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of inquiry_order_item
-- ----------------------------
INSERT INTO `inquiry_order_item` VALUES (123, 69, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 300.00, '2026-06-15 14:33:59', '2026-06-15 14:33:59', 0, '[138,143]');
INSERT INTO `inquiry_order_item` VALUES (124, 69, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 100.00, '2026-06-15 14:33:59', '2026-06-15 14:33:59', 0, '[139,144]');
INSERT INTO `inquiry_order_item` VALUES (125, 70, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 300.00, '2026-06-15 14:34:36', '2026-06-15 14:34:36', 0, '[140,145]');
INSERT INTO `inquiry_order_item` VALUES (126, 70, 4, '奥利奥饼干', 'P0004', '388g*12盒', 'BOX', 300.00, '2026-06-15 14:34:36', '2026-06-15 14:34:36', 0, '[146]');
INSERT INTO `inquiry_order_item` VALUES (127, 71, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 200.00, '2026-06-15 14:35:02', '2026-06-15 14:55:25', 0, '[147]');
INSERT INTO `inquiry_order_item` VALUES (128, 71, 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', 200.00, '2026-06-15 14:35:02', '2026-06-15 14:55:43', 0, '[141]');
INSERT INTO `inquiry_order_item` VALUES (129, 71, 7, '金龙鱼调和油', 'P0007', '5L*4桶', 'BOX', 100.00, '2026-06-15 14:35:02', '2026-06-15 14:55:49', 0, '[142]');

-- ----------------------------
-- Table structure for product
-- ----------------------------
DROP TABLE IF EXISTS `product`;
CREATE TABLE `product`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `brand` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '品牌',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格型号',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `category_id` bigint NULL DEFAULT NULL COMMENT '所属分类ID',
  `reference_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '参考进价',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '商品状态: 0-上架 1-下架',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_product_code`(`product_code` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '商品表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of product
-- ----------------------------
INSERT INTO `product` VALUES (1, 'P0001', '农夫山泉矿泉水', '农夫山泉', '550ml*24瓶', 'BOX', 7, 18.00, '0', '畅销款', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (2, 'P0002', '可口可乐', '可口可乐', '330ml*24罐', 'BOX', 7, 45.00, '0', '畅销款', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (3, 'P0003', '乐事薯片原味', '乐事', '75g*12包', 'BOX', 6, 38.00, '0', '休闲零食', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (4, 'P0004', '奥利奥饼干', '奥利奥', '388g*12盒', 'BOX', 6, 58.00, '0', '畅销款', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (5, 'P0005', '蓝月亮洗衣液', '蓝月亮', '3kg*4瓶', 'BOX', 8, 85.00, '0', '清洁用品', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (6, 'P0006', '维达纸巾', '维达', '3层*10包', 'BOX', 9, 32.00, '0', '热销', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (7, 'P0007', '金龙鱼调和油', '金龙鱼', '5L*4桶', 'BOX', 5, 180.00, '0', '粮油', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (8, 'P0008', '海天酱油', '海天', '1.9L*6瓶', 'BOX', 5, 68.00, '0', '调味品', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (9, 'P0009', '红富士苹果', '国产', '10斤装', 'BOX', 10, 45.00, '0', '生鲜', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (10, 'P0010', '有机西兰花', '有机', '500g', 'PIECE', 11, 8.00, '0', '蔬菜', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (11, 'P0011', '蒙牛纯牛奶', '蒙牛', '250ml*24盒', 'BOX', 7, 58.00, '0', '乳制品', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product` VALUES (12, 'P0012', '益达口香糖', '益达', '56g*6瓶', 'BOX', 6, 42.00, '0', '零食', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);

-- ----------------------------
-- Table structure for product_category
-- ----------------------------
DROP TABLE IF EXISTS `product_category`;
CREATE TABLE `product_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '分类ID',
  `category_code` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类编码',
  `category_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类名称',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父分类ID',
  `level` int NULL DEFAULT 1 COMMENT '层级: 1-一级 2-二级 3-三级',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序号',
  `icon` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '图标',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE,
  INDEX `idx_level`(`level` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 14 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '商品分类表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of product_category
-- ----------------------------
INSERT INTO `product_category` VALUES (1, 'ALL', '全部商品', 0, 1, 1, 'Goods', '0', '2026-05-30 15:44:54', '2026-05-30 18:04:48', 0);
INSERT INTO `product_category` VALUES (2, 'FOOD', '食品饮料', 0, 1, 2, 'Food', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (3, 'DAILY', '日用品', 0, 1, 3, 'ShoppingCart', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (4, 'FRESH', '生鲜果蔬', 0, 1, 4, 'Apple', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (5, 'GRAIN', '粮油调味', 0, 1, 5, 'Wheat', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (6, 'SNACK', '休闲零食', 2, 2, 1, 'Cookie', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (7, 'BEVERAGE', '饮料', 2, 2, 2, 'Coffee', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (8, 'CLEANING', '清洁用品', 3, 2, 1, 'Sparkles', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (9, 'PERSONAL', '个人护理', 3, 2, 2, 'Heart', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (10, 'FRUIT', '水果', 4, 2, 1, 'Cherry', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_category` VALUES (11, 'VEGETABLE', '蔬菜', 4, 2, 2, 'Carrot', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);

-- ----------------------------
-- Table structure for product_supplier_binding
-- ----------------------------
DROP TABLE IF EXISTS `product_supplier_binding`;
CREATE TABLE `product_supplier_binding`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '绑定ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `supplier_id` bigint NOT NULL COMMENT '供应商ID',
  `supplier_type` tinyint NULL DEFAULT 0 COMMENT '供应商类型: 0-主供 1-备选',
  `supply_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '供货价',
  `supply_cycle` int NULL DEFAULT NULL COMMENT '供货周期(天)',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_product_supplier`(`product_id` ASC, `supplier_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_supplier`(`supplier_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 25 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '商品供应商绑定表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of product_supplier_binding
-- ----------------------------
INSERT INTO `product_supplier_binding` VALUES (1, 1, 1, 0, 16.50, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (2, 1, 4, 1, 17.00, 3, '0', '备选供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (3, 2, 1, 0, 42.00, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (4, 3, 1, 0, 35.00, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (5, 3, 5, 1, 36.00, 3, '0', '备选供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (6, 4, 1, 0, 55.00, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (7, 5, 2, 0, 80.00, 3, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (8, 6, 2, 0, 30.00, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (9, 7, 3, 0, 170.00, 5, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (10, 8, 3, 0, 65.00, 3, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (11, 9, 4, 0, 42.00, 1, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (12, 10, 4, 0, 7.50, 1, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (13, 11, 1, 0, 55.00, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `product_supplier_binding` VALUES (14, 12, 5, 0, 39.00, 2, '0', '主供应商', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);

-- ----------------------------
-- Table structure for purchase_order
-- ----------------------------
DROP TABLE IF EXISTS `purchase_order`;
CREATE TABLE `purchase_order`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '采购单ID',
  `order_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '采购单编号',
  `inquiry_id` bigint NULL DEFAULT NULL COMMENT '询价单ID',
  `quote_id` bigint NULL DEFAULT NULL COMMENT '中标报价单ID',
  `supplier_id` bigint NOT NULL COMMENT '供应商ID',
  `supplier_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商名称',
  `total_amount` decimal(12, 2) NULL DEFAULT NULL COMMENT '采购总金额',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '采购单状态',
  `delivery_time` datetime NULL DEFAULT NULL COMMENT '交货时间',
  `delivery_requirement` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '配送要求',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `delivery_mode` tinyint NULL DEFAULT 0 COMMENT '配送模式: 0-直配 1-集采集配',
  `cross_dock` tinyint NULL DEFAULT 0 COMMENT '是否越库分拣: 0-否 1-是',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_order_no`(`order_no` ASC) USING BTREE,
  UNIQUE INDEX `uk_inquiry_supplier`(`inquiry_id` ASC, `supplier_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_supplier`(`supplier_id` ASC) USING BTREE,
  INDEX `idx_inquiry`(`inquiry_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_deleted_create_time`(`deleted` ASC, `create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '采购单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_order
-- ----------------------------
INSERT INTO `purchase_order` VALUES (36, 'PO2683A46AC8374BA8', 71, 113, 2, '上海恒通日用品有限公司', 140000.00, '5', NULL, NULL, NULL, '2026-06-15 14:57:46', '2026-06-15 15:45:49', 0, 1, 0);
INSERT INTO `purchase_order` VALUES (37, 'PO5FBA9DBA7B754755', 71, 114, 3, '广州华南粮油有限公司', 25000.00, '0', NULL, NULL, NULL, '2026-06-15 14:57:46', '2026-06-15 14:57:46', 0, 1, 0);
INSERT INTO `purchase_order` VALUES (38, 'PODC7294CE427B46FE', 70, 111, 1, '北京鑫源食品有限公司', 100000.00, '8', NULL, NULL, NULL, '2026-06-15 15:19:15', '2026-06-15 15:44:00', 0, 1, 0);
INSERT INTO `purchase_order` VALUES (39, 'POB2B50F81B3904054', 70, 112, 5, '杭州旺旺零食有限公司', 30000.00, '5', NULL, NULL, NULL, '2026-06-15 15:19:15', '2026-06-15 15:45:45', 0, 1, 0);
INSERT INTO `purchase_order` VALUES (40, 'PO380F42F2B4594F30', 69, 109, 1, '北京鑫源食品有限公司', 40000.00, '6', NULL, NULL, '赔偿处理：赔偿金额 20000.00 元。供应商做出补偿性赔款', '2026-06-15 15:23:01', '2026-06-15 15:40:54', 0, 1, 0);

-- ----------------------------
-- Table structure for purchase_order_abnormal
-- ----------------------------
DROP TABLE IF EXISTS `purchase_order_abnormal`;
CREATE TABLE `purchase_order_abnormal`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '异常ID',
  `order_id` bigint NOT NULL COMMENT '采购单ID',
  `abnormal_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '异常类型',
  `description` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '异常描述',
  `handle_method` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '处理方式: 0-线上沟通 1-终止重采 2-其他',
  `handle_result` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '处理结果',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人名称',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `abnormal_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '异常状态: 0-待处理 1-处理中 2-已解决 3-已关闭 4-已升级',
  `evidence_images` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '证据图片(JSON数组)',
  `evidence_files` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '证据文件(JSON数组)',
  `supplier_response` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '供应商回复',
  `supplier_response_time` datetime NULL DEFAULT NULL COMMENT '供应商回复时间',
  `admin_remark` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '管理员备注',
  `admin_handle_time` datetime NULL DEFAULT NULL COMMENT '管理员处理时间',
  `refund_amount` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '退款金额',
  `compensation_amount` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '赔偿金额',
  `resolve_time` datetime NULL DEFAULT NULL COMMENT '解决时间',
  `resolve_method` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '解决方式',
  `escalation_count` int NULL DEFAULT 0 COMMENT '升级次数',
  `last_escalation_time` datetime NULL DEFAULT NULL COMMENT '最后升级时间',
  `store_id` bigint NULL DEFAULT NULL COMMENT '门店ID（可为空，门店上报异常时有值，管理员/系统主动标记异常时为空）',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE,
  INDEX `idx_abnormal_status`(`abnormal_status` ASC) USING BTREE,
  INDEX `idx_create_time`(`create_time` ASC) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `create_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 16 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '采购异常处理表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_order_abnormal
-- ----------------------------
INSERT INTO `purchase_order_abnormal` VALUES (14, 40, 'QUALITY_ISSUE', '[管理员标记] 商品存在质量问题', '0', NULL, 0, '系统', '2026-06-15 15:38:36', '2026-06-15 15:38:36', 0, '2', NULL, NULL, '补偿20000', '2026-06-15 15:39:59', '供应商做出补偿性赔款', '2026-06-15 15:40:55', 0.00, 20000.00, '2026-06-15 15:40:55', '4', 0, NULL, NULL);
INSERT INTO `purchase_order_abnormal` VALUES (15, 38, 'QUALITY_ISSUE', '存在商品质量问题', '0', NULL, 1, '张三', '2026-06-15 15:44:00', '2026-06-15 15:44:00', 0, '0', NULL, NULL, NULL, NULL, NULL, NULL, 0.00, 0.00, NULL, NULL, 0, NULL, 1);

-- ----------------------------
-- Table structure for purchase_order_fulfillment
-- ----------------------------
DROP TABLE IF EXISTS `purchase_order_fulfillment`;
CREATE TABLE `purchase_order_fulfillment`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '履约ID',
  `order_id` bigint NOT NULL COMMENT '采购单ID',
  `stage` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '履约阶段: 0-配货中 1-配货完成 2-已发货',
  `tracking_no` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '物流单号',
  `courier_company` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '快递公司',
  `delivery_time` datetime NULL DEFAULT NULL COMMENT '发货时间',
  `delivery_proof` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '发货凭证(图片URL)',
  `packing_video` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '打包视频(视频URL)',
  `stockout_remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '缺货备注',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人名称',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `store_id` bigint NULL DEFAULT NULL COMMENT '门店ID',
  `delivery_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '配送方式（继承自报价单：EXPRESS-快递配送, LOGISTICS-物流配送, SELF_PICKUP-自提, DOOR_TO_DOOR-送货上门）',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 121 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '采购履约进度表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_order_fulfillment
-- ----------------------------
INSERT INTO `purchase_order_fulfillment` VALUES (104, 36, '0', NULL, NULL, NULL, NULL, NULL, NULL, 1, '超级管理员', '2026-06-15 14:57:46', '2026-06-15 14:57:46', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (105, 37, '0', NULL, NULL, NULL, NULL, NULL, NULL, 1, '超级管理员', '2026-06-15 14:57:46', '2026-06-15 14:57:46', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (106, 38, '0', NULL, NULL, NULL, NULL, NULL, NULL, 1, '超级管理员', '2026-06-15 15:19:15', '2026-06-15 15:19:15', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (107, 39, '0', NULL, NULL, NULL, NULL, NULL, NULL, 1, '超级管理员', '2026-06-15 15:19:15', '2026-06-15 15:19:15', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (108, 40, '0', NULL, NULL, NULL, NULL, NULL, NULL, 1, '超级管理员', '2026-06-15 15:23:01', '2026-06-15 15:23:01', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (109, 40, '0', NULL, NULL, NULL, NULL, NULL, '', 1, '刘强', '2026-06-15 15:26:13', '2026-06-15 15:26:13', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (110, 40, '2', NULL, NULL, '2026-06-15 15:26:29', '准时送达', '', NULL, 1, '刘强', '2026-06-15 15:26:29', '2026-06-15 15:26:29', 0, 1, 'LOGISTICS');
INSERT INTO `purchase_order_fulfillment` VALUES (112, 38, '0', NULL, NULL, NULL, NULL, NULL, '', 1, '刘强', '2026-06-15 15:26:36', '2026-06-15 15:26:36', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (113, 38, '2', NULL, NULL, '2026-06-15 15:27:04', '准时送达', '', NULL, 1, '刘强', '2026-06-15 15:27:03', '2026-06-15 15:27:03', 0, 1, 'LOGISTICS');
INSERT INTO `purchase_order_fulfillment` VALUES (115, 36, '0', NULL, NULL, NULL, NULL, NULL, '', 2, '陈刚', '2026-06-15 15:27:53', '2026-06-15 15:27:53', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (116, 36, '2', NULL, NULL, '2026-06-15 15:28:13', '准时送货上门', '', NULL, 2, '陈刚', '2026-06-15 15:28:12', '2026-06-15 15:28:12', 0, 1, 'DOOR_TO_DOOR');
INSERT INTO `purchase_order_fulfillment` VALUES (118, 39, '0', NULL, NULL, NULL, NULL, NULL, '', 5, '吴涛', '2026-06-15 15:28:40', '2026-06-15 15:28:40', 0, NULL, NULL);
INSERT INTO `purchase_order_fulfillment` VALUES (119, 39, '2', '65892564852456', '顺丰速运', '2026-06-15 15:32:35', '', '', NULL, 5, '吴涛', '2026-06-15 15:32:34', '2026-06-15 15:32:34', 0, 1, 'EXPRESS');

-- ----------------------------
-- Table structure for purchase_order_item
-- ----------------------------
DROP TABLE IF EXISTS `purchase_order_item`;
CREATE TABLE `purchase_order_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '明细ID',
  `order_id` bigint NOT NULL COMMENT '采购单ID',
  `quote_item_id` bigint NULL DEFAULT NULL COMMENT '报价明细ID（关联quote_item，用于追溯中标来源）',
  `store_id` bigint NULL DEFAULT NULL COMMENT '门店ID',
  `store_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '门店名称',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品编码',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `quantity` decimal(10, 2) NOT NULL COMMENT '采购数量',
  `unit_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '采购单价',
  `subtotal` decimal(12, 2) NULL DEFAULT NULL COMMENT '小计金额',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `store_address` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '门店地址',
  `picking_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '明细履约状态（0-未配货/待收货，1-已收货，2-部分收货，3-异常）',
  `picked_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '实际配货数量',
  `actual_shipped_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '实际发货数量',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE,
  INDEX `idx_order_store`(`order_id` ASC, `store_id` ASC) USING BTREE,
  INDEX `idx_store`(`store_id` ASC) USING BTREE,
  INDEX `idx_quote_item`(`quote_item_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 97 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '采购单明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_order_item
-- ----------------------------
INSERT INTO `purchase_order_item` VALUES (85, 36, 204, 1, '北京朝阳门店', 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 200.00, 500.00, 100000.00, '2026-06-15 14:57:46', '2026-06-15 15:44:24', 0, '北京市朝阳区建国路88号', '1', 200.00, NULL);
INSERT INTO `purchase_order_item` VALUES (86, 36, 205, 1, '北京朝阳门店', 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', 200.00, 200.00, 40000.00, '2026-06-15 14:57:46', '2026-06-15 15:45:49', 0, '北京市朝阳区建国路88号', '1', 200.00, NULL);
INSERT INTO `purchase_order_item` VALUES (87, 37, 206, 1, '北京朝阳门店', 7, '金龙鱼调和油', 'P0007', '5L*4桶', 'BOX', 100.00, 250.00, 25000.00, '2026-06-15 14:57:46', '2026-06-15 14:57:46', 0, '北京市朝阳区建国路88号', '0', 0.00, NULL);
INSERT INTO `purchase_order_item` VALUES (88, 38, 202, 1, '北京朝阳门店', 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 200.00, 250.00, 50000.00, '2026-06-15 15:19:15', '2026-06-15 15:45:43', 0, '北京市朝阳区建国路88号', '3', 100.00, NULL);
INSERT INTO `purchase_order_item` VALUES (90, 38, 203, 1, '北京朝阳门店', 4, '奥利奥饼干', 'P0004', '388g*12盒', 'BOX', 200.00, 250.00, 50000.00, '2026-06-15 15:19:15', '2026-06-15 15:44:00', 0, '北京市朝阳区建国路88号', '3', 0.00, NULL);
INSERT INTO `purchase_order_item` VALUES (91, 39, 207, 1, '北京朝阳门店', 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 100.00, 300.00, 30000.00, '2026-06-15 15:19:15', '2026-06-15 15:45:45', 0, '北京市朝阳区建国路88号', '1', 100.00, NULL);
INSERT INTO `purchase_order_item` VALUES (93, 40, 200, 1, '北京朝阳门店', 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 100.00, 200.00, 20000.00, '2026-06-15 15:23:01', '2026-06-15 15:38:36', 0, '北京市朝阳区建国路88号', '3', 0.00, NULL);
INSERT INTO `purchase_order_item` VALUES (95, 40, 201, 1, '北京朝阳门店', 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 100.00, 200.00, 20000.00, '2026-06-15 15:23:01', '2026-06-15 15:38:36', 0, '北京市朝阳区建国路88号', '3', 0.00, NULL);

-- ----------------------------
-- Table structure for purchase_request
-- ----------------------------
DROP TABLE IF EXISTS `purchase_request`;
CREATE TABLE `purchase_request`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '要货单ID',
  `request_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '要货单编号',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `store_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '门店名称',
  `expected_arrival_time` datetime NULL DEFAULT NULL COMMENT '期望到货时间',
  `urgent_level` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '紧急程度',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注说明',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单据状态',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `aggregated` tinyint NULL DEFAULT 0 COMMENT '是否已汇总（0-未汇总，1-已汇总）',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_request_no`(`request_no` ASC) USING BTREE,
  INDEX `idx_store`(`store_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 75 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '要货单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_request
-- ----------------------------
INSERT INTO `purchase_request` VALUES (71, 'PR2066403177975848960', 1, '北京朝阳门店', '2026-07-15 00:00:00', 'NORMAL', '日常正常补货', '1', '2026-06-15 14:11:24', '2026-06-15 14:17:38', 0, 1);
INSERT INTO `purchase_request` VALUES (72, 'PR2066403382196510720', 1, '北京朝阳门店', '2026-06-18 00:00:00', 'URGENT', '临时缺货，加急采购', '2', '2026-06-15 14:12:12', '2026-06-15 14:18:31', 0, 0);
INSERT INTO `purchase_request` VALUES (73, 'PR2066403619455705088', 1, '北京朝阳门店', '2026-06-17 00:00:00', 'EMERGENCY', '加急货，需求量大', '1', '2026-06-15 14:13:09', '2026-06-15 14:18:36', 0, 1);
INSERT INTO `purchase_request` VALUES (74, 'PR2066404383947300864', 1, '北京朝阳门店', '2026-07-15 00:00:00', 'NORMAL', '正常时间采购，不是很紧急', '1', '2026-06-15 14:16:11', '2026-06-15 14:18:39', 0, 1);

-- ----------------------------
-- Table structure for purchase_request_item
-- ----------------------------
DROP TABLE IF EXISTS `purchase_request_item`;
CREATE TABLE `purchase_request_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '明细ID',
  `request_id` bigint NOT NULL COMMENT '要货单ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品编码',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `quantity` decimal(10, 2) NOT NULL COMMENT '要货数量',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `reference_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '参考进价',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_request`(`request_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 152 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '要货单明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_request_item
-- ----------------------------
INSERT INTO `purchase_request_item` VALUES (141, 71, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 100.00, '', '2026-06-15 14:11:24', '2026-06-15 14:11:24', 0, 18.00);
INSERT INTO `purchase_request_item` VALUES (142, 71, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 50.00, '', '2026-06-15 14:11:24', '2026-06-15 14:11:24', 0, 45.00);
INSERT INTO `purchase_request_item` VALUES (143, 71, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 200.00, '', '2026-06-15 14:11:24', '2026-06-15 14:11:24', 0, 38.00);
INSERT INTO `purchase_request_item` VALUES (144, 72, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 100.00, '', '2026-06-15 14:12:12', '2026-06-15 14:12:12', 0, 85.00);
INSERT INTO `purchase_request_item` VALUES (145, 73, 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', 200.00, '', '2026-06-15 14:13:09', '2026-06-15 14:13:09', 0, 32.00);
INSERT INTO `purchase_request_item` VALUES (146, 73, 7, '金龙鱼调和油', 'P0007', '5L*4桶', 'BOX', 100.00, '', '2026-06-15 14:13:09', '2026-06-15 14:13:09', 0, 180.00);
INSERT INTO `purchase_request_item` VALUES (147, 74, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 200.00, '', '2026-06-15 14:16:11', '2026-06-15 14:16:11', 0, 18.00);
INSERT INTO `purchase_request_item` VALUES (148, 74, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 50.00, '', '2026-06-15 14:16:11', '2026-06-15 14:16:11', 0, 45.00);
INSERT INTO `purchase_request_item` VALUES (149, 74, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 100.00, '', '2026-06-15 14:16:11', '2026-06-15 14:16:11', 0, 38.00);
INSERT INTO `purchase_request_item` VALUES (150, 74, 4, '奥利奥饼干', 'P0004', '388g*12盒', 'BOX', 300.00, '', '2026-06-15 14:16:11', '2026-06-15 14:16:11', 0, 58.00);
INSERT INTO `purchase_request_item` VALUES (151, 74, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 200.00, '', '2026-06-15 14:16:11', '2026-06-15 14:16:11', 0, 85.00);

-- ----------------------------
-- Table structure for purchase_request_review_log
-- ----------------------------
DROP TABLE IF EXISTS `purchase_request_review_log`;
CREATE TABLE `purchase_request_review_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `request_id` bigint NOT NULL COMMENT '要货单ID',
  `reviewer_id` bigint NOT NULL COMMENT '审核人ID',
  `reviewer_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '审核人姓名',
  `review_result` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '审核结果: 0-通过 1-驳回',
  `reject_reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '驳回原因',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '审核备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_request`(`request_id` ASC) USING BTREE,
  INDEX `idx_reviewer`(`reviewer_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 64 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '要货审核日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of purchase_request_review_log
-- ----------------------------
INSERT INTO `purchase_request_review_log` VALUES (60, 71, 1, '超级管理员', '0', NULL, '', '2026-06-15 14:17:38', '2026-06-15 14:17:38', 0);
INSERT INTO `purchase_request_review_log` VALUES (61, 72, 1, '超级管理员', '1', '暂不采购该货品，该货品下架', '', '2026-06-15 14:18:31', '2026-06-15 14:18:31', 0);
INSERT INTO `purchase_request_review_log` VALUES (62, 73, 1, '超级管理员', '0', NULL, '', '2026-06-15 14:18:36', '2026-06-15 14:18:36', 0);
INSERT INTO `purchase_request_review_log` VALUES (63, 74, 1, '超级管理员', '0', NULL, '', '2026-06-15 14:18:39', '2026-06-15 14:18:39', 0);

-- ----------------------------
-- Table structure for quote
-- ----------------------------
DROP TABLE IF EXISTS `quote`;
CREATE TABLE `quote`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '报价ID',
  `inquiry_id` bigint NOT NULL COMMENT '询价单ID',
  `supplier_id` bigint NOT NULL COMMENT '供应商ID',
  `supplier_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商名称',
  `total_amount` decimal(12, 2) NULL DEFAULT NULL COMMENT '报价总金额',
  `supply_cycle` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供货周期',
  `delivery_mode` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '配送方式',
  `after_sale_desc` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '售后说明',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '报价状态',
  `quote_submit_time` datetime NULL DEFAULT NULL COMMENT '报价提交时间（供应商完成报价并提交的时间）',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_quote_inquiry_supplier`(`inquiry_id` ASC, `supplier_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_inquiry`(`inquiry_id` ASC) USING BTREE,
  INDEX `idx_supplier`(`supplier_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 115 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '报价单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of quote
-- ----------------------------
INSERT INTO `quote` VALUES (109, 69, 1, '北京鑫源食品有限公司', 80000.00, 'T+2', 'LOGISTICS', '保证产品质量', '3', '2026-06-15 14:38:57', '2026-06-15 14:33:59', '2026-06-15 14:38:56', 0);
INSERT INTO `quote` VALUES (110, 69, 4, '深圳佳美生鲜有限公司', NULL, NULL, NULL, NULL, '4', NULL, '2026-06-15 14:33:59', '2026-06-15 15:23:01', 0);
INSERT INTO `quote` VALUES (111, 70, 1, '北京鑫源食品有限公司', 150000.00, 'T+2', 'LOGISTICS', '保证产品品质', '3', '2026-06-15 14:39:40', '2026-06-15 14:34:36', '2026-06-15 14:39:39', 0);
INSERT INTO `quote` VALUES (112, 70, 5, '杭州旺旺零食有限公司', 90000.00, 'T+2', 'EXPRESS', '保证产品品质', '3', '2026-06-15 15:06:28', '2026-06-15 14:34:36', '2026-06-15 15:06:28', 0);
INSERT INTO `quote` VALUES (113, 71, 2, '上海恒通日用品有限公司', 140000.00, 'T+2', 'DOOR_TO_DOOR', '保证产品品质', '3', '2026-06-15 14:41:17', '2026-06-15 14:35:02', '2026-06-15 14:41:17', 0);
INSERT INTO `quote` VALUES (114, 71, 3, '广州华南粮油有限公司', 25000.00, 'T+2', 'LOGISTICS', '保证产品品质', '3', '2026-06-15 14:42:32', '2026-06-15 14:35:02', '2026-06-15 14:42:31', 0);

-- ----------------------------
-- Table structure for quote_item
-- ----------------------------
DROP TABLE IF EXISTS `quote_item`;
CREATE TABLE `quote_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '报价明细ID',
  `quote_id` bigint NOT NULL COMMENT '报价单ID',
  `inquiry_item_id` bigint NULL DEFAULT NULL COMMENT '询价单明细ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品编码',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `unit_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '报价单价',
  `quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '报价数量',
  `subtotal` decimal(12, 2) NULL DEFAULT NULL COMMENT '报价小计',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '报价状态: 0-待评标 1-已中标 2-未中标',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  `purchase_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '实际采购数量',
  `store_allocations` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '门店分配JSON格式: [{\"storeId\":1,\"storeName\":\"门店A\",\"quantity\":30},{\"storeId\":2,\"storeName\":\"门店B\",\"quantity\":50}]',
  `max_supply_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '最大供货数量（供应商填写的最大可供应数量）',
  `product_image` varchar(2048) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品图片 ID 列表，JSON格式',
  `product_video` varchar(2048) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品视频 ID 列表，JSON格式',
  `warranty` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '质保方案',
  `purchase_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '采购单价（中标后总部核定）',
  `actual_supply_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '实际供货数量',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_quote_inquiry_item`(`quote_id` ASC, `inquiry_item_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_quote`(`quote_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 208 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '报价明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of quote_item
-- ----------------------------
INSERT INTO `quote_item` VALUES (191, 109, 123, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', NULL, 300.00, NULL, NULL, '0', '2026-06-15 14:33:59', '2026-06-15 14:38:56', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (192, 110, 123, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', NULL, 300.00, NULL, NULL, '4', '2026-06-15 14:33:59', '2026-06-15 15:23:01', 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (193, 109, 124, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', NULL, 100.00, NULL, NULL, '0', '2026-06-15 14:33:59', '2026-06-15 14:38:56', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (194, 111, 125, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', NULL, 300.00, NULL, NULL, '0', '2026-06-15 14:34:36', '2026-06-15 14:39:39', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (195, 112, 125, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', NULL, 300.00, NULL, NULL, '0', '2026-06-15 14:34:36', '2026-06-15 15:06:28', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (196, 111, 126, 4, '奥利奥饼干', 'P0004', '388g*12盒', 'BOX', NULL, 300.00, NULL, NULL, '0', '2026-06-15 14:34:36', '2026-06-15 14:39:39', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (197, 113, 127, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', NULL, 200.00, NULL, NULL, '0', '2026-06-15 14:35:02', '2026-06-15 14:41:17', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (198, 113, 128, 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', NULL, 200.00, NULL, NULL, '0', '2026-06-15 14:35:02', '2026-06-15 14:41:17', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (199, 114, 129, 7, '金龙鱼调和油', 'P0007', '5L*4桶', 'BOX', NULL, 100.00, NULL, NULL, '0', '2026-06-15 14:35:02', '2026-06-15 14:42:31', 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO `quote_item` VALUES (200, 109, 123, 1, '农夫山泉矿泉水', 'P0001', '550ml*24瓶', 'BOX', 200.00, 300.00, 60000.00, '', '3', '2026-06-15 14:38:56', '2026-06-15 15:22:50', 0, 100.00, '[{"storeId":1,"storeName":"北京朝阳门店","demandQuantity":300,"quantity":100}]', 100.00, '', '', 'DAYS_7', NULL, NULL);
INSERT INTO `quote_item` VALUES (201, 109, 124, 2, '可口可乐', 'P0002', '330ml*24罐', 'BOX', 200.00, 100.00, 20000.00, '', '3', '2026-06-15 14:38:56', '2026-06-15 15:22:47', 0, 100.00, '[{"storeId":1,"storeName":"北京朝阳门店","demandQuantity":100,"quantity":100}]', 500.00, '', '', 'NONE', NULL, NULL);
INSERT INTO `quote_item` VALUES (202, 111, 125, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 250.00, 300.00, 75000.00, '', '3', '2026-06-15 14:39:39', '2026-06-15 15:17:40', 0, 200.00, '[{"storeId":1,"storeName":"北京朝阳门店","demandQuantity":300,"quantity":200}]', 500.00, '', '', 'DAYS_7', NULL, NULL);
INSERT INTO `quote_item` VALUES (203, 111, 126, 4, '奥利奥饼干', 'P0004', '388g*12盒', 'BOX', 250.00, 300.00, 75000.00, '', '3', '2026-06-15 14:39:39', '2026-06-15 15:19:04', 0, 200.00, '[{"storeId":1,"storeName":"北京朝阳门店","demandQuantity":300,"quantity":200}]', 200.00, '', '', 'NONE', NULL, NULL);
INSERT INTO `quote_item` VALUES (204, 113, 127, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 500.00, 200.00, 100000.00, '', '3', '2026-06-15 14:41:17', '2026-06-15 14:57:16', 0, 200.00, '[{"storeId":1,"storeName":"北京朝阳门店","demandQuantity":200,"quantity":200}]', 500.00, '', '', 'DAYS_30', NULL, NULL);
INSERT INTO `quote_item` VALUES (205, 113, 128, 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', 200.00, 200.00, 40000.00, '', '3', '2026-06-15 14:41:17', '2026-06-15 14:57:28', 0, 200.00, '[{\"storeId\":1,\"storeName\":\"北京朝阳门店\",\"demandQuantity\":200,\"quantity\":200}]', 500.00, '', '', 'DAYS_15', NULL, NULL);
INSERT INTO `quote_item` VALUES (206, 114, 129, 7, '金龙鱼调和油', 'P0007', '5L*4桶', 'BOX', 250.00, 100.00, 25000.00, '', '3', '2026-06-15 14:42:31', '2026-06-15 14:57:37', 0, 100.00, '[{\"storeId\":1,\"storeName\":\"北京朝阳门店\",\"demandQuantity\":100,\"quantity\":100}]', 500.00, '', '', 'DAYS_15', NULL, NULL);
INSERT INTO `quote_item` VALUES (207, 112, 125, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 300.00, 300.00, 90000.00, '', '3', '2026-06-15 15:06:28', '2026-06-15 15:18:10', 0, 100.00, '[{"storeId":1,"storeName":"北京朝阳门店","demandQuantity":300,"quantity":100}]', 500.00, '', '', 'NONE', NULL, NULL);

-- ----------------------------
-- Table structure for receiving_item
-- ----------------------------
DROP TABLE IF EXISTS `receiving_item`;
CREATE TABLE `receiving_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '收货明细ID',
  `receiving_id` bigint NOT NULL COMMENT '收货记录ID',
  `order_item_id` bigint NULL DEFAULT NULL COMMENT '采购单明细ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '商品名称',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '商品编码',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '单位',
  `ordered_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '约定数量',
  `actual_quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '实际到货数量',
  `damaged_quantity` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '破损数量',
  `shortage_quantity` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '缺货数量',
  `result` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '验收结果: 0-正常 1-异常',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_receiving`(`receiving_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 41 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '收货明细表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of receiving_item
-- ----------------------------
INSERT INTO `receiving_item` VALUES (37, 34, 85, 5, '蓝月亮洗衣液', 'P0005', '3kg*4瓶', 'BOX', 200.00, 200.00, 0.00, 0.00, '0', NULL, '2026-06-15 15:44:24', '2026-06-15 15:44:24', 0);
INSERT INTO `receiving_item` VALUES (38, 32, 88, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 200.00, 200.00, 100.00, 0.00, '1', NULL, '2026-06-15 15:45:43', '2026-06-15 15:45:43', 0);
INSERT INTO `receiving_item` VALUES (39, 33, 91, 3, '乐事薯片原味', 'P0003', '75g*12包', 'BOX', 100.00, 100.00, 0.00, 0.00, '0', NULL, '2026-06-15 15:45:45', '2026-06-15 15:45:45', 0);
INSERT INTO `receiving_item` VALUES (40, 34, 86, 6, '维达纸巾', 'P0006', '3层*10包', 'BOX', 200.00, 200.00, 0.00, 0.00, '0', NULL, '2026-06-15 15:45:49', '2026-06-15 15:45:49', 0);

-- ----------------------------
-- Table structure for receiving_record
-- ----------------------------
DROP TABLE IF EXISTS `receiving_record`;
CREATE TABLE `receiving_record`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '收货记录ID',
  `order_id` bigint NOT NULL COMMENT '采购单ID',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `store_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '门店名称',
  `receiving_time` datetime NULL DEFAULT NULL COMMENT '收货时间',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '收货状态: 0-待收货 1-已收货 2-部分收货 3-异常',
  `pre_abnormal_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '异常前收货状态',
  `abnormal_placeholder` tinyint NOT NULL DEFAULT 0 COMMENT '异常临时占位记录',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '验收备注',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人名称',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_order_store`(`order_id` ASC, `store_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE,
  INDEX `idx_store`(`store_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '收货记录表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of receiving_record
-- ----------------------------
INSERT INTO `receiving_record` VALUES (27, 40, 1, '北京朝阳门店', '2026-06-15 15:38:36', '3', NULL, 0, '[管理员标记] 商品存在质量问题', 0, '系统', '2026-06-15 15:38:36', '2026-06-15 15:38:36', 0);
INSERT INTO `receiving_record` VALUES (32, 38, 1, '北京朝阳门店', '2026-06-15 15:45:43', '3', '1', 0, '存在商品质量问题', 1, '张三', '2026-06-15 15:45:43', '2026-06-15 15:45:43', 0);
INSERT INTO `receiving_record` VALUES (33, 39, 1, '北京朝阳门店', '2026-06-15 15:45:46', '1', NULL, 0, '', 1, '张三', '2026-06-15 15:45:45', '2026-06-15 15:45:45', 0);
INSERT INTO `receiving_record` VALUES (34, 36, 1, '北京朝阳门店', '2026-06-15 15:45:50', '1', NULL, 0, '', 1, '张三', '2026-06-15 15:45:49', '2026-06-15 15:45:49', 0);

-- ----------------------------
-- Table structure for store
-- ----------------------------
DROP TABLE IF EXISTS `store`;
CREATE TABLE `store`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '门店ID',
  `store_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '门店编码',
  `store_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '门店名称',
  `address` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '门店地址',
  `region` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '所在区域',
  `level` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'C' COMMENT '门店等级: A/B/C',
  `contact_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系人',
  `contact_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系电话',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '门店状态: 0-启用 1-禁用',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_store_code`(`store_code` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_region`(`region` ASC) USING BTREE,
  INDEX `idx_level`(`level` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '门店表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of store
-- ----------------------------
INSERT INTO `store` VALUES (1, 'ST001', '北京朝阳门店', '北京市朝阳区建国路88号', '0', 'A', '张三', '13800138001', '0', '北京核心商圈旗舰店', '2026-01-15 10:00:00', '2026-06-01 10:00:00', 0);

-- ----------------------------
-- Table structure for store_account
-- ----------------------------
DROP TABLE IF EXISTS `store_account`;
CREATE TABLE `store_account`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '账号ID',
  `store_id` bigint NOT NULL COMMENT '关联门店ID',
  `account` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录账号',
  `password` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录密码',
  `contact_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系人姓名',
  `contact_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系电话',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '账号状态: 0-启用 1-禁用',
  `notification_enabled` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '消息通知: 0-关闭 1-开启',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_account`(`account` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store`(`store_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '门店账号表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of store_account
-- ----------------------------
INSERT INTO `store_account` VALUES (1, 1, 'store_bj_cy', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '张三', '13800138001', '0', '0', '北京朝阳门店管理员', '2026-01-15 10:00:00', '2026-06-15 18:11:16', 0);

-- ----------------------------
-- Table structure for supplier
-- ----------------------------
DROP TABLE IF EXISTS `supplier`;
CREATE TABLE `supplier`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '供应商ID',
  `supplier_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商编码',
  `supplier_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '供应商名称',
  `short_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商简称',
  `contact_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系人',
  `contact_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系电话',
  `address` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系地址',
  `level` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '供应商等级',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `audit_status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '入驻审核状态: 0-待审核 1-通过 2-驳回',
  `quote_count` int NULL DEFAULT 0 COMMENT '报价次数',
  `win_count` int NULL DEFAULT 0 COMMENT '中标次数',
  `win_rate` decimal(5, 2) NULL DEFAULT 0.00 COMMENT '中标率(%)',
  `performance_score` decimal(3, 1) NULL DEFAULT 0.0 COMMENT '履约评分',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_supplier_code`(`supplier_code` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 9 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '供应商表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of supplier
-- ----------------------------
INSERT INTO `supplier` VALUES (1, 'SUP001', '北京鑫源食品有限公司', '鑫源食品', '刘强', '13900139001', '北京市丰台区新发地批发市场', 'A', '0', '1', 2, 2, 100.00, 0.0, '主营休闲食品、饮料', '2026-01-10 10:00:00', '2026-06-15 15:38:36', 0);
INSERT INTO `supplier` VALUES (2, 'SUP002', '上海恒通日用品有限公司', '恒通日用', '陈刚', '13900139002', '上海市闵行区七宝工业园区', 'A', '0', '1', 1, 1, 100.00, 5.0, '主营日用品、清洁用品', '2026-01-15 10:00:00', '2026-06-15 15:45:49', 0);
INSERT INTO `supplier` VALUES (3, 'SUP003', '广州华南粮油有限公司', '华南粮油', '李明', '13900139003', '广州市白云区粮油批发市场', 'B', '0', '1', 1, 1, 100.00, 2.5, '主营粮油、调味品', '2026-02-01 10:00:00', '2026-06-15 14:57:37', 0);
INSERT INTO `supplier` VALUES (4, 'SUP004', '深圳佳美生鲜有限公司', '佳美生鲜', '周芳', '13900139004', '深圳市宝安区农产品批发市场', 'A', '0', '1', 0, 0, 0.00, 2.5, '主营生鲜、水果', '2026-02-20 10:00:00', '2026-06-15 15:23:01', 0);
INSERT INTO `supplier` VALUES (5, 'SUP005', '杭州旺旺零食有限公司', '旺旺零食', '吴涛', '13900139005', '杭州市萧山区经济开发区', 'B', '0', '1', 1, 1, 100.00, 5.0, '主营零食、糖果', '2026-03-01 10:00:00', '2026-06-15 15:45:45', 0);

-- ----------------------------
-- Table structure for supplier_account
-- ----------------------------
DROP TABLE IF EXISTS `supplier_account`;
CREATE TABLE `supplier_account`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '账号ID',
  `supplier_id` bigint NOT NULL COMMENT '关联供应商ID',
  `account` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录账号',
  `password` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录密码',
  `contact_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系人姓名',
  `contact_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '联系电话',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '账号状态: 0-启用 1-禁用',
  `notification_enabled` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '消息通知: 0-关闭 1-开启',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_account`(`account` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_supplier`(`supplier_id` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '供应商账号表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of supplier_account
-- ----------------------------
INSERT INTO `supplier_account` VALUES (1, 1, 'supp_xinyuan', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '刘强', '13900139001', '0', '0', '北京鑫源食品', '2026-01-10 10:00:00', '2026-06-12 11:24:12', 0);
INSERT INTO `supplier_account` VALUES (2, 2, 'supp_hengtong', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '陈刚', '13900139002', '0', '1', '上海恒通日用', '2026-01-15 10:00:00', '2026-06-10 18:12:45', 0);
INSERT INTO `supplier_account` VALUES (3, 3, 'supp_huanan', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '李明', '13900139003', '0', '1', '广州华南粮油', '2026-02-01 10:00:00', '2026-06-10 18:12:48', 0);
INSERT INTO `supplier_account` VALUES (4, 4, 'supp_jiamei', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '周芳', '13900139004', '0', '1', '深圳佳美生鲜', '2026-02-20 10:00:00', '2026-06-10 18:12:50', 0);
INSERT INTO `supplier_account` VALUES (5, 5, 'supp_wangwang', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '吴涛', '13900139005', '0', '1', '杭州旺旺零食', '2026-03-01 10:00:00', '2026-06-10 18:12:54', 0);

-- ----------------------------
-- Table structure for sys_config
-- ----------------------------
DROP TABLE IF EXISTS `sys_config`;
CREATE TABLE `sys_config`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '参数ID',
  `config_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '参数键',
  `config_value` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '参数值',
  `config_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '参数名称',
  `config_group` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'default' COMMENT '参数分组',
  `is_system` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '是否系统内置: 0-否 1-是',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_config_key`(`config_key` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '系统参数配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_config
-- ----------------------------
INSERT INTO `sys_config` VALUES (1, 'SYSTEM_NAME', '供应链协同采购平台', '系统名称', 'STRING', '0', '系统显示名称', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `sys_config` VALUES (2, 'SYSTEM_VERSION', '1.0.0', '系统版本', 'STRING', '0', '当前系统版本号', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `sys_config` VALUES (3, 'INQUIRY_EXPIRE_DAYS', '3', '询价单有效期(天)', 'NUMBER', '0', '询价单报价截止天数', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `sys_config` VALUES (4, 'DELIVERY_DAYS', '7', '默认配送周期(天)', 'NUMBER', '0', '采购单默认配送天数', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);
INSERT INTO `sys_config` VALUES (5, 'AUTO_CLOSE_ORDER_DAYS', '30', '自动关闭订单天数', 'NUMBER', '0', '超过此天数未处理的订单自动关闭', '0', '2026-06-01 10:00:00', '2026-06-01 10:00:00', 0);

-- ----------------------------
-- Table structure for sys_dict_category
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_category`;
CREATE TABLE `sys_dict_category`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '分类ID',
  `category_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类编码',
  `category_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分类名称',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '分类描述',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序号',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_category_code`(`category_code` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 35 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '字典分类表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_dict_category
-- ----------------------------
INSERT INTO `sys_dict_category` VALUES (1, 'product_unit', '商品单位', '商品计量单位', 6, '0', '2026-05-30 18:52:17', '2026-06-05 08:17:04', 0);
INSERT INTO `sys_dict_category` VALUES (7, 'purchase_request_status', '要货单状态', '要货单审核状态', 8, '0', '2026-06-05 08:17:59', '2026-06-06 11:56:36', 0);
INSERT INTO `sys_dict_category` VALUES (8, 'inquiry_status', '询价单状态', '询价单状态', 2, '0', '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_category` VALUES (9, 'quote_status', '报价状态', '报价单状态', 3, '0', '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_category` VALUES (10, 'purchase_order_status', '采购单状态', '采购单状态', 4, '0', '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_category` VALUES (11, 'supplier_status', '供应商状态', '供应商状态', 5, '0', '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_category` VALUES (12, 'audit_status', '审核状态', '审核状态', 6, '0', '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_category` VALUES (13, 'common_status', '通用状态', '通用状态', 7, '0', '2026-06-05 08:17:59', '2026-06-05 16:33:14', 0);
INSERT INTO `sys_dict_category` VALUES (14, 'demand_aggregate_status', '需求汇总状态', '需求汇总状态', 1, '0', '2026-06-05 08:17:59', '2026-06-06 11:56:27', 0);
INSERT INTO `sys_dict_category` VALUES (15, 'aggregated_status', '汇总状态', '是否已汇总', 9, '0', '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_category` VALUES (16, 'supply_cycle', '供货周期', '供应商报价时的供货周期选项', 10, '0', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_category` VALUES (17, 'delivery_mode', '配送方式', '供应商报价时的配送方式选项', 11, '0', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_category` VALUES (18, 'warranty_plan', '质保方案', '供应商报价时的质保方案选项', 12, '0', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_category` VALUES (19, 'urgency_level', '要货紧急程度', '要货单的紧急程度分类', 13, '0', '2026-06-05 10:40:20', '2026-06-05 10:40:20', 0);
INSERT INTO `sys_dict_category` VALUES (20, 'file_storage_type', '文件存储类型', '文件存储平台的类型', 14, '0', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_category` VALUES (21, 'level', '等级', '等级', 11, '0', '2026-06-07 12:48:36', '2026-06-07 12:52:41', 0);
INSERT INTO `sys_dict_category` VALUES (22, 'supplier_type', '供应商类型', '类型:主供,备选', 0, '0', '2026-06-07 12:51:00', '2026-06-07 12:51:00', 0);
INSERT INTO `sys_dict_category` VALUES (23, 'notify_type', '通知类型', '', 0, '0', '2026-06-07 12:55:31', '2026-06-07 12:55:31', 0);
INSERT INTO `sys_dict_category` VALUES (24, 'abnormal_status', '异常状态', '', 0, '0', '2026-06-07 13:01:25', '2026-06-07 13:01:25', 0);
INSERT INTO `sys_dict_category` VALUES (25, 'handle_method', '处理方式', '', 0, '0', '2026-06-07 13:04:10', '2026-06-07 13:04:10', 0);
INSERT INTO `sys_dict_category` VALUES (26, 'abnormal_type', '异常类型', '', 0, '0', '2026-06-07 13:06:02', '2026-06-07 13:06:02', 0);
INSERT INTO `sys_dict_category` VALUES (27, 'fulfillment_stage', '履约阶段', '', 0, '0', '2026-06-07 13:10:42', '2026-06-07 13:10:42', 0);
INSERT INTO `sys_dict_category` VALUES (28, 'inquiry_mode', '询价方式', '', 0, '0', '2026-06-07 16:55:28', '2026-06-07 16:55:28', 0);
INSERT INTO `sys_dict_category` VALUES (29, 'read_status', '阅读状态', '', 0, '0', '2026-06-07 17:15:29', '2026-06-07 17:15:29', 0);
INSERT INTO `sys_dict_category` VALUES (30, 'receiver_type', '接收类型', '', 0, '0', '2026-06-07 17:18:54', '2026-06-07 17:18:54', 0);
INSERT INTO `sys_dict_category` VALUES (31, 'region', '区域', '', 0, '0', '2026-06-07 18:24:02', '2026-06-07 18:24:02', 0);
INSERT INTO `sys_dict_category` VALUES (32, 'config_group', '配置分组', '', 0, '0', '2026-06-07 18:47:36', '2026-06-07 18:47:36', 0);
INSERT INTO `sys_dict_category` VALUES (33, 'config_notice_type', '通知类型', '', 0, '0', '2026-06-07 19:01:03', '2026-06-07 19:01:03', 0);
INSERT INTO `sys_dict_category` VALUES (34, 'picking_status', '配货状态', '', 0, '0', '2026-06-11 18:09:01', '2026-06-11 18:09:01', 0);

-- ----------------------------
-- Table structure for sys_dict_item
-- ----------------------------
DROP TABLE IF EXISTS `sys_dict_item`;
CREATE TABLE `sys_dict_item`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '字典项ID',
  `category_id` bigint NOT NULL COMMENT '所属字典分类ID',
  `item_label` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项标签',
  `item_value` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '字典项值',
  `item_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '字典项编码',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序号',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注说明',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_category`(`category_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 136 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '字典项表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_dict_item
-- ----------------------------
INSERT INTO `sys_dict_item` VALUES (1, 1, '箱', 'BOX', 'BOX', 1, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:21', 0);
INSERT INTO `sys_dict_item` VALUES (2, 1, '袋', 'BAG', 'BAG', 2, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:17', 0);
INSERT INTO `sys_dict_item` VALUES (3, 1, '桶', 'BUCKET', 'BUCKET', 3, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:14', 0);
INSERT INTO `sys_dict_item` VALUES (4, 1, '瓶', 'PIECE', 'BOTTLE', 4, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:11', 0);
INSERT INTO `sys_dict_item` VALUES (5, 1, '个', 'PIECE', 'PIECE', 5, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:09', 0);
INSERT INTO `sys_dict_item` VALUES (6, 1, '盘', 'TRAY', 'TRAY', 6, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:06', 0);
INSERT INTO `sys_dict_item` VALUES (7, 1, '卷', 'ROLL', 'ROLL', 7, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:04', 0);
INSERT INTO `sys_dict_item` VALUES (8, 1, 'kg', 'KG', 'KG', 8, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:51:01', 0);
INSERT INTO `sys_dict_item` VALUES (9, 1, '件', 'PIECE', 'PIECE', 9, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:50:59', 0);
INSERT INTO `sys_dict_item` VALUES (10, 1, '包', 'PACK', 'PACK', 10, '0', NULL, '2026-05-30 18:52:27', '2026-06-06 15:50:56', 0);
INSERT INTO `sys_dict_item` VALUES (12, 7, '待审核', '0', 'PENDING_AUDIT', 1, '0', '', '2026-06-05 08:17:59', '2026-06-06 11:56:20', 0);
INSERT INTO `sys_dict_item` VALUES (13, 7, '审核通过', '1', 'APPROVED', 2, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (14, 7, '审核驳回', '2', 'REJECTED', 3, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (136, 7, '已撤回', '3', 'WITHDRAWN', 4, '0', NULL, '2026-11-02 00:00:00', '2026-11-02 00:00:00', 0);
INSERT INTO `sys_dict_item` VALUES (15, 8, '待报价', '0', 'PENDING_QUOTE', 1, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (16, 8, '已报价', '1', 'QUOTED', 2, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (17, 8, '评标中', '2', 'EVALUATING', 3, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (18, 8, '已完成', '3', 'COMPLETED', 4, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (19, 8, '已关闭', '4', 'CLOSED', 5, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (20, 8, '已过期', '5', 'EXPIRED', 6, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (21, 9, '待报价', '0', '0', 1, '0', '报价单级别', '2026-06-05 08:17:59', '2026-06-07 13:16:35', 0);
INSERT INTO `sys_dict_item` VALUES (22, 9, '已报价', '1', '1', 2, '0', '报价单级别', '2026-06-05 08:17:59', '2026-06-07 13:16:41', 0);
INSERT INTO `sys_dict_item` VALUES (23, 9, '平台比价中', '2', '2', 3, '0', '报价单级别', '2026-06-05 08:17:59', '2026-06-07 13:16:55', 0);
INSERT INTO `sys_dict_item` VALUES (24, 9, '已中标', '3', '3', 4, '0', '仅用于明细级别', '2026-06-05 08:17:59', '2026-06-07 13:17:00', 0);
INSERT INTO `sys_dict_item` VALUES (25, 9, '未中标', '4', '4', 5, '0', '仅用于明细级别', '2026-06-05 08:17:59', '2026-06-07 13:17:05', 0);
INSERT INTO `sys_dict_item` VALUES (26, 9, '已过期', '5', '5', 6, '0', '报价单级别', '2026-06-05 08:17:59', '2026-06-07 13:16:12', 0);
INSERT INTO `sys_dict_item` VALUES (27, 10, '待配送', '0', '0', 1, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:40:24', 0);
INSERT INTO `sys_dict_item` VALUES (28, 10, '待配货', '1', '1', 2, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:40:17', 0);
INSERT INTO `sys_dict_item` VALUES (29, 10, '配货完成', '2', '2', 3, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:40:13', 0);
INSERT INTO `sys_dict_item` VALUES (30, 10, '已发货', '3', '3', 4, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:40:08', 0);
INSERT INTO `sys_dict_item` VALUES (31, 10, '门店待收货', '4', '4', 5, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:40:03', 0);
INSERT INTO `sys_dict_item` VALUES (32, 10, '已完结', '5', '5', 6, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:39:58', 0);
INSERT INTO `sys_dict_item` VALUES (33, 10, '履约异常', '6', '6', 7, '0', '', '2026-06-05 08:17:59', '2026-06-11 08:39:46', 0);
INSERT INTO `sys_dict_item` VALUES (34, 11, '启用', '0', 'ENABLED', 1, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (35, 11, '禁用', '1', 'DISABLED', 2, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (36, 12, '待审核', '0', 'PENDING', 1, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (37, 12, '已通过', '1', 'APPROVED', 2, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (38, 12, '已驳回', '2', 'REJECTED', 3, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (137, 12, '已撤回', '3', 'WITHDRAWN', 4, '0', NULL, '2026-11-02 00:00:00', '2026-11-02 00:00:00', 0);
INSERT INTO `sys_dict_item` VALUES (39, 13, '启用', '0', '0', 1, '0', '', '2026-06-05 08:17:59', '2026-06-09 13:14:48', 0);
INSERT INTO `sys_dict_item` VALUES (40, 13, '禁用', '1', '1', 2, '0', '', '2026-06-05 08:17:59', '2026-06-09 13:14:58', 0);
INSERT INTO `sys_dict_item` VALUES (41, 14, '待处理', '0', 'PENDING', 1, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (42, 14, '已询价', '1', 'INQUIRED', 2, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (43, 14, '已完成', '2', 'COMPLETED', 3, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (44, 15, '未汇总', '0', 'NOT_AGGREGATED', 1, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (45, 15, '已汇总', '1', 'AGGREGATED', 2, '0', NULL, '2026-06-05 08:17:59', '2026-06-05 08:17:59', 0);
INSERT INTO `sys_dict_item` VALUES (46, 16, 'T+1 (次日达)', 'T+1', 'T_PLUS_1', 1, '0', '次日送达', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (47, 16, 'T+2 (隔日达)', 'T+2', 'T_PLUS_2', 2, '0', '隔日送达', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (48, 16, 'T+3 (3 天内)', 'T+3', 'T_PLUS_3', 3, '0', '3 天内送达', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (49, 16, 'T+7 (一周内)', 'T+7', 'T_PLUS_7', 4, '0', '一周内送达', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (50, 16, 'T+15 (半月内)', 'T+15', 'T_PLUS_15', 5, '0', '半月内送达', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (51, 17, '快递配送', 'EXPRESS', 'EXPRESS', 1, '0', '通过快递公司配送', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (52, 17, '物流配送', 'LOGISTICS', 'LOGISTICS', 2, '0', '通过物流公司配送', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (53, 17, '自提', 'SELF_PICKUP', 'SELF_PICKUP', 3, '0', '采购方自行提取', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (54, 17, '送货上门', 'DOOR_TO_DOOR', 'DOOR_TO_DOOR', 4, '0', '送货到指定地点', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (55, 18, '无质保', 'NONE', 'NONE', 1, '0', '不提供质保服务', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (56, 18, '7 天质保', 'DAYS_7', 'DAYS_7', 2, '0', '7 天质量保证期', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (57, 18, '15 天质保', 'DAYS_15', 'DAYS_15', 3, '0', '15 天质量保证期', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (58, 18, '30 天质保', 'DAYS_30', 'DAYS_30', 4, '0', '30 天质量保证期', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (59, 18, '90 天质保', 'DAYS_90', 'DAYS_90', 5, '0', '90 天质量保证期', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (60, 18, '180 天质保', 'DAYS_180', 'DAYS_180', 6, '0', '180 天质量保证期', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (61, 18, '一年质保', 'YEAR_1', 'YEAR_1', 7, '0', '一年质量保证期', '2026-06-05 10:35:47', '2026-06-05 10:35:47', 0);
INSERT INTO `sys_dict_item` VALUES (62, 19, '普通', 'NORMAL', 'NORMAL', 1, '0', '普通紧急程度', '2026-06-05 10:40:20', '2026-06-05 10:40:20', 0);
INSERT INTO `sys_dict_item` VALUES (63, 19, '紧急', 'URGENT', 'URGENT', 2, '0', '紧急程度', '2026-06-05 10:40:20', '2026-06-05 10:40:20', 0);
INSERT INTO `sys_dict_item` VALUES (64, 19, '加急', 'EMERGENCY', 'EMERGENCY', 3, '0', '加急程度', '2026-06-05 10:40:20', '2026-06-05 10:40:20', 0);
INSERT INTO `sys_dict_item` VALUES (65, 19, '低', 'LOW', 'LOW', 4, '0', '低紧急程度', '2026-06-05 10:40:20', '2026-06-05 10:40:20', 0);
INSERT INTO `sys_dict_item` VALUES (66, 20, '华为云 OBS', 'HUAWEI_OBS', 'HUAWEI_OBS', 1, '0', '华为云对象存储服务', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (67, 20, '阿里云 OSS', 'ALIYUN_OSS', 'ALIYUN_OSS', 2, '0', '阿里云对象存储服务', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (68, 20, '七牛云 Kodo', 'QINIU_KODO', 'QINIU_KODO', 3, '0', '七牛云对象存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (69, 20, '腾讯云 COS', 'TENCENT_COS', 'TENCENT_COS', 4, '0', '腾讯云对象存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (70, 20, '百度云 BOS', 'BAIDU_BOS', 'BAIDU_BOS', 5, '0', '百度云对象存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (71, 20, '又拍云 USS', 'UPYUN_USS', 'UPYUN_USS', 6, '0', '又拍云存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (72, 20, 'Minio', 'MINIO', 'MINIO', 7, '0', 'Minio 对象存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (73, 20, 'Amazon S3', 'AMAZON_S3', 'AMAZON_S3', 8, '0', '亚马逊 S3 对象存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (74, 20, 'FTP', 'FTP', 'FTP', 9, '0', 'FTP 文件传输协议', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (75, 20, 'SFTP', 'SFTP', 'SFTP', 10, '0', 'SFTP 安全文件传输协议', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (76, 20, 'WebDAV', 'WEBDAV', 'WEBDAV', 11, '0', 'WebDAV 网络分布式创作和版本控制', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (77, 20, 'Google Cloud Storage', 'GOOGLE_CLOUD_STORAGE', 'GOOGLE_CLOUD_STORAGE', 12, '0', '谷歌云存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (78, 20, '本地存储', 'LOCAL', 'LOCAL', 13, '0', '本地文件存储', '2026-06-05 10:44:01', '2026-06-05 10:44:01', 0);
INSERT INTO `sys_dict_item` VALUES (79, 21, 'A级', 'A', 'A', 1, '0', '', '2026-06-07 12:48:58', '2026-06-07 12:49:46', 0);
INSERT INTO `sys_dict_item` VALUES (80, 21, 'B级', 'B', 'B', 2, '0', '', '2026-06-07 12:49:15', '2026-06-07 12:49:50', 0);
INSERT INTO `sys_dict_item` VALUES (81, 21, 'C级', 'C', 'C', 3, '0', '', '2026-06-07 12:49:30', '2026-06-07 12:49:54', 0);
INSERT INTO `sys_dict_item` VALUES (82, 22, '主供', '0', '0', 1, '0', '', '2026-06-07 12:51:19', '2026-06-07 12:51:19', 0);
INSERT INTO `sys_dict_item` VALUES (83, 22, '备选', '1', '1', 2, '0', '', '2026-06-07 12:51:35', '2026-06-07 12:51:35', 0);
INSERT INTO `sys_dict_item` VALUES (88, 24, '待处理', '0', '0', 0, '0', '', '2026-06-07 13:01:55', '2026-06-07 13:01:55', 0);
INSERT INTO `sys_dict_item` VALUES (89, 24, '处理中', '1', '1', 1, '0', '', '2026-06-07 13:02:17', '2026-06-07 13:02:17', 0);
INSERT INTO `sys_dict_item` VALUES (90, 24, '已解决', '2', '2', 2, '0', '', '2026-06-07 13:02:29', '2026-06-07 13:02:29', 0);
INSERT INTO `sys_dict_item` VALUES (91, 24, '已关闭', '3', '3', 3, '0', '', '2026-06-07 13:02:44', '2026-06-07 13:02:44', 0);
INSERT INTO `sys_dict_item` VALUES (92, 24, '已升级', '4', '4', 4, '0', '', '2026-06-07 13:02:57', '2026-06-07 13:02:57', 0);
INSERT INTO `sys_dict_item` VALUES (93, 25, '线上沟通解决', '0', '0', 0, '0', '', '2026-06-07 13:04:27', '2026-06-07 13:04:27', 0);
INSERT INTO `sys_dict_item` VALUES (94, 25, '终止并重新采购', '1', '1', 1, '0', '', '2026-06-07 13:04:38', '2026-06-07 13:04:38', 0);
INSERT INTO `sys_dict_item` VALUES (95, 25, '部分退款', '2', '2', 2, '0', '', '2026-06-07 13:04:50', '2026-06-07 13:04:50', 0);
INSERT INTO `sys_dict_item` VALUES (96, 25, '全额退款', '3', '3', 3, '0', '', '2026-06-07 13:05:03', '2026-06-07 13:05:03', 0);
INSERT INTO `sys_dict_item` VALUES (97, 25, '赔偿处理', '4', '4', 4, '0', '', '2026-06-07 13:05:15', '2026-06-07 13:05:15', 0);
INSERT INTO `sys_dict_item` VALUES (98, 26, '质量问题', 'QUALITY_ISSUE', 'QUALITY_ISSUE', 1, '0', '', '2026-06-07 13:06:18', '2026-06-07 13:06:18', 0);
INSERT INTO `sys_dict_item` VALUES (99, 26, '数量短缺', 'QUANTITY_SHORTAGE', 'QUANTITY_SHORTAGE', 2, '0', '', '2026-06-07 13:06:31', '2026-06-07 13:06:31', 0);
INSERT INTO `sys_dict_item` VALUES (100, 26, '错发商品', 'WRONG_PRODUCT', 'WRONG_PRODUCT', 3, '0', '', '2026-06-07 13:06:44', '2026-06-07 13:06:44', 0);
INSERT INTO `sys_dict_item` VALUES (101, 26, '延迟配送', 'DELAY_DELIVERY', 'DELAY_DELIVERY', 4, '0', '', '2026-06-07 13:07:02', '2026-06-07 13:07:02', 0);
INSERT INTO `sys_dict_item` VALUES (102, 26, '价格争议', 'PRICE_DISPUTE', 'PRICE_DISPUTE', 5, '0', '', '2026-06-07 13:07:15', '2026-06-07 13:07:15', 0);
INSERT INTO `sys_dict_item` VALUES (103, 26, '其他异常', 'OTHER', 'OTHER', 6, '0', '', '2026-06-07 13:07:30', '2026-06-07 13:07:30', 0);
INSERT INTO `sys_dict_item` VALUES (104, 27, '配货中', '0', '0', 1, '0', '', '2026-06-07 13:11:02', '2026-06-07 13:11:02', 0);
INSERT INTO `sys_dict_item` VALUES (105, 27, '配货完成', '1', '1', 2, '0', '', '2026-06-07 13:11:17', '2026-06-07 13:11:17', 0);
INSERT INTO `sys_dict_item` VALUES (106, 27, '已发货', '2', '2', 3, '0', '', '2026-06-07 13:11:30', '2026-06-07 13:11:30', 0);
INSERT INTO `sys_dict_item` VALUES (107, 9, '部分中标', '6', '6', 7, '0', '', '2026-06-07 13:15:47', '2026-06-07 13:15:47', 0);
INSERT INTO `sys_dict_item` VALUES (108, 9, '已关闭', '7', '7', 8, '0', '', '2026-06-07 13:16:02', '2026-06-07 13:16:02', 0);
INSERT INTO `sys_dict_item` VALUES (109, 28, '自动', '0', '0', 1, '0', '', '2026-06-07 16:55:53', '2026-06-07 16:55:53', 0);
INSERT INTO `sys_dict_item` VALUES (110, 28, '手动', '1', '1', 2, '0', '', '2026-06-07 16:56:06', '2026-06-07 16:56:06', 0);
INSERT INTO `sys_dict_item` VALUES (138, 28, '直接询价', '2', '2', 3, '0', '', '2026-11-02 12:35:00', '2026-11-02 12:35:00', 0);
INSERT INTO `sys_dict_item` VALUES (111, 29, '未读', '0', '0', 1, '0', '', '2026-06-07 17:15:50', '2026-06-07 17:15:50', 0);
INSERT INTO `sys_dict_item` VALUES (112, 29, '已读', '1', '1', 2, '0', '', '2026-06-07 17:16:07', '2026-06-07 17:16:07', 0);
INSERT INTO `sys_dict_item` VALUES (113, 30, '门店', '0', '0', 1, '0', '', '2026-06-07 17:19:11', '2026-06-07 17:19:11', 0);
INSERT INTO `sys_dict_item` VALUES (114, 30, '供应商', '1', '1', 2, '0', '', '2026-06-07 17:19:20', '2026-06-07 17:19:20', 0);
INSERT INTO `sys_dict_item` VALUES (115, 30, '管理员', '2', '2', 3, '0', '', '2026-06-07 17:19:28', '2026-06-07 17:19:28', 0);
INSERT INTO `sys_dict_item` VALUES (116, 31, '华北', '0', '0', 1, '0', '', '2026-06-07 18:24:53', '2026-06-07 18:24:53', 0);
INSERT INTO `sys_dict_item` VALUES (117, 31, '东北', '1', '1', 2, '0', '', '2026-06-07 18:25:12', '2026-06-07 18:25:12', 0);
INSERT INTO `sys_dict_item` VALUES (118, 31, '华东', '2', '2', 3, '0', '', '2026-06-07 18:25:30', '2026-06-07 18:25:30', 0);
INSERT INTO `sys_dict_item` VALUES (119, 31, '华中', '3', '3', 4, '0', '', '2026-06-07 18:25:47', '2026-06-07 18:25:47', 0);
INSERT INTO `sys_dict_item` VALUES (120, 31, '华南', '4', '4', 5, '0', '', '2026-06-07 18:26:05', '2026-06-07 18:26:05', 0);
INSERT INTO `sys_dict_item` VALUES (121, 31, '西南', '5', '5', 6, '0', '', '2026-06-07 18:26:23', '2026-06-07 18:26:23', 0);
INSERT INTO `sys_dict_item` VALUES (122, 31, '西北', '6', '6', 7, '0', '', '2026-06-07 18:26:37', '2026-06-07 18:26:37', 0);
INSERT INTO `sys_dict_item` VALUES (123, 32, '业务规则', 'business', 'business', 1, '0', '', '2026-06-07 18:47:53', '2026-06-07 18:47:53', 0);
INSERT INTO `sys_dict_item` VALUES (124, 32, '系统配置', 'system', 'system', 2, '0', '', '2026-06-07 18:48:02', '2026-06-07 18:48:02', 0);
INSERT INTO `sys_dict_item` VALUES (125, 32, '库存设置', 'inventory', 'inventory', 3, '0', '', '2026-06-07 18:48:17', '2026-06-07 18:48:17', 0);
INSERT INTO `sys_dict_item` VALUES (126, 32, '价格设置', 'price', 'price', 4, '0', '', '2026-06-07 18:48:30', '2026-06-07 18:48:30', 0);
INSERT INTO `sys_dict_item` VALUES (127, 33, '业务通知', 'business', 'business', 1, '0', '', '2026-06-07 19:01:27', '2026-06-07 19:01:27', 0);
INSERT INTO `sys_dict_item` VALUES (128, 33, '预警提醒', 'warning', 'warning', 2, '0', '', '2026-06-07 19:01:46', '2026-06-07 19:01:46', 0);
INSERT INTO `sys_dict_item` VALUES (129, 33, '系统消息', 'system', 'system', 3, '0', '', '2026-06-07 19:02:00', '2026-06-07 19:02:00', 0);
INSERT INTO `sys_dict_item` VALUES (130, 10, '部分收货', '7', '7', 8, '0', '', '2026-06-11 08:39:19', '2026-06-11 08:39:19', 0);
INSERT INTO `sys_dict_item` VALUES (131, 10, '部分异常', '8', '8', 9, '0', '', '2026-06-11 08:39:37', '2026-06-11 08:39:37', 0);
INSERT INTO `sys_dict_item` VALUES (132, 34, '待收货', '0', '0', 1, '0', '', '2026-06-11 18:09:28', '2026-06-11 18:09:28', 0);
INSERT INTO `sys_dict_item` VALUES (133, 34, '已收货', '1', '1', 2, '0', '', '2026-06-11 18:09:37', '2026-06-11 18:09:37', 0);
INSERT INTO `sys_dict_item` VALUES (134, 34, '部分收货', '2', '2', 3, '0', '', '2026-06-11 18:09:54', '2026-06-11 18:09:54', 0);
INSERT INTO `sys_dict_item` VALUES (135, 34, '异常', '3', '3', 4, '0', '', '2026-06-11 18:10:07', '2026-06-11 18:10:07', 0);

-- ----------------------------
-- Table structure for sys_distributed_lock
-- ----------------------------
DROP TABLE IF EXISTS `sys_distributed_lock`;
CREATE TABLE `sys_distributed_lock`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `lock_key` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '锁的唯一标识（如：定时任务名称）',
  `lock_id` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '锁的持有者ID（UUID）',
  `expire_time` datetime NOT NULL COMMENT '锁过期时间',
  `create_time` datetime NOT NULL COMMENT '创建时间',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_lock_key`(`lock_key` ASC) USING BTREE,
  INDEX `idx_expire_time`(`expire_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 46 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '分布式锁表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_distributed_lock
-- ----------------------------

-- ----------------------------
-- Table structure for sys_log
-- ----------------------------
DROP TABLE IF EXISTS `sys_log`;
CREATE TABLE `sys_log`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '日志ID',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作人姓名',
  `operation_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作类型',
  `operation_content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '操作内容',
  `module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作模块',
  `business_id` bigint NULL DEFAULT NULL COMMENT '关联业务ID',
  `ip` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '操作IP',
  `source` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'admin' COMMENT '操作来源：admin-管理后台, store-门店小程序, supplier-供应商小程序',
  `operation_time` datetime NULL DEFAULT NULL COMMENT '操作时间',
  `result` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '操作结果: 0-成功 1-失败',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_operator`(`operator_id` ASC) USING BTREE,
  INDEX `idx_module`(`module` ASC) USING BTREE,
  INDEX `idx_operation_time`(`operation_time` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 939 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '操作日志表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_log
-- ----------------------------

-- ----------------------------
-- Table structure for sys_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_menu`;
CREATE TABLE `sys_menu`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '菜单ID',
  `parent_id` bigint NULL DEFAULT 0 COMMENT '父菜单ID',
  `menu_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '菜单名称',
  `menu_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '菜单编码',
  `menu_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'menu' COMMENT '菜单类型: directory-目录 menu-菜单 button-按钮',
  `module` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '所属模块',
  `icon` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '菜单图标',
  `path` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '路由路径',
  `component` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '组件路径',
  `permission` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '权限标识',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序号',
  `visible` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '是否可见: 0-显示 1-隐藏',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_menu_code`(`menu_code` ASC) USING BTREE,
  INDEX `idx_parent`(`parent_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7004 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '菜单表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_menu
-- ----------------------------
INSERT INTO `sys_menu` VALUES (1, 7000, '要货审核', 'purchase_request', 'menu', NULL, 'DocumentChecked', '/purchase-request', 'purchase-request/index', 'purchaseRequest:view', 1, '0', '0', '要货审核', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (2, 7000, '询价管理', 'inquiry', 'menu', NULL, 'Search', '/inquiry', 'inquiry/index', 'inquiry:view', 2, '0', '0', '询价管理', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (3, 7000, '采购履约', 'purchase_order', 'menu', NULL, 'List', '/purchase-order', 'purchase-order/index', 'purchaseOrder:view', 3, '0', '0', '采购履约', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (4, 7001, '商品管理', 'product', 'directory', NULL, 'Goods', '/product', '', 'product:view', 1, '0', '0', '商品管理', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (6, 7001, '门店管理', 'store', 'menu', NULL, 'OfficeBuilding', '/store', 'store/index', 'store:view', 2, '0', '0', '门店管理', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (7, 0, '门店详情', 'store_detail', 'menu', NULL, 'OfficeBuilding', '/store/detail/:id', 'store/detail', 'store:detail:view', 999, '1', '0', '门店详情（隐藏）', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (8, 7001, '供应商管理', 'supplier', 'menu', NULL, 'UserFilled', '/supplier', 'supplier/index', 'supplier:view', 3, '0', '0', '供应商管理', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (9, 0, '供应商档案', 'supplier_detail', 'menu', NULL, 'UserFilled', '/supplier/detail/:id', 'supplier/detail', 'supplier:detail:view', 999, '1', '0', '供应商档案（隐藏）', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (10, 0, '数据报表', 'report', 'directory', NULL, 'DataLine', '/report', '', 'report:view', 3, '0', '0', '数据报表', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (11, 0, '系统管理', 'system', 'directory', NULL, 'Setting', '/system', '', 'system:view', 4, '0', '0', '系统管理', '2026-05-31 08:47:27', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (12, 4, '商品列表', 'product_list', 'menu', NULL, 'Goods', '/product', 'product/index', 'product:list:view', 1, '0', '0', '商品列表', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (13, 4, '商品分类', 'product_category', 'menu', NULL, 'CollectionTag', '/product/category', 'product/category', 'product:category:view', 2, '0', '0', '商品分类', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (14, 4, '供应商绑定', 'product_binding', 'menu', NULL, 'Link', '/product/binding', 'product/binding', 'product:binding:view', 3, '0', '0', '供应商绑定', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (15, 11, '用户管理', 'system_user', 'menu', NULL, 'User', '/system/user', 'system/user-management', 'system:user:view', 1, '0', '0', '用户管理', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (16, 11, '角色管理', 'system_role', 'menu', NULL, 'Avatar', '/system/role', 'system/role-management', 'system:role:view', 2, '0', '0', '角色管理', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (18, 11, '菜单管理', 'system_menu', 'menu', NULL, 'Menu', '/system/menu', 'system/menu-management', 'system:menu:view', 4, '0', '0', '菜单管理', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (19, 11, '数据字典', 'system_dictionary', 'menu', NULL, 'Document', '/system/dictionary', 'system/dictionary', 'system:dictionary:view', 5, '0', '0', '数据字典', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (20, 11, '系统参数', 'system_config', 'menu', NULL, 'Tools', '/system/config', 'system/config', 'system:config:view', 6, '0', '0', '系统参数', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (21, 11, '操作日志', 'system_logs', 'menu', NULL, 'DocumentCopy', '/system/logs', 'system/logs', 'system:logs:view', 7, '0', '0', '操作日志', '2026-05-31 08:47:27', '2026-05-31 08:47:27', 0);
INSERT INTO `sys_menu` VALUES (22, 11, '消息配置', 'system_message', 'menu', NULL, 'ChatDotRound', '/system/message', 'system/message', 'system:message:config:view', 8, '0', '0', '消息配置', '2026-05-31 08:47:27', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (23, 11, '消息管理', 'message', 'menu', NULL, 'Message', '/message', 'message/index', 'system:message:view', 9, '0', '0', '消息管理', '2026-05-31 08:47:27', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (24, 7000, '履约异常', 'purchase_order_abnormal', 'menu', NULL, 'WarningFilled', '/purchase-order/abnormal', 'purchase-order/abnormal', 'purchaseOrder:abnormal:view', 4, '0', '0', '履约异常管理', '2026-06-05 16:56:07', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (176, 11, '文件管理', 'file', 'directory', NULL, 'Folder', '/file', '', 'file:view', 10, '0', '0', '文件管理', '2026-06-04 15:23:20', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (177, 176, '文件配置', 'file-config', 'menu', NULL, 'Setting', '/file/config', 'file/file-config/index', 'file:config:view', 1, '0', '0', '文件配置', '2026-06-04 15:23:20', '2026-06-04 15:31:11', 0);
INSERT INTO `sys_menu` VALUES (178, 176, '文件列表', 'file-manage', 'menu', NULL, 'Files', '/file/manage', 'file/file-manage/index', 'file:list:view', 2, '0', '0', '文件列表', '2026-06-04 15:24:43', '2026-06-04 15:30:05', 0);
INSERT INTO `sys_menu` VALUES (1000, 10, '报表中心', 'report_overview', 'menu', NULL, 'DataLine', '/report', 'report/index', 'report:view', 1, '0', '0', '数据报表首页', '2026-11-01 10:00:00', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (7000, 0, '采购管理', 'purchase', 'directory', NULL, 'ShoppingCart', '/purchase', '', 'purchase:view', 1, '0', '0', '采购管理（要货/询价/采购/异常）', '2026-11-01 10:00:00', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (7001, 0, '基础档案', 'basic', 'directory', NULL, 'Files', '/basic', '', 'basic:view', 2, '0', '0', '基础档案（商品/门店/供应商）', '2026-11-01 10:00:00', '2026-11-01 10:00:00', 0);
INSERT INTO `sys_menu` VALUES (2001, 15, '新增用户', 'system_user_add', 'button', NULL, NULL, NULL, NULL, 'system:user:add', 1, '1', '0', '用户管理-新增用户', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2002, 15, '编辑用户', 'system_user_edit', 'button', NULL, NULL, NULL, NULL, 'system:user:edit', 2, '1', '0', '用户管理-编辑/启停用', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2003, 15, '删除用户', 'system_user_delete', 'button', NULL, NULL, NULL, NULL, 'system:user:delete', 3, '1', '0', '用户管理-删除用户', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2004, 15, '重置密码', 'system_user_reset_password', 'button', NULL, NULL, NULL, NULL, 'system:user:reset-password', 4, '1', '0', '用户管理-重置密码', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2005, 16, '新增角色', 'system_role_add', 'button', NULL, NULL, NULL, NULL, 'system:role:add', 1, '1', '0', '角色管理-新增角色', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2006, 16, '编辑角色', 'system_role_edit', 'button', NULL, NULL, NULL, NULL, 'system:role:edit', 2, '1', '0', '角色管理-编辑/启停用', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2007, 16, '删除角色', 'system_role_delete', 'button', NULL, NULL, NULL, NULL, 'system:role:delete', 3, '1', '0', '角色管理-删除角色', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2008, 16, '分配权限', 'system_role_assign', 'button', NULL, NULL, NULL, NULL, 'system:role:assign', 4, '1', '0', '角色管理-分配菜单权限', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2009, 18, '新增菜单', 'system_menu_add', 'button', NULL, NULL, NULL, NULL, 'system:menu:add', 1, '1', '0', '菜单管理-新增菜单', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2010, 18, '编辑菜单', 'system_menu_edit', 'button', NULL, NULL, NULL, NULL, 'system:menu:edit', 2, '1', '0', '菜单管理-编辑/启停用', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2011, 18, '删除菜单', 'system_menu_delete', 'button', NULL, NULL, NULL, NULL, 'system:menu:delete', 3, '1', '0', '菜单管理-删除菜单', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2012, 19, '维护字典', 'system_dictionary_edit', 'button', NULL, NULL, NULL, NULL, 'system:dictionary:edit', 1, '1', '0', '数据字典-新增/编辑/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2013, 20, '维护参数', 'system_config_edit', 'button', NULL, NULL, NULL, NULL, 'system:config:edit', 1, '1', '0', '系统参数-新增/编辑/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2014, 22, '维护消息配置', 'system_message_edit', 'button', NULL, NULL, NULL, NULL, 'system:message:edit', 1, '1', '0', '消息配置-新增/编辑/启停用', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2015, 23, '发送通知', 'system_message_send', 'button', NULL, NULL, NULL, NULL, 'system:message:send', 2, '1', '0', '消息管理-发送通知', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2016, 177, '维护文件配置', 'file_config_edit', 'button', NULL, NULL, NULL, NULL, 'file:config:edit', 1, '1', '0', '文件配置-新增/编辑/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2017, 178, '删除文件', 'file_delete', 'button', NULL, NULL, NULL, NULL, 'file:delete', 1, '1', '0', '文件列表-删除文件', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2018, 1, '要货审核', 'purchase_request_audit', 'button', NULL, NULL, NULL, NULL, 'purchaseRequest:audit', 1, '1', '0', '要货审核-审核/批量审核', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2019, 1, '导入汇总', 'purchase_request_import', 'button', NULL, NULL, NULL, NULL, 'purchaseRequest:import', 2, '1', '0', '要货审核-导入汇总', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2020, 2, '创建询价', 'inquiry_create', 'button', NULL, NULL, NULL, NULL, 'inquiry:create', 1, '1', '0', '询价管理-自动/手动/直接询价', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2021, 2, '定标与报价操作', 'inquiry_award', 'button', NULL, NULL, NULL, NULL, 'inquiry:award', 2, '1', '0', '询价管理-选中/取消/调价/分配/关闭', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2022, 3, '生成采购单', 'purchase_order_create', 'button', NULL, NULL, NULL, NULL, 'purchaseOrder:create', 1, '1', '0', '采购履约-生成采购单', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2023, 3, '编辑采购单', 'purchase_order_edit', 'button', NULL, NULL, NULL, NULL, 'purchaseOrder:edit', 2, '1', '0', '采购履约-编辑采购单', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2024, 24, '处理异常', 'purchase_order_abnormal_handle', 'button', NULL, NULL, NULL, NULL, 'purchaseOrder:abnormal:handle', 1, '1', '0', '履约异常-标记/处理/关闭', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2025, 12, '维护商品', 'product_edit', 'button', NULL, NULL, NULL, NULL, 'product:edit', 1, '1', '0', '商品列表-新增/编辑/上下架/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2026, 13, '维护分类', 'product_category_edit', 'button', NULL, NULL, NULL, NULL, 'product:category:edit', 1, '1', '0', '商品分类-新增/编辑/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2027, 14, '维护供应商绑定', 'product_binding_edit', 'button', NULL, NULL, NULL, NULL, 'product:binding:edit', 1, '1', '0', '供应商绑定-绑定/解绑', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2028, 6, '维护门店', 'store_edit', 'button', NULL, NULL, NULL, NULL, 'store:edit', 1, '1', '0', '门店管理-新增/编辑/启停用/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2029, 6, '维护门店账号', 'store_account_edit', 'button', NULL, NULL, NULL, NULL, 'store:account:edit', 2, '1', '0', '门店账号-新增/编辑/启停用/重置密码', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2030, 8, '维护供应商', 'supplier_edit', 'button', NULL, NULL, NULL, NULL, 'supplier:edit', 1, '1', '0', '供应商管理-新增/编辑/启停用/删除', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2031, 8, '供应商审核', 'supplier_audit', 'button', NULL, NULL, NULL, NULL, 'supplier:audit', 2, '1', '0', '供应商管理-准入审核', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2032, 8, '维护供应商账号', 'supplier_account_edit', 'button', NULL, NULL, NULL, NULL, 'supplier:account:edit', 3, '1', '0', '供应商账号-新增/编辑/启停用/重置密码', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
INSERT INTO `sys_menu` VALUES (2033, 1000, '导出报表', 'report_export', 'button', NULL, NULL, NULL, NULL, 'report:export', 1, '1', '0', '报表中心-导出', '2026-11-05 00:00:00', '2026-11-05 00:00:00', 0);
-- ----------------------------
-- Table structure for sys_notice_config
-- ----------------------------
DROP TABLE IF EXISTS `sys_notice_config`;
CREATE TABLE `sys_notice_config`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '配置ID',
  `notice_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '通知名称',
  `notice_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '通知编码',
  `notice_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT 'business' COMMENT '通知类型: business-业务通知 warning-预警提醒 system-系统消息',
  `sms_enabled` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '短信通知: 0-关闭 1-开启',
  `sys_enabled` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '1' COMMENT '系统站内信: 0-关闭 1-开启',
  `email_enabled` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '邮件推送: 0-关闭 1-开启',
  `trigger_rule` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '触发规则说明',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_notice_code`(`notice_code` ASC) USING BTREE,
  INDEX `idx_notice_type`(`notice_type` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 7 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '消息通知配置表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_notice_config
-- ----------------------------
INSERT INTO `sys_notice_config` VALUES (2, '要货审核通知', 'PURCHASE_REQUEST', 'business', '1', '0', '1', '门店提交要货申请时通知管理员；管理员审核通过或驳回时通知门店', '包含：新要货申请、审核通过、审核驳回', '0', '2026-06-04 12:27:54', '2026-06-07 15:41:21', 0);
INSERT INTO `sys_notice_config` VALUES (3, '询价报价通知', 'INQUIRY', 'business', '1', '0', '1', '询价单创建时通知供应商；供应商提交报价时通知管理员；评标完成时通知供应商中标/未中标', '包含：询价邀请、报价提交、中标通知、未中标通知', '0', '2026-06-04 12:27:54', '2026-06-07 15:41:22', 0);
INSERT INTO `sys_notice_config` VALUES (4, '采购履约通知', 'PURCHASE_ORDER', 'business', '1', '0', '1', '采购单创建时通知供应商；供应商发货时通知门店；门店确认收货时通知供应商；履约异常时通知供应商和管理员', '包含：新采购单、发货通知、收货确认、履约异常', '0', '2026-06-04 12:27:54', '2026-06-07 15:41:23', 0);
INSERT INTO `sys_notice_config` VALUES (5, '系统通知', 'SYSTEM', 'system', '1', '0', '1', '系统级通知，如系统维护公告、版本更新提醒等', '系统广播消息', '0', '2026-06-04 12:27:54', '2026-06-07 15:41:24', 0);

-- ----------------------------
-- Table structure for sys_notification
-- ----------------------------
DROP TABLE IF EXISTS `sys_notification`;
CREATE TABLE `sys_notification`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '通知ID',
  `receiver_id` bigint NOT NULL COMMENT '接收人ID',
  `receiver_type` tinyint NULL DEFAULT 0 COMMENT '接收人类型: 0-门店 1-供应商 2-平台管理员',
  `title` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '通知标题',
  `content` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL COMMENT '通知内容',
  `notify_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '通知类型',
  `notify_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '通知编码',
  `is_read` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '是否已读: 0-未读 1-已读',
  `read_time` datetime NULL DEFAULT NULL COMMENT '阅读时间',
  `push_channel` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '推送渠道: 0-站内 1-小程序模板 2-全部',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_receiver`(`receiver_id` ASC, `receiver_type` ASC) USING BTREE,
  INDEX `idx_unread`(`is_read` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 271 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '消息通知表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_notification
-- ----------------------------

-- ----------------------------
-- Table structure for sys_role
-- ----------------------------
DROP TABLE IF EXISTS `sys_role`;
CREATE TABLE `sys_role`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '角色ID',
  `role_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色名称',
  `role_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '角色编码',
  `description` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '角色描述',
  `sort_order` int NULL DEFAULT 0 COMMENT '排序号',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_role_code`(`role_code` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 6 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '角色表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_role
-- ----------------------------
INSERT INTO `sys_role` VALUES (1, '超级管理员', 'SUPER_ADMIN', '系统最高权限角色', 1, '0', '2026-05-30 15:44:54', '2026-06-09 13:45:30', 0);
INSERT INTO `sys_role` VALUES (2, '采购运营', 'PURCHASE_OP', '采购业务操作权限', 2, '0', '2026-05-30 15:44:54', '2026-05-30 15:44:54', 0);
INSERT INTO `sys_role` VALUES (3, '门店管理员', 'STORE_MGR', '门店数据查看权限', 3, '0', '2026-05-30 15:44:54', '2026-05-30 15:44:54', 0);
INSERT INTO `sys_role` VALUES (4, '供应商', 'SUPPLIER', '供应商端操作权限', 4, '0', '2026-05-30 15:44:54', '2026-05-30 15:44:54', 0);

-- ----------------------------
-- Table structure for sys_role_menu
-- ----------------------------
DROP TABLE IF EXISTS `sys_role_menu`;
CREATE TABLE `sys_role_menu`  (
  `role_id` bigint NOT NULL,
  `menu_id` bigint NOT NULL,
  PRIMARY KEY (`role_id`, `menu_id`) USING BTREE,
  INDEX `idx_menu`(`menu_id` ASC) USING BTREE,
  CONSTRAINT `sys_role_menu_ibfk_1` FOREIGN KEY (`role_id`) REFERENCES `sys_role` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT,
  CONSTRAINT `sys_role_menu_ibfk_2` FOREIGN KEY (`menu_id`) REFERENCES `sys_menu` (`id`) ON DELETE CASCADE ON UPDATE RESTRICT
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_role_menu
-- ----------------------------
INSERT INTO `sys_role_menu` VALUES (1, 1);
INSERT INTO `sys_role_menu` VALUES (2, 1);
INSERT INTO `sys_role_menu` VALUES (1, 2);
INSERT INTO `sys_role_menu` VALUES (2, 2);
INSERT INTO `sys_role_menu` VALUES (1, 3);
INSERT INTO `sys_role_menu` VALUES (2, 3);
INSERT INTO `sys_role_menu` VALUES (1, 4);
INSERT INTO `sys_role_menu` VALUES (2, 4);
INSERT INTO `sys_role_menu` VALUES (1, 6);
INSERT INTO `sys_role_menu` VALUES (2, 6);
INSERT INTO `sys_role_menu` VALUES (1, 7);
INSERT INTO `sys_role_menu` VALUES (2, 7);
INSERT INTO `sys_role_menu` VALUES (1, 8);
INSERT INTO `sys_role_menu` VALUES (2, 8);
INSERT INTO `sys_role_menu` VALUES (1, 9);
INSERT INTO `sys_role_menu` VALUES (2, 9);
INSERT INTO `sys_role_menu` VALUES (1, 10);
INSERT INTO `sys_role_menu` VALUES (2, 10);
INSERT INTO `sys_role_menu` VALUES (1, 11);
INSERT INTO `sys_role_menu` VALUES (1, 12);
INSERT INTO `sys_role_menu` VALUES (2, 12);
INSERT INTO `sys_role_menu` VALUES (1, 13);
INSERT INTO `sys_role_menu` VALUES (2, 13);
INSERT INTO `sys_role_menu` VALUES (1, 14);
INSERT INTO `sys_role_menu` VALUES (2, 14);
INSERT INTO `sys_role_menu` VALUES (1, 15);
INSERT INTO `sys_role_menu` VALUES (1, 16);
INSERT INTO `sys_role_menu` VALUES (1, 18);
INSERT INTO `sys_role_menu` VALUES (1, 19);
INSERT INTO `sys_role_menu` VALUES (1, 20);
INSERT INTO `sys_role_menu` VALUES (1, 21);
INSERT INTO `sys_role_menu` VALUES (1, 22);
INSERT INTO `sys_role_menu` VALUES (1, 23);
INSERT INTO `sys_role_menu` VALUES (1, 24);
INSERT INTO `sys_role_menu` VALUES (1, 176);
INSERT INTO `sys_role_menu` VALUES (1, 177);
INSERT INTO `sys_role_menu` VALUES (1, 178);
INSERT INTO `sys_role_menu` VALUES (1, 7000);
INSERT INTO `sys_role_menu` VALUES (1, 7001);
INSERT INTO `sys_role_menu` VALUES (1, 1000);
INSERT INTO `sys_role_menu` VALUES (2, 7000);
INSERT INTO `sys_role_menu` VALUES (2, 7001);
INSERT INTO `sys_role_menu` VALUES (2, 1000);
-- 超级管理员：按钮动作权限（全部授予）
INSERT INTO `sys_role_menu` VALUES (1, 2001);
INSERT INTO `sys_role_menu` VALUES (1, 2002);
INSERT INTO `sys_role_menu` VALUES (1, 2003);
INSERT INTO `sys_role_menu` VALUES (1, 2004);
INSERT INTO `sys_role_menu` VALUES (1, 2005);
INSERT INTO `sys_role_menu` VALUES (1, 2006);
INSERT INTO `sys_role_menu` VALUES (1, 2007);
INSERT INTO `sys_role_menu` VALUES (1, 2008);
INSERT INTO `sys_role_menu` VALUES (1, 2009);
INSERT INTO `sys_role_menu` VALUES (1, 2010);
INSERT INTO `sys_role_menu` VALUES (1, 2011);
INSERT INTO `sys_role_menu` VALUES (1, 2012);
INSERT INTO `sys_role_menu` VALUES (1, 2013);
INSERT INTO `sys_role_menu` VALUES (1, 2014);
INSERT INTO `sys_role_menu` VALUES (1, 2015);
INSERT INTO `sys_role_menu` VALUES (1, 2016);
INSERT INTO `sys_role_menu` VALUES (1, 2017);
INSERT INTO `sys_role_menu` VALUES (1, 2018);
INSERT INTO `sys_role_menu` VALUES (1, 2019);
INSERT INTO `sys_role_menu` VALUES (1, 2020);
INSERT INTO `sys_role_menu` VALUES (1, 2021);
INSERT INTO `sys_role_menu` VALUES (1, 2022);
INSERT INTO `sys_role_menu` VALUES (1, 2023);
INSERT INTO `sys_role_menu` VALUES (1, 2024);
INSERT INTO `sys_role_menu` VALUES (1, 2025);
INSERT INTO `sys_role_menu` VALUES (1, 2026);
INSERT INTO `sys_role_menu` VALUES (1, 2027);
INSERT INTO `sys_role_menu` VALUES (1, 2028);
INSERT INTO `sys_role_menu` VALUES (1, 2029);
INSERT INTO `sys_role_menu` VALUES (1, 2030);
INSERT INTO `sys_role_menu` VALUES (1, 2031);
INSERT INTO `sys_role_menu` VALUES (1, 2032);
INSERT INTO `sys_role_menu` VALUES (1, 2033);
-- 采购运营：仅业务动作权限
INSERT INTO `sys_role_menu` VALUES (2, 2018);
INSERT INTO `sys_role_menu` VALUES (2, 2019);
INSERT INTO `sys_role_menu` VALUES (2, 2020);
INSERT INTO `sys_role_menu` VALUES (2, 2021);
INSERT INTO `sys_role_menu` VALUES (2, 2022);
INSERT INTO `sys_role_menu` VALUES (2, 2023);
INSERT INTO `sys_role_menu` VALUES (2, 2024);
INSERT INTO `sys_role_menu` VALUES (2, 2025);
INSERT INTO `sys_role_menu` VALUES (2, 2026);
INSERT INTO `sys_role_menu` VALUES (2, 2027);
INSERT INTO `sys_role_menu` VALUES (2, 2028);
INSERT INTO `sys_role_menu` VALUES (2, 2029);
INSERT INTO `sys_role_menu` VALUES (2, 2030);
INSERT INTO `sys_role_menu` VALUES (2, 2031);
INSERT INTO `sys_role_menu` VALUES (2, 2032);
INSERT INTO `sys_role_menu` VALUES (2, 2033);

-- ----------------------------
-- Table structure for sys_user
-- ----------------------------
DROP TABLE IF EXISTS `sys_user`;
CREATE TABLE `sys_user`  (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '用户ID',
  `username` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '用户名',
  `password` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '密码(BCrypt加密)',
  `real_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '真实姓名',
  `phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '手机号',
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '邮箱',
  `role_id` bigint NULL DEFAULT NULL COMMENT '角色ID',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-禁用',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除: 0-未删 1-已删',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_username`(`username` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE,
  INDEX `idx_deleted`(`deleted` ASC) USING BTREE
) ENGINE = InnoDB AUTO_INCREMENT = 5 CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '系统用户表' ROW_FORMAT = DYNAMIC;

-- ----------------------------
-- Records of sys_user
-- ----------------------------
INSERT INTO `sys_user` VALUES (1, 'admin', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '超级管理员', '***', '***', 1, '0', '2026-05-30 15:44:54', '2026-06-15 10:01:46', 0);
INSERT INTO `sys_user` VALUES (4, 'test', '$2a$10$Bp1L2.m8qSsnmIywb5jDZuaQPJDHX.sKZg6IpN84dzRtktVOsc5Zi', '张三', '***', '***', 1, '0', '2026-06-15 18:03:29', '2026-06-15 18:03:29', 0);

SET FOREIGN_KEY_CHECKS = 1;
-- ============================================================
-- 门店仓储（WMS）一期：门店仓 + 库存 + 收货自动入库 + 库存流水
-- 日期：2026-11-18    分支：wms-dev
--
-- 执行方式（脚本可重复执行）：
--   已并入 supply_chain.sql，随文件自上而下执行
--
-- 内容：
--   1) 5 张 wms_ 表：仓库、库存、入库单、入库明细、库存流水
--   2) 为存量门店补建门店仓
--   3) 期初回补：把已结案收货（status 1-已收货 / 2-部分收货）的
--      「实收 - 破损」按门店+商品汇总成期初入库单、库存行与流水
--   4) 管理端「仓储管理」菜单与 wms* 动作码授权
--
-- 约定：
--   - 出库单、盘点单、调拨单不在本期，表到对应阶段再建；
--     wms_inventory.locked_qty / unit_cost 先建列，本期恒为 0。
--   - 唯一索引沿用本仓既有写法 (IF(deleted = 0, 0, NULL))，逻辑删除后不占用编码。
--   - 异常未结案（status 3-异常）的收货不回补库存。
-- ============================================================

-- ------------------------------------------------------------
-- 1) 表结构
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wms_warehouse` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '仓库ID',
  `warehouse_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '仓库编码',
  `warehouse_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '仓库名称',
  `warehouse_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '仓库类型: 0-门店仓 1-总仓(预留)',
  `store_id` bigint NULL DEFAULT NULL COMMENT '归属门店ID（门店仓必填）',
  `address` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '地址',
  `contact_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '联系人',
  `contact_phone` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '联系电话',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '0' COMMENT '状态: 0-启用 1-停用',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_warehouse_code`(`warehouse_code` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  UNIQUE INDEX `uk_warehouse_store`(`store_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store`(`store_id` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '仓库表（门店仓）' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_inventory` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '库存ID',
  `warehouse_id` bigint NOT NULL COMMENT '仓库ID',
  `store_id` bigint NOT NULL COMMENT '门店ID（冗余，便于门店端免联表查询）',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位',
  `quantity` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '库存数量',
  `locked_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '占用数量（调拨/待出库占用，本期恒为0）',
  `unit_cost` decimal(10, 4) NOT NULL DEFAULT 0.0000 COMMENT '库存单位成本（本期不落账）',
  `version` int NOT NULL DEFAULT 0 COMMENT '乐观锁版本号',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_inventory`(`warehouse_id` ASC, `product_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store_product`(`store_id` ASC, `product_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '库存表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_inbound_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '入库单ID',
  `inbound_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '入库单号',
  `warehouse_id` bigint NOT NULL COMMENT '仓库ID',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `inbound_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '1' COMMENT '入库类型: 1-采购入库 2-退货入库 3-盘盈入库 4-调拨入库 5-期初入库 6-其他入库',
  `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '来源单据类型: receiving_record/init/manual',
  `source_id` bigint NULL DEFAULT NULL COMMENT '来源单据ID（人工入库为空）',
  `source_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '来源单据编号',
  `order_id` bigint NULL DEFAULT NULL COMMENT '采购单ID',
  `supplier_id` bigint NULL DEFAULT NULL COMMENT '供应商ID',
  `supplier_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '供应商名称',
  `total_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '入库数量合计（商品单位不统一，仅作账面登记，不可跨行展示）',
  `total_amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '入库总金额',
  `inbound_time` datetime NULL DEFAULT NULL COMMENT '入库时间',
  `status` varchar(32) NOT NULL DEFAULT '2' COMMENT '状态: 2-已入库 3-已作废',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '操作人名称',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_inbound_no`(`inbound_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  UNIQUE INDEX `uk_inbound_source`(`source_type` ASC, `source_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `inbound_time` ASC) USING BTREE,
  INDEX `idx_warehouse`(`warehouse_id` ASC) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '入库单表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_inbound_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '入库明细ID',
  `inbound_id` bigint NOT NULL COMMENT '入库单ID',
  `receiving_item_id` bigint NULL DEFAULT NULL COMMENT '收货明细ID',
  `order_item_id` bigint NULL DEFAULT NULL COMMENT '采购单明细ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位',
  `expected_qty` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '应收数量（采购数量）',
  `received_qty` decimal(10, 2) NULL DEFAULT 0.00 COMMENT '实收数量',
  `qualified_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '合格入库数量（实收-破损）',
  `damaged_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '破损数量（不计入库存）',
  `shortage_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '缺货数量',
  `unit_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '采购单价',
  `amount` decimal(12, 2) NULL DEFAULT 0.00 COMMENT '入库金额（合格数量*单价）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_inbound`(`inbound_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE,
  INDEX `idx_order_item`(`order_item_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '入库单明细表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_inventory_log` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '流水ID',
  `warehouse_id` bigint NOT NULL COMMENT '仓库ID',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位',
  `change_type` varchar(32) NOT NULL DEFAULT '' COMMENT '变动类型: 1-采购入库 2-期初入库 3-盘盈入库 4-调拨入库 5-其他入库 6-退货入库 7-报损出库 8-盘亏出库 9-调拨出库 10-退供出库 11-领用出库 12-其他出库 13-入库作废回滚',
  `change_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '变动数量（正数入库，负数出库）',
  `before_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '变动前数量',
  `after_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '变动后数量',
  `source_type` varchar(50) NOT NULL DEFAULT '' COMMENT '来源单据类型: wms_inbound_order-入库单 init-期初回补入库单',
  `source_id` bigint NULL DEFAULT NULL COMMENT '来源单据ID',
  `source_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '来源单据编号',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '操作人名称',
  `operate_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_product_time`(`warehouse_id` ASC, `product_id` ASC, `operate_time` ASC) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `operate_time` ASC) USING BTREE,
  INDEX `idx_source`(`source_type` ASC, `source_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '库存流水表' ROW_FORMAT = DYNAMIC;

-- ------------------------------------------------------------
-- 2) 存量门店补建门店仓（编码 SW+门店编码；已有仓的门店跳过）
-- ------------------------------------------------------------
INSERT INTO `wms_warehouse`
    (`warehouse_code`, `warehouse_name`, `warehouse_type`, `store_id`, `address`,
     `contact_name`, `contact_phone`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT CONCAT('SW', s.store_code), CONCAT(s.store_name, '门店仓'), '0', s.id, IFNULL(s.address, ''),
       IFNULL(s.contact_name, ''), IFNULL(s.contact_phone, ''), s.status, '门店收货自动入库的目标仓库', NOW(), NOW(), 0
FROM `store` s
WHERE s.deleted = 0
  AND NOT EXISTS (SELECT 1 FROM `wms_warehouse` w WHERE w.deleted = 0 AND w.store_id = s.id);

-- ------------------------------------------------------------
-- 3) 期初回补
--    3.1 入库单：一条已结案收货记录对应一张期初入库单
--    回补只处理上线前的历史收货；收货确认已自动生成入库单的记录必须排除，
--    否则同一批收货会再进一次流水而库存行不再增加，账实对不上
-- ------------------------------------------------------------
INSERT INTO `wms_inbound_order`
    (`inbound_no`, `warehouse_id`, `store_id`, `inbound_type`, `source_type`, `source_id`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `inbound_time`, `status`,
     `operator_id`, `operator_name`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT CONCAT('INIT', LPAD(r.id, 12, '0')), w.id, r.store_id, '5', 'init', r.id, o.order_no,
       r.order_id, o.supplier_id, IFNULL(o.supplier_name, ''),
       (SELECT IFNULL(SUM(GREATEST(IFNULL(i.actual_quantity, 0) - IFNULL(i.damaged_quantity, 0), 0)), 0)
        FROM `receiving_item` i WHERE i.deleted = 0 AND i.receiving_id = r.id),
       (SELECT IFNULL(SUM(GREATEST(IFNULL(i.actual_quantity, 0) - IFNULL(i.damaged_quantity, 0), 0)
                                    * IFNULL(oi.unit_price, 0)), 0)
        FROM `receiving_item` i
        LEFT JOIN `purchase_order_item` oi ON oi.id = i.order_item_id AND oi.deleted = 0
        WHERE i.deleted = 0 AND i.receiving_id = r.id),
       IFNULL(r.receiving_time, r.create_time), '2',
       r.operator_id, IFNULL(r.operator_name, '系统回补'), '历史收货期初回补', NOW(), NOW(), 0
FROM `receiving_record` r
JOIN `wms_warehouse` w ON w.deleted = 0 AND w.store_id = r.store_id
LEFT JOIN `purchase_order` o ON o.id = r.order_id AND o.deleted = 0
WHERE r.deleted = 0
  AND r.status IN ('1', '2')
  AND IFNULL(r.abnormal_placeholder, 0) = 0
  AND NOT EXISTS (SELECT 1 FROM `wms_inbound_order` b
                  WHERE b.deleted = 0 AND b.source_type = 'init' AND b.source_id = r.id)
  AND NOT EXISTS (SELECT 1 FROM `wms_inbound_order` b
                  WHERE b.deleted = 0 AND b.source_type = 'receiving_record' AND b.source_id = r.id);

--    3.2 入库明细：按收货明细逐行落，破损只记数量不进库存
INSERT INTO `wms_inbound_item`
    (`inbound_id`, `receiving_item_id`, `order_item_id`, `product_id`, `product_code`, `product_name`,
     `specification`, `unit`, `expected_qty`, `received_qty`, `qualified_qty`, `damaged_qty`,
     `shortage_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT b.id, i.id, i.order_item_id, i.product_id, IFNULL(i.product_code, ''), IFNULL(i.product_name, ''),
       IFNULL(i.specification, ''), IFNULL(i.unit, ''), IFNULL(i.ordered_quantity, 0),
       IFNULL(i.actual_quantity, 0),
       GREATEST(IFNULL(i.actual_quantity, 0) - IFNULL(i.damaged_quantity, 0), 0),
       IFNULL(i.damaged_quantity, 0), IFNULL(i.shortage_quantity, 0),
       oi.unit_price,
       GREATEST(IFNULL(i.actual_quantity, 0) - IFNULL(i.damaged_quantity, 0), 0) * IFNULL(oi.unit_price, 0),
       IFNULL(i.remark, ''), NOW(), NOW(), 0
FROM `receiving_item` i
JOIN `receiving_record` r ON r.id = i.receiving_id AND r.deleted = 0
JOIN `wms_inbound_order` b ON b.deleted = 0 AND b.source_type = 'init' AND b.source_id = r.id
LEFT JOIN `purchase_order_item` oi ON oi.id = i.order_item_id AND oi.deleted = 0
WHERE i.deleted = 0
  AND r.status IN ('1', '2')
  AND IFNULL(r.abnormal_placeholder, 0) = 0
  AND GREATEST(IFNULL(i.actual_quantity, 0) - IFNULL(i.damaged_quantity, 0), 0) > 0
  AND NOT EXISTS (SELECT 1 FROM `wms_inbound_item` x
                  WHERE x.deleted = 0 AND x.inbound_id = b.id AND x.receiving_item_id = i.id);

--    3.3 库存行：只给从未产生过流水的（仓库+商品）建期初行
INSERT INTO `wms_inventory`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `quantity`, `locked_qty`, `unit_cost`, `version`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT s.warehouse_id, s.store_id, s.product_id, s.product_code, s.product_name, s.specification, s.unit,
       s.qty, 0.00, 0.0000, 0, '期初回补', NOW(), NOW(), 0
FROM (
    SELECT b.warehouse_id, b.store_id, i.product_id,
           MAX(i.product_code) AS product_code, MAX(i.product_name) AS product_name,
           MAX(i.specification) AS specification, MAX(i.unit) AS unit,
           SUM(i.qualified_qty) AS qty
    FROM `wms_inbound_order` b
    JOIN `wms_inbound_item` i ON i.deleted = 0 AND i.inbound_id = b.id
    WHERE b.deleted = 0 AND b.source_type = 'init' AND b.status = '2'
    GROUP BY b.warehouse_id, b.store_id, i.product_id
) s
WHERE NOT EXISTS (SELECT 1 FROM `wms_inventory` v
                  WHERE v.deleted = 0 AND v.warehouse_id = s.warehouse_id AND v.product_id = s.product_id)
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
                  WHERE l.deleted = 0 AND l.warehouse_id = s.warehouse_id AND l.product_id = s.product_id);

--    3.4 流水：期初入库按单逐笔落，before/after 按同商品期初单号累计
INSERT INTO `wms_inventory_log`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `unit`,
     `change_type`, `change_qty`, `before_qty`, `after_qty`, `source_type`, `source_id`, `source_no`,
     `operator_id`, `operator_name`, `operate_time`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT b.warehouse_id, b.store_id, i.product_id, i.product_code, i.product_name, i.unit,
       '2', i.qualified_qty,
       (SELECT IFNULL(SUM(i2.qualified_qty), 0)
        FROM `wms_inbound_order` b2
        JOIN `wms_inbound_item` i2 ON i2.deleted = 0 AND i2.inbound_id = b2.id
        WHERE b2.deleted = 0 AND b2.source_type = 'init' AND b2.status = '2'
          AND b2.warehouse_id = b.warehouse_id AND i2.product_id = i.product_id AND b2.id < b.id),
       (SELECT IFNULL(SUM(i3.qualified_qty), 0)
        FROM `wms_inbound_order` b3
        JOIN `wms_inbound_item` i3 ON i3.deleted = 0 AND i3.inbound_id = b3.id
        WHERE b3.deleted = 0 AND b3.source_type = 'init' AND b3.status = '2'
          AND b3.warehouse_id = b.warehouse_id AND i3.product_id = i.product_id AND b3.id <= b.id),
       'init', b.id, b.inbound_no, b.operator_id, b.operator_name, b.inbound_time, '期初回补', NOW(), NOW(), 0
FROM `wms_inbound_order` b
JOIN `wms_inbound_item` i ON i.deleted = 0 AND i.inbound_id = b.id
WHERE b.deleted = 0 AND b.source_type = 'init' AND b.status = '2'
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
                  WHERE l.deleted = 0 AND l.source_type = 'init'
                    AND l.source_id = b.id AND l.product_id = i.product_id);

-- ------------------------------------------------------------
-- 4) 管理端菜单与动作码（一级目录 + 3 个页面）
--    组件路径必须与 supply-chain-admin/src/views 下的文件一一对应
--    按 menu_code 幂等、父级 ID 现取不写死：二期的出库单菜单挂进同一个目录，
--    两个脚本谁先跑都能收敛，也不会因为号段被占用而整段失效
-- ------------------------------------------------------------
INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 0, '仓储管理', 'wms', 'directory', NULL, 'Box', '/wms', '', NULL, 4, '0', '0', '门店仓储（库存/入库/流水）', NOW(), NOW(), 0;

-- 已存在时刷新到与前端一致，并复活被逻辑删除的目录（uk_menu_code 会挡住重建）
UPDATE `sys_menu`
SET parent_id = 0, menu_name = '仓储管理', menu_type = 'directory', icon = 'Box', path = '/wms',
    component = '', permission = NULL, sort_order = 4, visible = '0', status = '0',
    remark = '门店仓储（库存/入库/流水）', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms';

SET @wms_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'wms' AND `deleted` = 0 LIMIT 1);

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_dir_id, '门店库存', 'wms_inventory', 'menu', NULL, 'Goods', '/wms/inventory', 'wms/inventory/index', 'wmsInventory:view',
       1, '0', '0', '门店库存与库存流水', NOW(), NOW(), 0
FROM DUAL WHERE @wms_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_dir_id, '入库单', 'wms_inbound', 'menu', NULL, 'Download', '/wms/inbound', 'wms/inbound/index', 'wmsInbound:view',
       2, '0', '0', '采购收货自动生成的入库单', NOW(), NOW(), 0
FROM DUAL WHERE @wms_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_dir_id, '库存流水', 'wms_inventory_log', 'menu', NULL, 'Tickets', '/wms/log', 'wms/log/index', 'wmsLog:view',
       3, '0', '0', '库存变动明细，账实核对依据', NOW(), NOW(), 0
FROM DUAL WHERE @wms_dir_id IS NOT NULL;

-- 已存在时刷新路由与权限并重新挂回仓储目录；不动 sort_order，二期会把库存流水排到出库单之后
UPDATE `sys_menu`
SET parent_id = @wms_dir_id, menu_name = '门店库存', icon = 'Goods', path = '/wms/inventory',
    component = 'wms/inventory/index', permission = 'wmsInventory:view', visible = '0', status = '0',
    remark = '门店库存与库存流水', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_inventory' AND @wms_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = @wms_dir_id, menu_name = '入库单', icon = 'Download', path = '/wms/inbound',
    component = 'wms/inbound/index', permission = 'wmsInbound:view', visible = '0', status = '0',
    remark = '采购收货自动生成的入库单', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_inbound' AND @wms_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = @wms_dir_id, menu_name = '库存流水', icon = 'Tickets', path = '/wms/log',
    component = 'wms/log/index', permission = 'wmsLog:view', visible = '0', status = '0',
    remark = '库存变动明细，账实核对依据', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_inventory_log' AND @wms_dir_id IS NOT NULL;

-- 系统管理后移一位，让仓储紧跟采购管理
UPDATE `sys_menu` SET sort_order = 5 WHERE id = 11 AND deleted = 0;

-- 只补超级管理员与采购运营，门店/供应商角色不参与管理端仓储页
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('wms', 'wms_inventory', 'wms_inbound', 'wms_inventory_log')
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 4.1) 落库结果自检
--    第 2、3 节的插入由存量数据驱动，库里没有对应门店/收货记录时只会显示
--    Affected rows: 0，分不清是没数据还是脚本没执行，这里一次把状态摊开
-- ------------------------------------------------------------
SELECT '门店未建门店仓的数量' AS item,
       (SELECT COUNT(*) FROM `store` s
        WHERE s.deleted = 0
          AND NOT EXISTS (SELECT 1 FROM `wms_warehouse` w WHERE w.deleted = 0 AND w.store_id = s.id)) AS cnt,
       IF((SELECT COUNT(*) FROM `store` s
           WHERE s.deleted = 0
             AND NOT EXISTS (SELECT 1 FROM `wms_warehouse` w WHERE w.deleted = 0 AND w.store_id = s.id)) = 0,
          'OK', '重跑第 2 节') AS status
UNION ALL
SELECT '期初入库单（source_type=init）张数',
       (SELECT COUNT(*) FROM `wms_inbound_order` WHERE deleted = 0 AND source_type = 'init'),
       CONCAT('待回补收货记录 ',
              (SELECT COUNT(*) FROM `receiving_record` r
               WHERE r.deleted = 0 AND r.status IN ('1', '2')),
              ' 张；收货确认已自动生成的不计入回补')
UNION ALL
SELECT '仓储菜单行数（应为 4）',
       (SELECT COUNT(*) FROM `sys_menu` WHERE deleted = 0
          AND `menu_code` IN ('wms', 'wms_inventory', 'wms_inbound', 'wms_inventory_log')),
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE deleted = 0
             AND `menu_code` IN ('wms', 'wms_inventory', 'wms_inbound', 'wms_inventory_log')) = 4,
          'OK', '重跑第 4 节；若仍不足 4，看下一行的错位签名')
UNION ALL
SELECT '路由为 /wms 但 menu_code 不是 wms* 的行数（应为 0）',
       (SELECT COUNT(*) FROM `sys_menu` WHERE deleted = 0 AND `path` LIKE '/wms%'
          AND `menu_code` NOT LIKE 'wms%'),
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE deleted = 0 AND `path` LIKE '/wms%'
             AND `menu_code` NOT LIKE 'wms%') = 0,
          'OK', '菜单编码错位：库可能来自旧期次，请重新导入 supply_chain.sql')
UNION ALL
SELECT '角色 1/2 的仓储菜单授权行数（应为 8）',
       (SELECT COUNT(*) FROM `sys_role_menu` rm
        JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
        WHERE rm.role_id IN (1, 2)
          AND m.`menu_code` IN ('wms', 'wms_inventory', 'wms_inbound', 'wms_inventory_log')),
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
           JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
           WHERE rm.role_id IN (1, 2)
             AND m.`menu_code` IN ('wms', 'wms_inventory', 'wms_inbound', 'wms_inventory_log')) = 8,
          'OK', '重跑第 4 节授权段');

-- ------------------------------------------------------------
-- 5) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- SELECT COUNT(*) AS warehouse_cnt FROM wms_warehouse WHERE deleted = 0;
-- SELECT COUNT(*) AS init_inbound_cnt FROM wms_inbound_order WHERE deleted = 0 AND source_type = 'init';
-- SELECT COUNT(*) AS negative_inventory FROM wms_inventory WHERE deleted = 0 AND quantity < 0;
-- 账实核对：流水累计应等于库存行数量
-- SELECT v.warehouse_id, v.product_id, v.quantity, IFNULL(SUM(l.change_qty), 0) AS log_sum
-- FROM wms_inventory v
-- LEFT JOIN wms_inventory_log l ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id AND l.product_id = v.product_id
-- WHERE v.deleted = 0
-- GROUP BY v.warehouse_id, v.product_id, v.quantity
-- HAVING v.quantity <> IFNULL(SUM(l.change_qty), 0);
-- ============================================================
-- 门店仓储（WMS）二期：出库单（报损 / 领用 / 退供 / 其他）
-- 日期：2026-11-19    分支：wms-dev
--
-- 执行方式（脚本可重复执行）：
--   已并入 supply_chain.sql，随文件自上而下执行
--
-- 内容：
--   1) 2 张 wms_ 表：出库单、出库明细
--   2) wms_inventory_log 列注释补充出库来源与流水类型 14（不改列结构）
--   3) 管理端「出库单」菜单与 wmsOutbound:* 动作码，授权超级管理员与采购运营
--   4) 演示数据：待审核 / 已驳回 / 已作废三种状态，均不动库存
--
-- 约定：
--   - 出库为资产流出，单据先进待审核，总部审核通过才在同一事务里逐条扣库存并写流水。
--   - 作废只作用于待审核单（0→3）；已出库单据的反向冲销留给流水类型 14，本期只占位不写入。
--   - 菜单不写死 ID，按 menu_code 幂等（uk_menu_code 唯一），避免与既有菜单号段冲突。
--   - 唯一索引沿用本仓既有写法 (IF(deleted = 0, 0, NULL))，逻辑删除后不占用单号。
--   - 演示数据不造「已出库」样本：该状态必须有配平的库存流水，靠界面操作产生，
--     否则「库存行数量 = 该仓库该商品流水累计」这条不变量会被种子破坏。
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检（先跑这段，看 status 列再往下执行）
--    菜单段挂在「仓储管理」目录下，演示数据段取 wms_inventory 的在库商品。
--    前置数据缺失时后面的插入会被守卫跳过，客户端只显示 Affected rows: 0，
--    看不出是没跑一期脚本还是已经执行过，所以把缺项先摊开。
--    只查 information_schema / sys_menu / sys_role，一期表缺失时也不会报错中断。
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '一期表 wms_inventory_log' AS dependency,
           IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'wms_inventory_log'),
             'OK', 'MISSING：库缺少前期结构，请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '仓储目录 sys_menu.menu_code = wms（未删除）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 0 AND menu_code = 'wms'),
             'OK', 'MISSING：出库单菜单无父级，第 3 节的 4 条插入会全部跳过')
    UNION ALL
    SELECT 3, '仓储目录被逻辑删除（menu_code = wms 且 deleted = 1）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 1 AND menu_code = 'wms'),
             'EXISTS：uk_menu_code 会吞掉重建，第 3 节已就地复活该目录', '无')
    UNION ALL
    SELECT 4, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
             'OK', 'MISSING：第 3 节的角色授权不会生效')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wms_outbound_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '出库单ID',
  `outbound_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '出库单号',
  `warehouse_id` bigint NOT NULL COMMENT '出库仓库ID（门店出库即出门店仓）',
  `store_id` bigint NOT NULL COMMENT '门店ID（冗余，便于门店端免联表查询）',
  `outbound_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '3' COMMENT '出库类型: 0-门店配送(调拨期预留) 1-采购退货 2-调拨出库(调拨期预留) 3-其他出库 4-报损出库 5-领用出库',
  `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'manual' COMMENT '来源单据类型: manual-总部代登记 store_submit-门店发起',
  `source_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '来源单据编号，采购退货为采购单号',
  `order_id` bigint NULL DEFAULT NULL COMMENT '采购单ID（采购退货必填，用于超退校验）',
  `supplier_id` bigint NULL DEFAULT NULL COMMENT '供应商ID（采购退货回填）',
  `supplier_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '供应商名称',
  `total_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '出库数量合计（商品单位不统一，仅作账面登记，不可跨行展示）',
  `total_amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '出库总金额',
  `outbound_time` datetime NULL DEFAULT NULL COMMENT '出库时间（审核通过扣减库存时写入）',
  `status` varchar(32) NOT NULL DEFAULT '0' COMMENT '状态: 0-待审核 1-已出库 2-已驳回 3-已作废',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '发起人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '发起人名称',
  `audit_id` bigint NULL DEFAULT NULL COMMENT '审核人ID',
  `audit_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核人名称',
  `audit_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `audit_remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核意见（驳回时必填）',
  `evidence_images` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '证据图片文件ID(JSON数组)，报损建议上传',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_outbound_no`(`outbound_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `outbound_time` ASC) USING BTREE,
  INDEX `idx_warehouse`(`warehouse_id` ASC) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE,
  INDEX `idx_type_status`(`outbound_type` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '出库单表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_outbound_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '出库明细ID',
  `outbound_id` bigint NOT NULL COMMENT '出库单ID',
  `order_item_id` bigint NULL DEFAULT NULL COMMENT '采购单明细ID（采购退货必填，用于按行核对已退数量）',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位',
  `outbound_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '出库数量',
  `unit_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '出库单价（按采购明细单价、登记入参单价、最近合格入库单价、商品参考成本依次取值）',
  `amount` decimal(12, 2) NULL DEFAULT 0.00 COMMENT '出库金额（出库数量*单价）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_outbound`(`outbound_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE,
  INDEX `idx_order_item`(`order_item_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '出库单明细表' ROW_FORMAT = DYNAMIC;

-- ------------------------------------------------------------
-- 2) 流水表注释：补出库来源与流水类型 14
-- ------------------------------------------------------------
ALTER TABLE `wms_inventory_log`
  MODIFY COLUMN `change_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '变动类型: 1-采购入库 2-期初入库 3-盘盈入库 4-调拨入库 5-其他入库 6-退货入库 7-报损出库 8-盘亏出库 9-调拨出库 10-退供出库 11-领用出库 12-其他出库 13-入库作废回滚 14-出库作废回滚(预留)',
  MODIFY COLUMN `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '来源单据类型: wms_inbound_order-入库单 wms_outbound_order-出库单 init-期初回补入库单';

-- ------------------------------------------------------------
-- 3) 管理端菜单与动作码（出库单页面 + 3 个按钮权限）
--    组件路径必须与 supply-chain-admin/src/views/wms/outbound/index.vue 一一对应
-- ------------------------------------------------------------
-- 仓储目录被逻辑删除时，uk_menu_code 会挡住重建、父级 ID 也取不到，这里就地复活
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'wms' AND deleted = 1;

SET @wms_parent_id = (SELECT m.id FROM `sys_menu` m WHERE m.deleted = 0 AND m.menu_code = 'wms' LIMIT 1);

-- 父级缺失时下面四条插入会被守卫跳过，客户端只显示 Affected rows: 0 看不出原因，
-- 所以把判断结果打到结果页；缺的是哪一项由第 0 节说明
SELECT IF(@wms_parent_id IS NULL,
          'SKIP：没有 deleted=0 的仓储目录，出库单菜单未写入，请重新导入 supply_chain.sql',
          CONCAT('OK：仓储目录 menu_id = ', @wms_parent_id)) AS step_3_parent_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_parent_id, '出库单', 'wms_outbound', 'menu', NULL, 'Upload', '/wms/outbound', 'wms/outbound/index', 'wmsOutbound:view',
       3, '0', '0', '报损、领用、退供等出库申请与审核', NOW(), NOW(), 0
FROM DUAL WHERE @wms_parent_id IS NOT NULL;

-- 菜单已存在时刷新路由与权限，保证重复执行后与前端页面一致；
-- 早期父级缺失导致 parent_id 为空的行在这里重新挂回仓储目录
UPDATE `sys_menu`
SET parent_id = IFNULL(@wms_parent_id, parent_id),
    menu_name = '出库单', icon = 'Upload', path = '/wms/outbound', component = 'wms/outbound/index',
    permission = 'wmsOutbound:view', sort_order = 3, visible = '0', status = '0',
    remark = '报损、领用、退供等出库申请与审核', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_outbound';

-- 出库单排在入库单之后，库存流水顺延一位
UPDATE `sys_menu` SET sort_order = 4, update_time = NOW()
WHERE deleted = 0 AND `menu_code` = 'wms_inventory_log' AND sort_order < 4;

-- 按钮行被逻辑删除后同样只会命中 uk_menu_code，插入前先把 deleted 置回
UPDATE `sys_menu` SET deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('wms_outbound_create', 'wms_outbound_audit', 'wms_outbound_cancel') AND deleted = 1;

SET @wms_outbound_id = (SELECT m.id FROM `sys_menu` m WHERE m.deleted = 0 AND m.menu_code = 'wms_outbound' LIMIT 1);

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_outbound_id, '发起出库', 'wms_outbound_create', 'button', NULL, NULL, NULL, NULL, 'wmsOutbound:create',
       1, '1', '0', '出库单-总部代登记与门店发起', NOW(), NOW(), 0
FROM DUAL WHERE @wms_outbound_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_outbound_id, '审核出库单', 'wms_outbound_audit', 'button', NULL, NULL, NULL, NULL, 'wmsOutbound:audit',
       2, '1', '0', '出库单-审核通过或驳回', NOW(), NOW(), 0
FROM DUAL WHERE @wms_outbound_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_outbound_id, '作废出库单', 'wms_outbound_cancel', 'button', NULL, NULL, NULL, NULL, 'wmsOutbound:cancel',
       3, '1', '0', '出库单-作废待审核单据', NOW(), NOW(), 0
FROM DUAL WHERE @wms_outbound_id IS NOT NULL;

-- 只补超级管理员与采购运营，门店/供应商角色不参与管理端出库页；
-- 仓储目录一并授权，缺了目录授权时前端菜单树里看不到出库单
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('wms', 'wms_outbound', 'wms_outbound_create', 'wms_outbound_audit', 'wms_outbound_cancel')
WHERE r.id IN (1, 2);

-- 菜单落库结果自检：应为 5 行（仓储目录 + 出库单 + 3 个按钮），granted_roles 至少含 1 与 2
SELECT m.menu_code, m.id AS menu_id, m.parent_id, m.menu_type, m.permission,
       (SELECT GROUP_CONCAT(r.id ORDER BY r.id) FROM `sys_role_menu` rm
         JOIN `sys_role` r ON r.id = rm.role_id WHERE rm.menu_id = m.id) AS granted_roles
FROM `sys_menu` m
WHERE m.deleted = 0
  AND m.menu_code IN ('wms', 'wms_outbound', 'wms_outbound_create', 'wms_outbound_audit', 'wms_outbound_cancel')
ORDER BY m.menu_type DESC, m.sort_order;

-- ------------------------------------------------------------
-- 4) 演示数据
--    取一家有在库商品的门店，造 待审核 / 已驳回 / 已作废 三种状态各一张，
--    三种状态都不写库存流水，重复执行按单号（uk_outbound_no）跳过
-- ------------------------------------------------------------
SET @demo_store_id = (SELECT v.store_id FROM `wms_inventory` v
    JOIN `store` s ON s.deleted = 0 AND s.id = v.store_id
    WHERE v.deleted = 0 AND v.quantity > 0
    ORDER BY v.store_id, v.product_id LIMIT 1);
SET @demo_warehouse_id = (SELECT w.id FROM `wms_warehouse` w
    WHERE w.deleted = 0 AND w.store_id = @demo_store_id LIMIT 1);
SET @demo_store_account_id = (SELECT a.id FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_store_id ORDER BY a.id LIMIT 1);
SET @demo_store_account_name = (SELECT IFNULL(a.contact_name, a.account) FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_store_id ORDER BY a.id LIMIT 1);
SET @demo_admin_id = (SELECT u.id FROM `sys_user` u WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);
SET @demo_admin_name = (SELECT IFNULL(u.real_name, u.username) FROM `sys_user` u
    WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);
-- 两个在库商品，出库数量都小于其当前库存，便于在界面上真跑一遍审核
SET @demo_product_1 = (SELECT v.product_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.quantity >= 5
    ORDER BY v.product_id LIMIT 1);
SET @demo_product_2 = (SELECT v.product_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.quantity >= 3
      AND v.product_id <> IFNULL(@demo_product_1, 0)
    ORDER BY v.product_id LIMIT 1);

-- 4.1 待审核：门店发起报损出库
INSERT IGNORE INTO `wms_outbound_order`
    (`outbound_no`, `warehouse_id`, `store_id`, `outbound_type`, `source_type`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `outbound_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `evidence_images`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'OBDEMO20261119001', @demo_warehouse_id, @demo_store_id, '4', 'store_submit', '',
       NULL, NULL, '', 2.00, ROUND(IFNULL(p.reference_price, 0) * 2.00, 2), NULL, '0',
       @demo_store_account_id, @demo_store_account_name, NULL, NULL, NULL, '',
       NULL, '冷柜故障，叶菜类腐烂报损', NOW(), NOW(), 0
FROM `product` p
WHERE @demo_store_id IS NOT NULL AND @demo_warehouse_id IS NOT NULL AND p.deleted = 0 AND p.id = @demo_product_1;

INSERT IGNORE INTO `wms_outbound_item`
    (`outbound_id`, `order_item_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `outbound_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, NULL, p.id, IFNULL(p.product_code, ''), IFNULL(p.product_name, ''), IFNULL(p.specification, ''), IFNULL(p.unit, ''),
       2.00, p.reference_price, ROUND(IFNULL(p.reference_price, 0) * 2.00, 2), '', NOW(), NOW(), 0
FROM `wms_outbound_order` o
JOIN `product` p ON p.deleted = 0 AND p.id = @demo_product_1
WHERE o.deleted = 0 AND o.`outbound_no` = 'OBDEMO20261119001';

-- 4.2 待审核：总部代登记领用出库
INSERT IGNORE INTO `wms_outbound_order`
    (`outbound_no`, `warehouse_id`, `store_id`, `outbound_type`, `source_type`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `outbound_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `evidence_images`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'OBDEMO20261119002', @demo_warehouse_id, @demo_store_id, '5', 'manual', '',
       NULL, NULL, '', 1.00, ROUND(IFNULL(p.reference_price, 0) * 1.00, 2), NULL, '0',
       @demo_admin_id, @demo_admin_name, NULL, NULL, NULL, '',
       NULL, '门店试吃活动领用', NOW(), NOW(), 0
FROM `product` p
WHERE @demo_store_id IS NOT NULL AND @demo_warehouse_id IS NOT NULL AND @demo_product_2 IS NOT NULL AND p.deleted = 0 AND p.id = @demo_product_2;

INSERT IGNORE INTO `wms_outbound_item`
    (`outbound_id`, `order_item_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `outbound_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, NULL, p.id, IFNULL(p.product_code, ''), IFNULL(p.product_name, ''), IFNULL(p.specification, ''), IFNULL(p.unit, ''),
       1.00, p.reference_price, ROUND(IFNULL(p.reference_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_outbound_order` o
JOIN `product` p ON p.deleted = 0 AND p.id = @demo_product_2
WHERE o.deleted = 0 AND o.`outbound_no` = 'OBDEMO20261119002';

-- 4.3 已驳回：门店发起其他出库，总部驳回并留审核意见
INSERT IGNORE INTO `wms_outbound_order`
    (`outbound_no`, `warehouse_id`, `store_id`, `outbound_type`, `source_type`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `outbound_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `evidence_images`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'OBDEMO20261119003', @demo_warehouse_id, @demo_store_id, '3', 'store_submit', '',
       NULL, NULL, '', 5.00, ROUND(IFNULL(p.reference_price, 0) * 5.00, 2), NULL, '2',
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(),
       '出库数量与现场盘点不符，请核实后重新提交',
       NULL, '门店赠品出库', NOW(), NOW(), 0
FROM `product` p
WHERE @demo_store_id IS NOT NULL AND @demo_warehouse_id IS NOT NULL AND p.deleted = 0 AND p.id = @demo_product_1;

INSERT IGNORE INTO `wms_outbound_item`
    (`outbound_id`, `order_item_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `outbound_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, NULL, p.id, IFNULL(p.product_code, ''), IFNULL(p.product_name, ''), IFNULL(p.specification, ''), IFNULL(p.unit, ''),
       5.00, p.reference_price, ROUND(IFNULL(p.reference_price, 0) * 5.00, 2), '', NOW(), NOW(), 0
FROM `wms_outbound_order` o
JOIN `product` p ON p.deleted = 0 AND p.id = @demo_product_1
WHERE o.deleted = 0 AND o.`outbound_no` = 'OBDEMO20261119003';

-- 4.4 已作废：总部代登记报损后作废，未产生库存变动
INSERT IGNORE INTO `wms_outbound_order`
    (`outbound_no`, `warehouse_id`, `store_id`, `outbound_type`, `source_type`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `outbound_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `evidence_images`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'OBDEMO20261119004', @demo_warehouse_id, @demo_store_id, '4', 'manual', '',
       NULL, NULL, '', 3.00, ROUND(IFNULL(p.reference_price, 0) * 3.00, 2), NULL, '3',
       @demo_admin_id, @demo_admin_name, NULL, NULL, NULL, '',
       NULL, '重复登记，作废处理', NOW(), NOW(), 0
FROM `product` p
WHERE @demo_store_id IS NOT NULL AND @demo_warehouse_id IS NOT NULL AND @demo_product_2 IS NOT NULL AND p.deleted = 0 AND p.id = @demo_product_2;

INSERT IGNORE INTO `wms_outbound_item`
    (`outbound_id`, `order_item_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `outbound_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, NULL, p.id, IFNULL(p.product_code, ''), IFNULL(p.product_name, ''), IFNULL(p.specification, ''), IFNULL(p.unit, ''),
       3.00, p.reference_price, ROUND(IFNULL(p.reference_price, 0) * 3.00, 2), '', NOW(), NOW(), 0
FROM `wms_outbound_order` o
JOIN `product` p ON p.deleted = 0 AND p.id = @demo_product_2
WHERE o.deleted = 0 AND o.`outbound_no` = 'OBDEMO20261119004';

-- 演示数据自检：0 条不是失败，只说明库里没有在库商品或没有两个可用商品，
-- 出库功能本身不依赖这几张单，可在界面上自行发起
SELECT (SELECT COUNT(*) FROM `wms_outbound_order` WHERE deleted = 0 AND `outbound_no` LIKE 'OBDEMO%') AS demo_orders,
       IF(@demo_store_id IS NULL,
          'SKIPPED：wms_inventory 没有 quantity>0 的在库行，演示单不生成（功能不受影响）',
          IF(@demo_product_2 IS NULL,
             'PARTIAL：仓内在库商品不足 2 个，用第二个商品的演示单未生成',
             'OK：4 张演示单齐了（待审核 2、已驳回 1、已作废 1）')) AS demo_status;

-- ------------------------------------------------------------
-- 5) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- SELECT `status`, COUNT(*) AS cnt FROM `wms_outbound_order` WHERE deleted = 0 GROUP BY `status`;
-- SELECT o.outbound_no, o.outbound_type, o.`status`, o.store_id, o.total_qty, o.total_amount,
--        i.product_name, i.outbound_qty, i.unit_price, i.amount
-- FROM `wms_outbound_order` o
-- LEFT JOIN `wms_outbound_item` i ON i.deleted = 0 AND i.outbound_id = o.id
-- WHERE o.deleted = 0 AND o.outbound_no LIKE 'OBDEMO%' ORDER BY o.id;
-- 表头合计与明细合计必须一致
-- SELECT o.outbound_no, o.total_qty, SUM(i.outbound_qty) AS item_qty
-- FROM `wms_outbound_order` o JOIN `wms_outbound_item` i ON i.deleted = 0 AND i.outbound_id = o.id
-- WHERE o.deleted = 0 GROUP BY o.outbound_no, o.total_qty HAVING o.total_qty <> SUM(i.outbound_qty);
-- 已出库的出库单必须有对应流水，否则说明扣减与状态推进未同事务
-- SELECT COUNT(*) AS outbound_without_log FROM `wms_outbound_order` o
-- WHERE o.deleted = 0 AND o.`status` = '1'
--   AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
--                   WHERE l.deleted = 0 AND l.source_type = 'wms_outbound_order' AND l.source_id = o.id);
-- 账实核对：流水累计应等于库存行数量（与一期脚本同一条）
-- SELECT v.warehouse_id, v.product_id, v.quantity, IFNULL(SUM(l.change_qty), 0) AS log_sum
-- FROM `wms_inventory` v
-- LEFT JOIN `wms_inventory_log` l ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id AND l.product_id = v.product_id
-- WHERE v.deleted = 0
-- GROUP BY v.warehouse_id, v.product_id, v.quantity
-- HAVING v.quantity <> IFNULL(SUM(l.change_qty), 0);
-- ============================================================
-- 门店仓储（WMS）三期：盘点单（抽盘差异 → 盘盈入库 / 盘亏出库）
-- 日期：2026-11-21    分支：wms-dev
--
-- 执行方式（脚本可重复执行）：
--   已并入 supply_chain.sql，随文件自上而下执行
--
-- 内容：
--   1) 2 张 wms_ 表：盘点单、盘点明细
--   2) wms_inventory_log 的 source_type 注释补盘点单来源（不改列结构）
--   3) 管理端「盘点单」菜单与 wmsStocktake:* 动作码，授权超级管理员与采购运营
--   4) 演示数据：待审核 / 已生效 / 已驳回 / 已作废四种状态各一张
--
-- 约定：
--   - 盘点差异直接改账，单据先进待审核，总部审核通过才在同一事务里按库存行重算差异、改数量、写流水。
--   - 审核以库存行的实时数量为准重算差异，登记时的账面快照只作展示，否则提交到审核之间的出入库会让改账结果偏离实盘。
--   - 本期只开放抽盘（stocktake_type = 1）：全盘会把漏盘的商品按 0 计入盘亏，风险大于收益。
--   - 作废只作用于待审核单（0→3）；已生效单据的差异留给重新盘点冲回，不反向删除流水。
--   - 菜单不写死 ID，按 menu_code 幂等（uk_menu_code 唯一），避免与既有菜单号段冲突。
--   - 唯一索引沿用本仓既有写法 (IF(deleted = 0, 0, NULL))，逻辑删除后不占用单号。
--   - 演示数据里「已生效」那张单会同步改库存并补流水，保证
--     「库存行数量 = 该仓库该商品流水累计」这条不变量不被种子破坏。
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检（先跑这段，看 status 列再往下执行）
--    菜单段挂在「仓储管理」目录下，演示数据段取 wms_inventory 的在库商品。
--    前置数据缺失时后面的插入会被守卫跳过，客户端只显示 Affected rows: 0，
--    看不出是没跑前几期脚本还是已经执行过，所以把缺项先摊开。
--    只查 information_schema / sys_menu / sys_role，前期表缺失时也不会报错中断。
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '一期表 wms_inventory / wms_inventory_log' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.tables
               WHERE table_schema = DATABASE()
                 AND table_name IN ('wms_inventory', 'wms_inventory_log')) = 2,
             'OK', 'MISSING：库缺少前期结构，请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '二期表 wms_outbound_order',
           IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'wms_outbound_order'),
             'OK', 'MISSING：库缺少出库表，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '仓储目录 sys_menu.menu_code = wms（未删除）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 0 AND menu_code = 'wms'),
             'OK', 'MISSING：盘点单菜单无父级，第 3 节的 4 条插入会全部跳过')
    UNION ALL
    SELECT 4, '仓储目录被逻辑删除（menu_code = wms 且 deleted = 1）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 1 AND menu_code = 'wms'),
             'EXISTS：uk_menu_code 会吞掉重建，第 3 节已就地复活该目录', '无')
    UNION ALL
    SELECT 5, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
             'OK', 'MISSING：第 3 节的角色授权不会生效')
    UNION ALL
    SELECT 6, '在库商品（wms_inventory.quantity > 0）',
           IF(EXISTS(SELECT 1 FROM wms_inventory WHERE deleted = 0 AND quantity > 0),
             'OK', 'EMPTY：盘点功能不受影响，第 4 节演示单不生成')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wms_stocktake_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '盘点单ID',
  `stocktake_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '盘点单号',
  `warehouse_id` bigint NOT NULL COMMENT '盘点仓库ID（门店盘点即盘门店仓）',
  `store_id` bigint NOT NULL COMMENT '门店ID（冗余，便于门店端免联表查询）',
  `stocktake_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '1' COMMENT '盘点类型: 0-全盘(预留，漏盘会被当盘亏) 1-抽盘，本期只开放 1',
  `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'manual' COMMENT '来源: manual-总部代登记 store_submit-门店发起',
  `total_items` int NOT NULL DEFAULT 0 COMMENT '盘点商品项数',
  `diff_items` int NOT NULL DEFAULT 0 COMMENT '有差异的商品项数（审核生效时按实时库存重算回写）',
  `profit_amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '盘盈金额合计',
  `loss_amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '盘亏金额合计（取绝对值）',
  `diff_amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '差异金额净额 = 盘盈 - 盘亏',
  `check_date` date NULL DEFAULT NULL COMMENT '现场清点日期（发起人填写，与审核生效时刻分开）',
  `effective_time` datetime NULL DEFAULT NULL COMMENT '差异生效时间（审核通过改账时写入，同时作为流水业务时间）',
  `status` varchar(32) NOT NULL DEFAULT '0' COMMENT '状态: 0-待审核 1-已生效 2-已驳回 3-已作废',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '发起人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '发起人名称',
  `audit_id` bigint NULL DEFAULT NULL COMMENT '审核人ID',
  `audit_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核人名称',
  `audit_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `audit_remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核意见（驳回时必填）',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_stocktake_no`(`stocktake_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `effective_time` ASC) USING BTREE,
  INDEX `idx_warehouse`(`warehouse_id` ASC) USING BTREE,
  INDEX `idx_type_status`(`stocktake_type` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '盘点单表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_stocktake_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '盘点明细ID',
  `stocktake_id` bigint NOT NULL COMMENT '盘点单ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位',
  `book_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '账面数量（登记时取库存行数量，审核生效时按实时库存回写）',
  `actual_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '实盘数量（0 表示盘空）',
  `diff_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '差异数量 = 实盘 - 账面（正为盘盈，负为盘亏）',
  `unit_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '单价（按最近合格入库单价、商品参考成本依次取值，仅用于差异估值）',
  `diff_amount` decimal(12, 2) NULL DEFAULT 0.00 COMMENT '差异金额 = 差异数量 × 单价',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_stocktake`(`stocktake_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '盘点单明细表' ROW_FORMAT = DYNAMIC;

-- ------------------------------------------------------------
-- 2) 流水表注释：补盘点单来源
-- ------------------------------------------------------------
ALTER TABLE `wms_inventory_log`
  MODIFY COLUMN `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '来源单据类型: wms_inbound_order-入库单 wms_outbound_order-出库单 wms_stocktake_order-盘点单 init-期初回补入库单';

-- ------------------------------------------------------------
-- 3) 管理端菜单与动作码（盘点单页面 + 3 个按钮权限）
--    组件路径必须与 supply-chain-admin/src/views/wms/stocktake/index.vue 一一对应
-- ------------------------------------------------------------
-- 仓储目录被逻辑删除时，uk_menu_code 会挡住重建、父级 ID 也取不到，这里就地复活
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'wms' AND deleted = 1;

SET @wms_parent_id = (SELECT m.id FROM `sys_menu` m WHERE m.deleted = 0 AND m.menu_code = 'wms' LIMIT 1);

-- 父级缺失时下面四条插入会被守卫跳过，客户端只显示 Affected rows: 0 看不出原因，
-- 所以把判断结果打到结果页；缺的是哪一项由第 0 节说明
SELECT IF(@wms_parent_id IS NULL,
          'SKIP：没有 deleted=0 的仓储目录，盘点单菜单未写入，请重新导入 supply_chain.sql',
          CONCAT('OK：仓储目录 menu_id = ', @wms_parent_id)) AS step_3_parent_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_parent_id, '盘点单', 'wms_stocktake', 'menu', NULL, 'Finished', '/wms/stocktake', 'wms/stocktake/index', 'wmsStocktake:view',
       4, '0', '0', '门店抽盘差异的审核与盘盈盘亏调账', NOW(), NOW(), 0
FROM DUAL WHERE @wms_parent_id IS NOT NULL;

-- 菜单已存在时刷新路由与权限，保证重复执行后与前端页面一致；
-- 早期父级缺失导致 parent_id 为空的行在这里重新挂回仓储目录
UPDATE `sys_menu`
SET parent_id = IFNULL(@wms_parent_id, parent_id),
    menu_name = '盘点单', icon = 'Finished', path = '/wms/stocktake', component = 'wms/stocktake/index',
    permission = 'wmsStocktake:view', sort_order = 4, visible = '0', status = '0',
    remark = '门店抽盘差异的审核与盘盈盘亏调账', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_stocktake';

-- 盘点单排在出库单之后，库存流水顺延一位
UPDATE `sys_menu` SET sort_order = 5, update_time = NOW()
WHERE deleted = 0 AND `menu_code` = 'wms_inventory_log' AND sort_order < 5;

-- 按钮行被逻辑删除后同样只会命中 uk_menu_code，插入前先把 deleted 置回
UPDATE `sys_menu` SET deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('wms_stocktake_create', 'wms_stocktake_audit', 'wms_stocktake_cancel') AND deleted = 1;

SET @wms_stocktake_id = (SELECT m.id FROM `sys_menu` m WHERE m.deleted = 0 AND m.menu_code = 'wms_stocktake' LIMIT 1);

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_stocktake_id, '发起盘点', 'wms_stocktake_create', 'button', NULL, NULL, NULL, NULL, 'wmsStocktake:create',
       1, '1', '0', '盘点单-总部代登记与门店发起', NOW(), NOW(), 0
FROM DUAL WHERE @wms_stocktake_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_stocktake_id, '审核盘点单', 'wms_stocktake_audit', 'button', NULL, NULL, NULL, NULL, 'wmsStocktake:audit',
       2, '1', '0', '盘点单-审核通过即改账，驳回不动库存', NOW(), NOW(), 0
FROM DUAL WHERE @wms_stocktake_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_stocktake_id, '作废盘点单', 'wms_stocktake_cancel', 'button', NULL, NULL, NULL, NULL, 'wmsStocktake:cancel',
       3, '1', '0', '盘点单-作废待审核单据', NOW(), NOW(), 0
FROM DUAL WHERE @wms_stocktake_id IS NOT NULL;

-- 只补超级管理员与采购运营，门店/供应商角色不参与管理端盘点页；
-- 仓储目录一并授权，缺了目录授权时前端菜单树里看不到盘点单
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('wms', 'wms_stocktake', 'wms_stocktake_create', 'wms_stocktake_audit', 'wms_stocktake_cancel')
WHERE r.id IN (1, 2);

-- 菜单落库结果自检：应为 5 行（仓储目录 + 盘点单 + 3 个按钮），granted_roles 至少含 1 与 2
SELECT m.menu_code, m.id AS menu_id, m.parent_id, m.menu_type, m.permission,
       (SELECT GROUP_CONCAT(r.id ORDER BY r.id) FROM `sys_role_menu` rm
         JOIN `sys_role` r ON r.id = rm.role_id WHERE rm.menu_id = m.id) AS granted_roles
FROM `sys_menu` m
WHERE m.deleted = 0
  AND m.menu_code IN ('wms', 'wms_stocktake', 'wms_stocktake_create', 'wms_stocktake_audit', 'wms_stocktake_cancel')
ORDER BY m.menu_type DESC, m.sort_order;

-- ------------------------------------------------------------
-- 4) 演示数据
--    取一家有在库商品的门店，造 待审核 / 已生效 / 已驳回 / 已作废 四种状态各一张。
--    只有「已生效」那张会改库存并补流水，其余三种状态都不动库存；
--    重复执行按单号（uk_stocktake_no）与流水守卫跳过，不会把库存改两遍。
--    差异估值单价用商品参考成本，与界面登记时的取价口径一致（无合格入库价时的兜底）。
-- ------------------------------------------------------------
SET @demo_store_id = (SELECT v.store_id FROM `wms_inventory` v
    JOIN `store` s ON s.deleted = 0 AND s.id = v.store_id
    WHERE v.deleted = 0 AND v.quantity > 0
    ORDER BY v.store_id, v.product_id LIMIT 1);
SET @demo_warehouse_id = (SELECT w.id FROM `wms_warehouse` w
    WHERE w.deleted = 0 AND w.store_id = @demo_store_id LIMIT 1);
SET @demo_store_account_id = (SELECT a.id FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_store_id ORDER BY a.id LIMIT 1);
SET @demo_store_account_name = (SELECT IFNULL(a.contact_name, a.account) FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_store_id ORDER BY a.id LIMIT 1);
SET @demo_admin_id = (SELECT u.id FROM `sys_user` u WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);
SET @demo_admin_name = (SELECT IFNULL(u.real_name, u.username) FROM `sys_user` u
    WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);
-- 盘亏行取在库数量 >= 2 的商品，改账后仍为非负；盘盈行取同一仓的另一个在库商品
SET @loss_product_id = (SELECT v.product_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.quantity >= 2
    ORDER BY v.product_id LIMIT 1);
SET @profit_product_id = (SELECT v.product_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id
      AND v.product_id <> IFNULL(@loss_product_id, 0)
    ORDER BY v.product_id LIMIT 1);
SET @loss_book_qty = (SELECT v.quantity FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @loss_product_id LIMIT 1);
SET @profit_book_qty = (SELECT v.quantity FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @profit_product_id LIMIT 1);
SET @loss_price = (SELECT p.reference_price FROM `product` p
    WHERE p.deleted = 0 AND p.id = @loss_product_id);
SET @profit_price = (SELECT p.reference_price FROM `product` p
    WHERE p.deleted = 0 AND p.id = @profit_product_id);

-- 4.1 待审核：门店抽盘两行，一行盘盈一行盘亏，审核前库存不动
--     这张单故意留在待审核，账面是 4.2 改账前的快照；在界面上审核它时会看到
--     差异按实时库存重算（原来的盘盈行变盘亏、盘亏行变无差异），正是三期要的行为
INSERT IGNORE INTO `wms_stocktake_order`
    (`stocktake_no`, `warehouse_id`, `store_id`, `stocktake_type`, `source_type`, `total_items`, `diff_items`,
     `profit_amount`, `loss_amount`, `diff_amount`, `check_date`, `effective_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT 'PDDEMO20261121001', @demo_warehouse_id, @demo_store_id, '1', 'store_submit', 2, 2,
       ROUND(IFNULL(@profit_price, 0) * 1.00, 2), ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       ROUND(IFNULL(@profit_price, 0) * 1.00, 2) - ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       CURDATE(), NULL, '0',
       @demo_store_account_id, @demo_store_account_name, NULL, NULL, NULL, '',
       '货架抽检，陈列与账存有出入', NOW(), NOW(), 0
FROM DUAL WHERE @demo_warehouse_id IS NOT NULL AND @loss_product_id IS NOT NULL AND @profit_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @profit_book_qty, @profit_book_qty + 1.00, 1.00, @profit_price, ROUND(IFNULL(@profit_price, 0) * 1.00, 2),
       '', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @profit_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121001'
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.product_id = @profit_product_id);

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @loss_book_qty, @loss_book_qty - 1.00, -1.00, @loss_price, -ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       '', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @loss_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121001'
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.product_id = @loss_product_id);

-- 4.2 已生效：门店抽盘、总部审核通过，盘盈 +2 盘亏 -1，同步改库存并补流水
INSERT IGNORE INTO `wms_stocktake_order`
    (`stocktake_no`, `warehouse_id`, `store_id`, `stocktake_type`, `source_type`, `total_items`, `diff_items`,
     `profit_amount`, `loss_amount`, `diff_amount`, `check_date`, `effective_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT 'PDDEMO20261121002', @demo_warehouse_id, @demo_store_id, '1', 'store_submit', 2, 2,
       ROUND(IFNULL(@profit_price, 0) * 2.00, 2), ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       ROUND(IFNULL(@profit_price, 0) * 2.00, 2) - ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       CURDATE(), NOW(), '1',
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(), '',
       '月度抽盘差异已调账', NOW(), NOW(), 0
FROM DUAL WHERE @demo_warehouse_id IS NOT NULL AND @loss_product_id IS NOT NULL AND @profit_product_id IS NOT NULL;

-- 明细的账面数量取改账前的库存行数量，所以三条改账语句都要排在库存更新之前
INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @profit_book_qty, @profit_book_qty + 2.00, 2.00, @profit_price, ROUND(IFNULL(@profit_price, 0) * 2.00, 2),
       '', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @profit_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121002'
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l WHERE l.deleted = 0 AND l.source_type = 'wms_stocktake_order'
                                                    AND l.source_no = 'PDDEMO20261121002')
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.product_id = @profit_product_id);

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @loss_book_qty, @loss_book_qty - 1.00, -1.00, @loss_price, -ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       '', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @loss_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121002'
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l WHERE l.deleted = 0 AND l.source_type = 'wms_stocktake_order'
                                                    AND l.source_no = 'PDDEMO20261121002')
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.product_id = @loss_product_id);

-- 盘盈入库流水（change_type = 3）：库存行数量 +2
INSERT IGNORE INTO `wms_inventory_log`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `unit`,
     `change_type`, `change_qty`, `before_qty`, `after_qty`, `source_type`, `source_id`, `source_no`,
     `operator_id`, `operator_name`, `operate_time`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT v.warehouse_id, v.store_id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.unit, ''),
       '3', 2.00, @profit_book_qty, @profit_book_qty + 2.00, 'wms_stocktake_order', o.id, o.stocktake_no,
       @demo_admin_id, @demo_admin_name, o.effective_time, '盘盈入库', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @profit_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121002' AND @profit_book_qty IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l WHERE l.deleted = 0 AND l.source_type = 'wms_stocktake_order'
                                                    AND l.source_no = 'PDDEMO20261121002' AND l.product_id = @profit_product_id);

-- 改账基准取明细里的账面快照：库存行仍停在 book_qty 才推进到 actual_qty。
-- 用会话变量比不行——重跑脚本时 @profit_book_qty 已是改账后的数量，会把库存再加一遍。
UPDATE `wms_inventory` v
JOIN `wms_stocktake_item` i ON i.deleted = 0 AND i.product_id = v.product_id
JOIN `wms_stocktake_order` o ON o.deleted = 0 AND o.id = i.stocktake_id AND o.`stocktake_no` = 'PDDEMO20261121002'
SET v.quantity = i.actual_qty, v.version = v.version + 1, v.update_time = NOW()
WHERE v.deleted = 0 AND v.warehouse_id = o.warehouse_id AND v.product_id = @profit_product_id
  AND v.quantity = i.book_qty;

-- 盘亏出库流水（change_type = 8）：库存行数量 -1，与上面同一条不变量
INSERT IGNORE INTO `wms_inventory_log`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `unit`,
     `change_type`, `change_qty`, `before_qty`, `after_qty`, `source_type`, `source_id`, `source_no`,
     `operator_id`, `operator_name`, `operate_time`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT v.warehouse_id, v.store_id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.unit, ''),
       '8', -1.00, @loss_book_qty, @loss_book_qty - 1.00, 'wms_stocktake_order', o.id, o.stocktake_no,
       @demo_admin_id, @demo_admin_name, o.effective_time, '盘亏出库', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @loss_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121002' AND @loss_book_qty IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l WHERE l.deleted = 0 AND l.source_type = 'wms_stocktake_order'
                                                    AND l.source_no = 'PDDEMO20261121002' AND l.product_id = @loss_product_id);

UPDATE `wms_inventory` v
JOIN `wms_stocktake_item` i ON i.deleted = 0 AND i.product_id = v.product_id
JOIN `wms_stocktake_order` o ON o.deleted = 0 AND o.id = i.stocktake_id AND o.`stocktake_no` = 'PDDEMO20261121002'
SET v.quantity = i.actual_qty, v.version = v.version + 1, v.update_time = NOW()
WHERE v.deleted = 0 AND v.warehouse_id = o.warehouse_id AND v.product_id = @loss_product_id
  AND v.quantity = i.book_qty;

-- 4.3 已驳回：门店抽盘 1 行，总部驳回并留审核意见，库存不动
INSERT IGNORE INTO `wms_stocktake_order`
    (`stocktake_no`, `warehouse_id`, `store_id`, `stocktake_type`, `source_type`, `total_items`, `diff_items`,
     `profit_amount`, `loss_amount`, `diff_amount`, `check_date`, `effective_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT 'PDDEMO20261121003', @demo_warehouse_id, @demo_store_id, '1', 'store_submit', 1, 1,
       0.00, ROUND(IFNULL(@loss_price, 0) * 1.00, 2), -ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       CURDATE(), NULL, '2',
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(),
       '实盘数量与出入库单不符，请复核后重新发起', '差异原因待查', NOW(), NOW(), 0
FROM DUAL WHERE @demo_warehouse_id IS NOT NULL AND @loss_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @loss_book_qty, @loss_book_qty - 1.00, -1.00, @loss_price, -ROUND(IFNULL(@loss_price, 0) * 1.00, 2),
       '待复核', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @loss_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121003'
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.product_id = @loss_product_id);

-- 4.4 已作废：总部代登记后作废，未产生库存变动
INSERT IGNORE INTO `wms_stocktake_order`
    (`stocktake_no`, `warehouse_id`, `store_id`, `stocktake_type`, `source_type`, `total_items`, `diff_items`,
     `profit_amount`, `loss_amount`, `diff_amount`, `check_date`, `effective_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT 'PDDEMO20261121004', @demo_warehouse_id, @demo_store_id, '1', 'manual', 1, 1,
       ROUND(IFNULL(@profit_price, 0) * 1.00, 2), 0.00, ROUND(IFNULL(@profit_price, 0) * 1.00, 2),
       CURDATE(), NULL, '3',
       @demo_admin_id, @demo_admin_name, NULL, NULL, NULL, '', '重复登记，作废处理', NOW(), NOW(), 0
FROM DUAL WHERE @demo_warehouse_id IS NOT NULL AND @profit_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @profit_book_qty, @profit_book_qty + 1.00, 1.00, @profit_price, ROUND(IFNULL(@profit_price, 0) * 1.00, 2),
       '', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_warehouse_id AND v.product_id = @profit_product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121004'
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.product_id = @profit_product_id);

-- 演示数据自检：0 条不是失败，只说明库里没有在库商品或同仓可用商品不足 2 个，
-- 盘点功能本身不依赖这几张单，可在界面上自行发起
SELECT (SELECT COUNT(*) FROM `wms_stocktake_order` WHERE deleted = 0 AND `stocktake_no` LIKE 'PDDEMO%') AS demo_orders,
       (SELECT COUNT(*) FROM `wms_inventory_log` WHERE deleted = 0 AND source_type = 'wms_stocktake_order') AS stocktake_logs,
       IF(@demo_store_id IS NULL,
          'SKIPPED：wms_inventory 没有 quantity>0 的在库行，演示单不生成（功能不受影响）',
          IF(@profit_product_id IS NULL OR @loss_product_id IS NULL,
             'PARTIAL：仓内可用商品不足 2 个（含 quantity>=2 的盘亏样本），部分演示单未生成',
             'OK：4 张演示单齐了（待审核 1、已生效 1、已驳回 1、已作废 1），已生效单应有 2 条流水')) AS demo_status;

-- 已生效演示单的库存行必须已被改到实盘数量，两列不等说明第 4.2 节只跑了一半
SELECT o.stocktake_no, i.product_id, i.actual_qty, v.quantity,
       IF(v.quantity <=> i.actual_qty, 'OK', 'CHECK：库存行未与实盘对齐，重跑第 4.2 节的库存 UPDATE') AS check_status
FROM `wms_stocktake_order` o
JOIN `wms_stocktake_item` i ON i.deleted = 0 AND i.stocktake_id = o.id
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = o.warehouse_id AND v.product_id = i.product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261121002';

-- ------------------------------------------------------------
-- 5) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- SELECT `status`, COUNT(*) AS cnt FROM `wms_stocktake_order` WHERE deleted = 0 GROUP BY `status`;
-- SELECT o.stocktake_no, o.stocktake_type, o.`status`, o.store_id, o.total_items, o.diff_items,
--        o.profit_amount, o.loss_amount, o.diff_amount,
--        i.product_name, i.book_qty, i.actual_qty, i.diff_qty, i.unit_price, i.diff_amount AS item_diff
-- FROM `wms_stocktake_order` o
-- LEFT JOIN `wms_stocktake_item` i ON i.deleted = 0 AND i.stocktake_id = o.id
-- WHERE o.deleted = 0 AND o.stocktake_no LIKE 'PDDEMO%' ORDER BY o.id, i.product_id;
-- 表头差异项数与明细差异行数必须一致
-- SELECT o.stocktake_no, o.diff_items, COUNT(i.id) AS item_diff_rows
-- FROM `wms_stocktake_order` o
-- JOIN `wms_stocktake_item` i ON i.deleted = 0 AND i.stocktake_id = o.id AND i.diff_qty <> 0
-- WHERE o.deleted = 0 AND o.`status` = '1'
-- GROUP BY o.stocktake_no, o.diff_items HAVING o.diff_items <> COUNT(i.id);
-- 已生效的盘点单必须有对应流水，否则说明改账与状态推进未同事务
-- SELECT COUNT(*) AS stocktake_without_log FROM `wms_stocktake_order` o
-- WHERE o.deleted = 0 AND o.`status` = '1' AND o.diff_items > 0
--   AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
--                   WHERE l.deleted = 0 AND l.source_type = 'wms_stocktake_order' AND l.source_id = o.id);
-- 无差异的明细行不应产生流水
-- SELECT COUNT(*) AS zero_diff_with_log FROM `wms_stocktake_item` i
-- JOIN `wms_stocktake_order` o ON o.deleted = 0 AND o.id = i.stocktake_id AND o.`status` = '1'
-- JOIN `wms_inventory_log` l ON l.deleted = 0 AND l.source_type = 'wms_stocktake_order'
--   AND l.source_id = o.id AND l.product_id = i.product_id
-- WHERE i.deleted = 0 AND i.diff_qty = 0;
-- 账实核对：流水累计应等于库存行数量（与一期脚本同一条）
-- SELECT v.warehouse_id, v.product_id, v.quantity, IFNULL(SUM(l.change_qty), 0) AS log_sum
-- FROM `wms_inventory` v
-- LEFT JOIN `wms_inventory_log` l ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id AND l.product_id = v.product_id
-- WHERE v.deleted = 0
-- GROUP BY v.warehouse_id, v.product_id, v.quantity
-- HAVING v.quantity <> IFNULL(SUM(l.change_qty), 0);
-- ============================================================
-- 门店仓储（WMS）四期：门店调拨（调出扣减 + 调入在途占用，收货只解锁）
-- 日期：2026-11-23    分支：wms-dev
--
-- 执行方式（脚本可重复执行）：
--   已并入 supply_chain.sql，随文件自上而下执行
--
-- 内容：
--   1) 2 张 wms_ 表：调拨单、调拨明细
--   2) 列注释：locked_qty 由「恒为 0」改为调拨在途占用；入库单状态补 0-待收货；
--      流水/出库单来源补 wms_transfer_order
--   3) 管理端「调拨单」菜单与 wmsTransfer:* 动作码，授权超级管理员与采购运营
--   4) 演示数据：待审核 / 待收货（在途）/ 已驳回 / 已作废 各一张
--
-- 约定：
--   - 审核即成对入账：同一事务内调出店 quantity-q 写流水 9，调入店 quantity+q 且
--     locked_qty+q 写流水 4；可用量 = quantity - locked_qty，出库/盘亏扣减与盘点账面基准
--     都按可用量校验。调入店确认收货只解锁，不再改 quantity。
--   - 调拨单是唯一入口：审核通过时自动成对生成出库单（类型沿用 0/2，状态已出库）与
--     入库单（类型 4-调拨入库，状态 0-待收货）；不开放手工登记 0/2 类型出库单。
--   - 作废只作用于待审核（0→4）；在途与已完成单据不反向冲销，异常请走盘点差异。
--   - 菜单不写死 ID，按 menu_code 幂等（uk_menu_code 唯一）。
--   - 演示数据里「待收货」那张会真实产生调出/调入两侧流水与在途占用，
--     保证「库存行数量 = 该仓库该商品流水累计」这条不变量不被种子破坏；
--     整段演示数据放在一个事务里，失败即整体回滚。
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检（先跑这段，看 status 列再往下执行）
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '一期表 wms_inventory / wms_inventory_log' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.tables
               WHERE table_schema = DATABASE()
                 AND table_name IN ('wms_inventory', 'wms_inventory_log')) = 2,
             'OK', 'MISSING：库缺少前期结构，请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '二期表 wms_outbound_order / wms_outbound_item',
           IF((SELECT COUNT(*) FROM information_schema.tables
               WHERE table_schema = DATABASE()
                 AND table_name IN ('wms_outbound_order', 'wms_outbound_item')) = 2,
             'OK', 'MISSING：调拨审核要生成出库单，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '仓储目录 sys_menu.menu_code = wms（未删除）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 0 AND menu_code = 'wms'),
             'OK', 'MISSING：调拨单菜单无父级，第 3 节的 4 条插入会全部跳过')
    UNION ALL
    SELECT 4, '仓储目录被逻辑删除（menu_code = wms 且 deleted = 1）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 1 AND menu_code = 'wms'),
             'EXISTS：uk_menu_code 会吞掉重建，第 3 节已就地复活该目录', '无')
    UNION ALL
    SELECT 5, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
             'OK', 'MISSING：第 3 节的角色授权不会生效')
    UNION ALL
    SELECT 6, '演示数据前置：2 家启用门店 + 有 quantity>=2 的在库商品',
           IF((SELECT COUNT(*) FROM `store` WHERE deleted = 0 AND status = '0') >= 2
              AND EXISTS(SELECT 1 FROM `wms_inventory` WHERE deleted = 0 AND quantity >= 2),
             'OK', 'EMPTY：调拨功能不受影响，第 4 节演示单不生成')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `wms_transfer_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '调拨单ID',
  `transfer_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '调拨单号',
  `transfer_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '2' COMMENT '调拨类型: 0-门店配送 2-调拨出库（沿用出库类型码值）',
  `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'manual' COMMENT '来源: manual-总部代登记 store_submit-门店发起',
  `from_store_id` bigint NOT NULL COMMENT '调出门店ID',
  `from_warehouse_id` bigint NOT NULL COMMENT '调出门店仓ID',
  `to_store_id` bigint NOT NULL COMMENT '调入门店ID',
  `to_warehouse_id` bigint NOT NULL COMMENT '调入门店仓ID',
  `total_items` int NOT NULL DEFAULT 0 COMMENT '调拨商品项数',
  `total_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '调拨数量合计（商品单位不统一，仅作账面登记）',
  `total_amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '调拨金额合计',
  `status` varchar(32) NOT NULL DEFAULT '0' COMMENT '状态: 0-待审核 1-待收货 2-已完成 3-已驳回 4-已作废',
  `outbound_id` bigint NULL DEFAULT NULL COMMENT '审核通过时生成的调出出库单ID',
  `outbound_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '调出出库单号',
  `inbound_id` bigint NULL DEFAULT NULL COMMENT '审核通过时生成的调入入库单ID（待收货）',
  `inbound_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '调入入库单号',
  `transfer_time` datetime NULL DEFAULT NULL COMMENT '审核通过、调出扣减与调入在途入账时间',
  `receive_time` datetime NULL DEFAULT NULL COMMENT '调入店确认收货时间',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '发起人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '发起人名称',
  `audit_id` bigint NULL DEFAULT NULL COMMENT '审核人ID',
  `audit_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核人名称',
  `audit_time` datetime NULL DEFAULT NULL COMMENT '审核时间',
  `audit_remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核意见（驳回时必填）',
  `receive_operator_id` bigint NULL DEFAULT NULL COMMENT '收货人ID',
  `receive_operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '收货人名称',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_transfer_no`(`transfer_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_from_store`(`from_store_id` ASC, `deleted` ASC, `create_time` ASC) USING BTREE,
  INDEX `idx_to_store`(`to_store_id` ASC, `deleted` ASC, `status` ASC) USING BTREE,
  INDEX `idx_status`(`status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '门店调拨单表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `wms_transfer_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '调拨明细ID',
  `transfer_id` bigint NOT NULL COMMENT '调拨单ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位',
  `book_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '登记时调出仓库可用数量快照（仅作展示，审核按实时可用量校验）',
  `transfer_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '调拨数量',
  `unit_price` decimal(10, 2) NULL DEFAULT NULL COMMENT '单价（最近合格入库价、商品参考成本依次取值，仅用于金额登记）',
  `amount` decimal(12, 2) NOT NULL DEFAULT 0.00 COMMENT '金额 = 调拨数量 × 单价',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_transfer`(`transfer_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '门店调拨明细表' ROW_FORMAT = DYNAMIC;

-- ------------------------------------------------------------
-- 2) 列注释
-- ------------------------------------------------------------
ALTER TABLE `wms_inventory`
  MODIFY COLUMN `locked_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '占用数量（调拨在途占用），可用数量 = quantity - locked_qty';

ALTER TABLE `wms_inbound_order`
  MODIFY COLUMN `status` varchar(32) NOT NULL DEFAULT '2' COMMENT '状态: 0-待收货(调拨入库) 2-已入库 3-已作废';

ALTER TABLE `wms_inventory_log`
  MODIFY COLUMN `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '来源单据类型: wms_inbound_order-入库单 wms_outbound_order-出库单 wms_stocktake_order-盘点单 wms_transfer_order-调拨单 init-期初回补入库单';

ALTER TABLE `wms_outbound_order`
  MODIFY COLUMN `outbound_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '3' COMMENT '出库类型: 0-门店配送 1-采购退货 2-调拨出库 3-其他出库 4-报损出库 5-领用出库；0/2 由调拨单审核生成',
  MODIFY COLUMN `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'manual' COMMENT '来源单据类型: manual-总部代登记 store_submit-门店发起 wms_transfer_order-调拨单自动生成';

-- ------------------------------------------------------------
-- 3) 管理端菜单与动作码（调拨单页面 + 3 个按钮权限）
--    组件路径必须与 supply-chain-admin/src/views/wms/transfer/index.vue 一一对应
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'wms' AND deleted = 1;

SET @wms_parent_id = (SELECT m.id FROM `sys_menu` m WHERE m.deleted = 0 AND m.menu_code = 'wms' LIMIT 1);

SELECT IF(@wms_parent_id IS NULL,
          'SKIP：没有 deleted=0 的仓储目录，调拨单菜单未写入，请重新导入 supply_chain.sql',
          CONCAT('OK：仓储目录 menu_id = ', @wms_parent_id)) AS step_3_parent_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_parent_id, '调拨单', 'wms_transfer', 'menu', NULL, 'Switch', '/wms/transfer', 'wms/transfer/index', 'wmsTransfer:view',
       5, '0', '0', '门店间调拨的审核、在途跟踪与收货结果', NOW(), NOW(), 0
FROM DUAL WHERE @wms_parent_id IS NOT NULL;

-- 菜单已存在时刷新路由与权限，保证重复执行后与前端页面一致
UPDATE `sys_menu`
SET parent_id = IFNULL(@wms_parent_id, parent_id),
    menu_name = '调拨单', icon = 'Switch', path = '/wms/transfer', component = 'wms/transfer/index',
    permission = 'wmsTransfer:view', sort_order = 5, visible = '0', status = '0',
    remark = '门店间调拨的审核、在途跟踪与收货结果', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_transfer';

-- 调拨单排在盘点单之后，库存流水顺延一位
UPDATE `sys_menu` SET sort_order = 6, update_time = NOW()
WHERE deleted = 0 AND `menu_code` = 'wms_inventory_log' AND sort_order < 6;

UPDATE `sys_menu` SET deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('wms_transfer_create', 'wms_transfer_audit', 'wms_transfer_cancel') AND deleted = 1;

SET @wms_transfer_id = (SELECT m.id FROM `sys_menu` m WHERE m.deleted = 0 AND m.menu_code = 'wms_transfer' LIMIT 1);

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_transfer_id, '新建调拨单', 'wms_transfer_create', 'button', NULL, NULL, NULL, NULL, 'wmsTransfer:create',
       1, '1', '0', '调拨单-总部代登记与门店发起', NOW(), NOW(), 0
FROM DUAL WHERE @wms_transfer_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_transfer_id, '审核调拨单', 'wms_transfer_audit', 'button', NULL, NULL, NULL, NULL, 'wmsTransfer:audit',
       2, '1', '0', '调拨单-审核通过即两侧入账并生成出库/入库单', NOW(), NOW(), 0
FROM DUAL WHERE @wms_transfer_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_transfer_id, '作废调拨单', 'wms_transfer_cancel', 'button', NULL, NULL, NULL, NULL, 'wmsTransfer:cancel',
       3, '1', '0', '调拨单-作废待审核单据', NOW(), NOW(), 0
FROM DUAL WHERE @wms_transfer_id IS NOT NULL;

INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('wms', 'wms_transfer', 'wms_transfer_create', 'wms_transfer_audit', 'wms_transfer_cancel')
WHERE r.id IN (1, 2);

-- 菜单落库结果自检：应为 5 行（仓储目录 + 调拨单 + 3 个按钮），granted_roles 至少含 1 与 2
SELECT m.menu_code, m.id AS menu_id, m.parent_id, m.menu_type, m.permission,
       (SELECT GROUP_CONCAT(r.id ORDER BY r.id) FROM `sys_role_menu` rm
         JOIN `sys_role` r ON r.id = rm.role_id WHERE rm.menu_id = m.id) AS granted_roles
FROM `sys_menu` m
WHERE m.deleted = 0
  AND m.menu_code IN ('wms', 'wms_transfer', 'wms_transfer_create', 'wms_transfer_audit', 'wms_transfer_cancel')
ORDER BY m.menu_type DESC, m.sort_order;

-- ------------------------------------------------------------
-- 4) 演示数据
--    调出店取有 quantity>=2 在库商品的门店，调入店取另一家启用门店；
--    四张单覆盖 待审核 / 待收货 / 已驳回 / 已作废，只有「待收货」那张动库存。
--    待收货单：调出 -1、调入 +1 并锁定 1（在途），出库单已出库、入库单待收货；
--    调入店确认收货后解锁，即变成已完成，可作为收货链的现场验证数据。
--    整段放在事务里，重复执行按单号与流水守卫跳过，不会把库存改两遍。
-- ------------------------------------------------------------
SET @demo_from_store_id = (SELECT v.store_id FROM `wms_inventory` v
    JOIN `store` s ON s.deleted = 0 AND s.id = v.store_id AND s.status = '0'
    WHERE v.deleted = 0 AND v.quantity >= 2
    ORDER BY v.store_id, v.product_id LIMIT 1);
SET @demo_from_warehouse_id = (SELECT w.id FROM `wms_warehouse` w
    WHERE w.deleted = 0 AND w.store_id = @demo_from_store_id LIMIT 1);
SET @demo_product_id = (SELECT v.product_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.quantity >= 2
    ORDER BY v.product_id LIMIT 1);
SET @demo_from_qty = (SELECT v.quantity FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id LIMIT 1);
-- 调拨明细的 book_qty 记录登记时可用量，与运行时 buildItems 口径一致
SET @demo_from_available_qty = (SELECT v.quantity - v.locked_qty FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id LIMIT 1);
SET @demo_to_store_id = (SELECT s.id FROM `store` s
    WHERE s.deleted = 0 AND s.status = '0' AND s.id <> IFNULL(@demo_from_store_id, 0)
    ORDER BY s.id LIMIT 1);
SET @demo_price = (SELECT p.reference_price FROM `product` p
    WHERE p.deleted = 0 AND p.id = @demo_product_id);
SET @demo_store_account_id = (SELECT a.id FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_from_store_id ORDER BY a.id LIMIT 1);
SET @demo_store_account_name = (SELECT IFNULL(a.contact_name, a.account) FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_from_store_id ORDER BY a.id LIMIT 1);
SET @demo_admin_id = (SELECT u.id FROM `sys_user` u WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);
SET @demo_admin_name = (SELECT IFNULL(u.real_name, u.username) FROM `sys_user` u
    WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);

-- 调入店可能还没开通门店仓，按 ensureWarehouse 的规则补建，保证演示单两侧都有仓库
INSERT INTO `wms_warehouse`
    (`warehouse_code`, `warehouse_name`, `warehouse_type`, `store_id`, `address`,
     `contact_name`, `contact_phone`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT CONCAT('SW', s.store_code), CONCAT(s.store_name, '门店仓'), '0', s.id, IFNULL(s.address, ''),
       IFNULL(s.contact_name, ''), IFNULL(s.contact_phone, ''), s.status, '门店收货自动入库的目标仓库', NOW(), NOW(), 0
FROM `store` s
WHERE s.deleted = 0 AND s.id = @demo_to_store_id
  AND NOT EXISTS (SELECT 1 FROM `wms_warehouse` w WHERE w.deleted = 0 AND w.store_id = s.id);

SET @demo_to_warehouse_id = (SELECT w.id FROM `wms_warehouse` w
    WHERE w.deleted = 0 AND w.store_id = @demo_to_store_id LIMIT 1);

-- 调入仓可能没有该商品库存行，先补一条空行；在途数量随后落在这一行上
INSERT INTO `wms_inventory`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `quantity`, `locked_qty`, `unit_cost`, `version`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @demo_to_warehouse_id, @demo_to_store_id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''),
       IFNULL(v.specification, ''), IFNULL(v.unit, ''), 0, 0, 0, 0, '', NOW(), NOW(), 0
FROM `wms_inventory` v
WHERE v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
  AND @demo_to_warehouse_id IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory` t
                  WHERE t.deleted = 0 AND t.warehouse_id = @demo_to_warehouse_id AND t.product_id = v.product_id);

SET @demo_to_book_qty = (SELECT v.quantity FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.warehouse_id = @demo_to_warehouse_id AND v.product_id = @demo_product_id LIMIT 1);
-- 空行补建失败（例如调入仓不存在）时按 0 计，演示段末尾的自检会提示
SET @demo_to_book_qty = IFNULL(@demo_to_book_qty, 0);

START TRANSACTION;

-- 4.1 待审核：总部代登记，审核前不动库存
INSERT IGNORE INTO `wms_transfer_order`
    (`transfer_no`, `transfer_type`, `source_type`, `from_store_id`, `from_warehouse_id`, `to_store_id`, `to_warehouse_id`,
     `total_items`, `total_qty`, `total_amount`, `status`,
     `outbound_id`, `outbound_no`, `inbound_id`, `inbound_no`, `transfer_time`, `receive_time`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `receive_operator_id`, `receive_operator_name`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'TRDEMO20261123001', '2', 'manual', @demo_from_store_id, @demo_from_warehouse_id, @demo_to_store_id, @demo_to_warehouse_id,
       1, 1.00, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '0',
       NULL, '', NULL, '', NULL, NULL,
       @demo_admin_id, @demo_admin_name, NULL, NULL, NULL, '',
       NULL, '', '邻店缺货，拟调拨应急', NOW(), NOW(), 0
FROM DUAL WHERE @demo_from_store_id IS NOT NULL AND @demo_to_store_id IS NOT NULL AND @demo_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_transfer_item`
    (`transfer_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `transfer_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @demo_from_available_qty, 1.00, @demo_price, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_transfer_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE o.deleted = 0 AND o.`transfer_no` = 'TRDEMO20261123001'
  AND NOT EXISTS (SELECT 1 FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = o.id AND i.product_id = v.product_id);

-- 4.2 待收货：已审核，调出 -1、调入 +1 并在途锁定 1，出库单已出库、入库单待收货
--     可用量快照取自 4.2 改账前的库存行；重跑时库存已变，但流水守卫会跳过改账
INSERT IGNORE INTO `wms_transfer_order`
    (`transfer_no`, `transfer_type`, `source_type`, `from_store_id`, `from_warehouse_id`, `to_store_id`, `to_warehouse_id`,
     `total_items`, `total_qty`, `total_amount`, `status`,
     `outbound_id`, `outbound_no`, `inbound_id`, `inbound_no`, `transfer_time`, `receive_time`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `receive_operator_id`, `receive_operator_name`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'TRDEMO20261123002', '2', 'store_submit', @demo_from_store_id, @demo_from_warehouse_id, @demo_to_store_id, @demo_to_warehouse_id,
       1, 1.00, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '1',
       NULL, '', NULL, '', NOW(), NULL,
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(), '',
       NULL, '', '门店间调拨，待调入店确认收货', NOW(), NOW(), 0
FROM DUAL WHERE @demo_from_store_id IS NOT NULL AND @demo_to_store_id IS NOT NULL AND @demo_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_transfer_item`
    (`transfer_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `transfer_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @demo_from_available_qty, 1.00, @demo_price, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_transfer_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE o.deleted = 0 AND o.`transfer_no` = 'TRDEMO20261123002'
  AND NOT EXISTS (SELECT 1 FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = o.id AND i.product_id = v.product_id);

-- 调出出库单（类型 2-调拨出库，已出库）
INSERT IGNORE INTO `wms_outbound_order`
    (`outbound_no`, `warehouse_id`, `store_id`, `outbound_type`, `source_type`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `outbound_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `evidence_images`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'OBDEMO20261123001', @demo_from_warehouse_id, @demo_from_store_id, '2', 'wms_transfer_order', 'TRDEMO20261123002',
       NULL, NULL, '', 1.00, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), NOW(), '1',
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(), '调拨审核自动生成',
       '', '门店调拨出库', NOW(), NOW(), 0
FROM DUAL WHERE @demo_from_store_id IS NOT NULL AND @demo_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_outbound_item`
    (`outbound_id`, `order_item_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `outbound_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, NULL, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       1.00, @demo_price, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_outbound_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE o.deleted = 0 AND o.`outbound_no` = 'OBDEMO20261123001'
  AND NOT EXISTS (SELECT 1 FROM `wms_outbound_item` i WHERE i.deleted = 0 AND i.outbound_id = o.id AND i.product_id = v.product_id);

-- 调入入库单（类型 4-调拨入库，待收货）
INSERT IGNORE INTO `wms_inbound_order`
    (`inbound_no`, `warehouse_id`, `store_id`, `inbound_type`, `source_type`, `source_id`, `source_no`,
     `order_id`, `supplier_id`, `supplier_name`, `total_qty`, `total_amount`, `inbound_time`, `status`,
     `operator_id`, `operator_name`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'INDEMO20261123001', @demo_to_warehouse_id, @demo_to_store_id, '4', 'wms_transfer_order', t.id, t.transfer_no,
       NULL, NULL, '', 1.00, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), NULL, '0',
       @demo_admin_id, @demo_admin_name, '门店调拨待收货', NOW(), NOW(), 0
FROM `wms_transfer_order` t
WHERE t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002' AND @demo_to_warehouse_id IS NOT NULL;

INSERT IGNORE INTO `wms_inbound_item`
    (`inbound_id`, `receiving_item_id`, `order_item_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `expected_qty`, `received_qty`, `qualified_qty`, `damaged_qty`, `shortage_qty`,
     `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT b.id, NULL, NULL, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       1.00, 1.00, 1.00, 0.00, 0.00, @demo_price, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_inbound_order` b
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE b.deleted = 0 AND b.`inbound_no` = 'INDEMO20261123001'
  AND NOT EXISTS (SELECT 1 FROM `wms_inbound_item` i WHERE i.deleted = 0 AND i.inbound_id = b.id AND i.product_id = v.product_id);

-- 出库扣减（change_type 9）：调出仓 -1
-- 必须连上演示单本体：单店部署没有第二家门店时 4.2 的单据不生成，
-- 只挂流水守卫会让库存先减一刀却写不出对应的出库流水
UPDATE `wms_inventory` v
JOIN `wms_transfer_order` t ON t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002'
SET v.quantity = v.quantity - 1.00, v.version = v.version + 1, v.update_time = NOW()
WHERE v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
  AND v.quantity >= 1
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
                  WHERE l.deleted = 0 AND l.source_type = 'wms_transfer_order'
                    AND l.source_no = 'TRDEMO20261123002' AND l.product_id = v.product_id);

-- 调入入账（change_type 4）并锁定在途：调入仓 +1、locked_qty +1
UPDATE `wms_inventory` v
JOIN `wms_transfer_order` t ON t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002'
SET v.quantity = v.quantity + 1.00, v.locked_qty = v.locked_qty + 1.00,
    v.version = v.version + 1, v.update_time = NOW()
WHERE v.deleted = 0 AND v.warehouse_id = @demo_to_warehouse_id AND v.product_id = @demo_product_id
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
                  WHERE l.deleted = 0 AND l.source_type = 'wms_transfer_order'
                    AND l.source_no = 'TRDEMO20261123002' AND l.product_id = v.product_id);

INSERT IGNORE INTO `wms_inventory_log`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `unit`,
     `change_type`, `change_qty`, `before_qty`, `after_qty`, `source_type`, `source_id`, `source_no`,
     `operator_id`, `operator_name`, `operate_time`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @demo_from_warehouse_id, @demo_from_store_id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.unit, ''),
       '9', -1.00, @demo_from_qty, @demo_from_qty - 1.00, 'wms_transfer_order', t.id, t.transfer_no,
       @demo_admin_id, @demo_admin_name, t.transfer_time, '调拨出库', NOW(), NOW(), 0
FROM `wms_transfer_order` t
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002' AND @demo_from_qty IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
                  WHERE l.deleted = 0 AND l.source_type = 'wms_transfer_order'
                    AND l.source_no = 'TRDEMO20261123002' AND l.product_id = @demo_product_id AND l.change_type = '9');

INSERT IGNORE INTO `wms_inventory_log`
    (`warehouse_id`, `store_id`, `product_id`, `product_code`, `product_name`, `unit`,
     `change_type`, `change_qty`, `before_qty`, `after_qty`, `source_type`, `source_id`, `source_no`,
     `operator_id`, `operator_name`, `operate_time`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @demo_to_warehouse_id, @demo_to_store_id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.unit, ''),
       '4', 1.00, @demo_to_book_qty, @demo_to_book_qty + 1.00, 'wms_transfer_order', t.id, t.transfer_no,
       @demo_admin_id, @demo_admin_name, t.transfer_time, '调拨入库（在途）', NOW(), NOW(), 0
FROM `wms_transfer_order` t
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_to_warehouse_id AND v.product_id = @demo_product_id
WHERE t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002'
  AND NOT EXISTS (SELECT 1 FROM `wms_inventory_log` l
                  WHERE l.deleted = 0 AND l.source_type = 'wms_transfer_order'
                    AND l.source_no = 'TRDEMO20261123002' AND l.product_id = @demo_product_id AND l.change_type = '4');

-- 回填调拨单与两张凭证的关联
UPDATE `wms_transfer_order` t
JOIN `wms_outbound_order` o ON o.deleted = 0 AND o.`outbound_no` = 'OBDEMO20261123001'
JOIN `wms_inbound_order` b ON b.deleted = 0 AND b.`inbound_no` = 'INDEMO20261123001'
SET t.outbound_id = o.id, t.outbound_no = o.outbound_no, t.inbound_id = b.id, t.inbound_no = b.inbound_no,
    t.update_time = NOW()
WHERE t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002';

-- 4.3 已驳回：门店发起，总部驳回并留审核意见，库存不动
INSERT IGNORE INTO `wms_transfer_order`
    (`transfer_no`, `transfer_type`, `source_type`, `from_store_id`, `from_warehouse_id`, `to_store_id`, `to_warehouse_id`,
     `total_items`, `total_qty`, `total_amount`, `status`,
     `outbound_id`, `outbound_no`, `inbound_id`, `inbound_no`, `transfer_time`, `receive_time`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `receive_operator_id`, `receive_operator_name`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'TRDEMO20261123003', '2', 'store_submit', @demo_from_store_id, @demo_from_warehouse_id, @demo_to_store_id, @demo_to_warehouse_id,
       1, 1.00, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '3',
       NULL, '', NULL, '', NULL, NULL,
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(),
       '调出店库存需先保障本店销售，暂不调拨',
       NULL, '', '邻店调拨申请', NOW(), NOW(), 0
FROM DUAL WHERE @demo_from_store_id IS NOT NULL AND @demo_to_store_id IS NOT NULL AND @demo_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_transfer_item`
    (`transfer_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `transfer_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @demo_from_available_qty, 1.00, @demo_price, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_transfer_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE o.deleted = 0 AND o.`transfer_no` = 'TRDEMO20261123003'
  AND NOT EXISTS (SELECT 1 FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = o.id AND i.product_id = v.product_id);

-- 4.4 已作废：总部代登记后作废，未产生库存变动
INSERT IGNORE INTO `wms_transfer_order`
    (`transfer_no`, `transfer_type`, `source_type`, `from_store_id`, `from_warehouse_id`, `to_store_id`, `to_warehouse_id`,
     `total_items`, `total_qty`, `total_amount`, `status`,
     `outbound_id`, `outbound_no`, `inbound_id`, `inbound_no`, `transfer_time`, `receive_time`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`,
     `receive_operator_id`, `receive_operator_name`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 'TRDEMO20261123004', '0', 'manual', @demo_from_store_id, @demo_from_warehouse_id, @demo_to_store_id, @demo_to_warehouse_id,
       1, 1.00, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '4',
       NULL, '', NULL, '', NULL, NULL,
       @demo_admin_id, @demo_admin_name, NULL, NULL, NULL, '',
       NULL, '', '重复登记，作废处理', NOW(), NOW(), 0
FROM DUAL WHERE @demo_from_store_id IS NOT NULL AND @demo_to_store_id IS NOT NULL AND @demo_product_id IS NOT NULL;

INSERT IGNORE INTO `wms_transfer_item`
    (`transfer_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `transfer_qty`, `unit_price`, `amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       @demo_from_available_qty, 1.00, @demo_price, ROUND(IFNULL(@demo_price, 0) * 1.00, 2), '', NOW(), NOW(), 0
FROM `wms_transfer_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = @demo_from_warehouse_id AND v.product_id = @demo_product_id
WHERE o.deleted = 0 AND o.`transfer_no` = 'TRDEMO20261123004'
  AND NOT EXISTS (SELECT 1 FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = o.id AND i.product_id = v.product_id);

COMMIT;

-- 演示数据自检：0 条不是失败，只说明库里没有满足条件的门店或在库商品
SELECT (SELECT COUNT(*) FROM `wms_transfer_order` WHERE deleted = 0 AND `transfer_no` LIKE 'TRDEMO%') AS demo_orders,
       (SELECT COUNT(*) FROM `wms_inventory_log` WHERE deleted = 0 AND source_type = 'wms_transfer_order') AS transfer_logs,
       IF(@demo_from_store_id IS NULL,
          'SKIPPED：没有 quantity>=2 的在库商品，演示单不生成（功能不受影响）',
          IF(@demo_to_store_id IS NULL,
             'PARTIAL：没有第二家启用门店，调拨演示单需两家门店',
             'OK：4 张演示单齐了（待审核 1、待收货 1、已驳回 1、已作废 1），待收货单应有 2 条流水')) AS demo_status;

-- 待收货演示单的两侧库存必须已入账且调入侧锁定 1，否则说明 4.2 只跑了一半
SELECT t.transfer_no, t.status,
       (SELECT v.quantity FROM `wms_inventory` v WHERE v.deleted = 0 AND v.warehouse_id = t.from_warehouse_id AND v.product_id = (SELECT i.product_id FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = t.id LIMIT 1)) AS from_qty,
       (SELECT v.quantity FROM `wms_inventory` v WHERE v.deleted = 0 AND v.warehouse_id = t.to_warehouse_id AND v.product_id = (SELECT i.product_id FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = t.id LIMIT 1)) AS to_qty,
       (SELECT v.locked_qty FROM `wms_inventory` v WHERE v.deleted = 0 AND v.warehouse_id = t.to_warehouse_id AND v.product_id = (SELECT i.product_id FROM `wms_transfer_item` i WHERE i.deleted = 0 AND i.transfer_id = t.id LIMIT 1)) AS to_locked_qty,
       IF((SELECT COUNT(*) FROM `wms_inventory_log` l WHERE l.deleted = 0 AND l.source_type = 'wms_transfer_order' AND l.source_id = t.id) = 2,
          'OK', 'CHECK：待收货单应有调出/调入两条流水') AS log_status
FROM `wms_transfer_order` t
WHERE t.deleted = 0 AND t.`transfer_no` = 'TRDEMO20261123002';

-- ------------------------------------------------------------
-- 5) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- SELECT `status`, COUNT(*) AS cnt FROM `wms_transfer_order` WHERE deleted = 0 GROUP BY `status`;
-- 调拨单状态为待收货/已完成时必须有成对的出库单与入库单
-- SELECT t.transfer_no, t.status, o.outbound_no, b.inbound_no, b.status AS inbound_status
-- FROM `wms_transfer_order` t
-- LEFT JOIN `wms_outbound_order` o ON o.deleted = 0 AND o.id = t.outbound_id
-- LEFT JOIN `wms_inbound_order` b ON b.deleted = 0 AND b.id = t.inbound_id
-- WHERE t.deleted = 0 AND t.`status` IN ('1', '2');
-- 在途单据的调入仓必须有对应数量的 locked_qty
-- SELECT t.transfer_no, i.product_id, i.transfer_qty, v.quantity, v.locked_qty
-- FROM `wms_transfer_order` t
-- JOIN `wms_transfer_item` i ON i.deleted = 0 AND i.transfer_id = t.id
-- LEFT JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = t.to_warehouse_id AND v.product_id = i.product_id
-- WHERE t.deleted = 0 AND t.`status` = '1' AND IFNULL(v.locked_qty, 0) < i.transfer_qty;
-- 账实核对：流水累计应等于库存行数量（与一期脚本同一条）
-- SELECT v.warehouse_id, v.product_id, v.quantity, IFNULL(SUM(l.change_qty), 0) AS log_sum
-- FROM `wms_inventory` v
-- LEFT JOIN `wms_inventory_log` l ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id AND l.product_id = v.product_id
-- WHERE v.deleted = 0
-- GROUP BY v.warehouse_id, v.product_id, v.quantity
-- HAVING v.quantity <> IFNULL(SUM(l.change_qty), 0);
-- ============================================================
-- 门店仓储（WMS）五期：全盘盘点（两阶段清点 + 漏盘按账面保留）
-- 日期：2026-11-27    分支：wms-dev
--
-- 执行方式（脚本可重复执行）：
--   已并入 supply_chain.sql，随文件自上而下执行
--
-- 内容：
--   1) wms_stocktake_item.actual_qty 改为可空（NULL = 未盘）
--   2) wms_stocktake_order 新增 missed_items（漏盘项数，幂等新增）
--   3) 盘点单字段注释：类型不再「预留全盘」，状态补 4-盘点中
--   4) 演示数据：盘点中（部分已盘）与已生效（零差异）各一张，均不改库存
--
-- 约定：
--   - 全盘两阶段：门店发起即盘点中，按门店仓 quantity>0 的商品自动生成明细
--     （含调拨在途占用行，账面取可用量 quantity - locked_qty），门店分批保存实盘数量，
--     提交后才进入待审核，再由总部审核生效。
--   - 漏盘兜底：实盘数量为空的行按账面保留，审核时不改账、不写流水，只把差异归零，
--     单据记录未盘项数，提交时门店需确认。
--   - 同一门店同时只允许一张盘点中或待审核的全盘单；作废范围扩大到盘点中与待审核。
--   - 不新增菜单/动作码，沿用三期已授权的盘点单页面与 wmsStocktake:* 权限。
--   - 演示数据里的两张单都不产生库存变动，保证「库存行数量 = 流水累计」不变量不被种子破坏；
--     演示段整体放在事务里，按单号与「单据尚无明细」守卫跳过，重复执行不会重复生成。
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检（先跑这段，看 status 列再往下执行）
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '三期表 wms_stocktake_order / wms_stocktake_item' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.tables
               WHERE table_schema = DATABASE()
                 AND table_name IN ('wms_stocktake_order', 'wms_stocktake_item')) = 2,
             'OK', 'MISSING：库缺少前期结构，请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '一期表 wms_inventory / wms_inventory_log',
           IF((SELECT COUNT(*) FROM information_schema.tables
               WHERE table_schema = DATABASE()
                 AND table_name IN ('wms_inventory', 'wms_inventory_log')) = 2,
             'OK', 'MISSING：全盘范围取门店仓在库行，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '门店仓表 wms_warehouse',
           IF(EXISTS(SELECT 1 FROM information_schema.tables
                     WHERE table_schema = DATABASE() AND table_name = 'wms_warehouse'),
             'OK', 'MISSING：全盘按门店仓取范围，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 4, '启用门店（store.status = 0）',
           IF(EXISTS(SELECT 1 FROM `store` WHERE deleted = 0 AND status = '0'),
             'OK', 'EMPTY：全盘功能不受影响，第 4 节演示单不生成')
    UNION ALL
    SELECT 5, '有在库商品的门店（wms_inventory.quantity > 0）',
           IF(EXISTS(SELECT 1 FROM `wms_inventory` WHERE deleted = 0 AND quantity > 0),
             'OK', 'EMPTY：全盘要按在库行生成明细，演示单不生成（功能不受影响）')
    UNION ALL
    SELECT 6, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM `sys_role` WHERE id IN (1, 2) AND deleted = 0) = 2,
             'OK', 'WARN：不改权限也不影响本脚本，仅提示盘点审核角色可能缺失')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构调整
-- ------------------------------------------------------------
-- 1.1 实盘数量允许为空：全盘未盘行不写实盘，漏盘按账面保留
ALTER TABLE `wms_stocktake_item`
  MODIFY COLUMN `actual_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '实盘数量（NULL 表示未盘，0 表示盘空）';

-- 1.2 漏盘项数：MySQL 8 不支持 ADD COLUMN IF NOT EXISTS，用 information_schema 判断后动态执行
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'ALTER TABLE `wms_stocktake_order` ADD COLUMN `missed_items` int NOT NULL DEFAULT 0 COMMENT ''未盘商品项数（全盘漏盘按账面保留）'' AFTER `total_items`',
    'SELECT 1')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'wms_stocktake_order'
    AND COLUMN_NAME = 'missed_items'
);
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.3 列注释：盘点类型不再预留全盘，状态补 4-盘点中
ALTER TABLE `wms_stocktake_order`
  MODIFY COLUMN `stocktake_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '1' COMMENT '盘点类型: 0-全盘（按在库商品自动生成明细，漏盘按账面保留） 1-抽盘',
  MODIFY COLUMN `status` varchar(32) NOT NULL DEFAULT '0' COMMENT '状态: 0-待审核 1-已生效 2-已驳回 3-已作废 4-盘点中';

-- ------------------------------------------------------------
-- 2) 落库自检：两列必须已就位，否则后端全盘链路会报错
-- ------------------------------------------------------------
SELECT column_name, is_nullable, column_type, column_comment
FROM information_schema.COLUMNS
WHERE table_schema = DATABASE()
  AND table_name = 'wms_stocktake_item'
  AND column_name = 'actual_qty';

SELECT column_name, is_nullable, column_default, column_comment
FROM information_schema.COLUMNS
WHERE table_schema = DATABASE()
  AND table_name = 'wms_stocktake_order'
  AND column_name = 'missed_items';

-- ------------------------------------------------------------
-- 3) 演示数据准备
--    盘点中单优先放到「第二家有在库商品的门店」，避免把主演示门店的全盘发起入口锁住；
--    已生效（零差异）单放在第一家有在库商品的门店。
-- ------------------------------------------------------------
SET @demo_store_id = (SELECT v.store_id FROM `wms_inventory` v
    JOIN `store` s ON s.deleted = 0 AND s.id = v.store_id AND s.status = '0'
    WHERE v.deleted = 0 AND v.quantity > 0
    ORDER BY v.store_id, v.product_id LIMIT 1);
SET @demo_warehouse_id = (SELECT v.warehouse_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.store_id = @demo_store_id AND v.quantity > 0
    ORDER BY v.product_id LIMIT 1);
SET @demo_store_account_id = (SELECT a.id FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_store_id ORDER BY a.id LIMIT 1);
SET @demo_store_account_name = (SELECT IFNULL(a.contact_name, a.account) FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_store_id ORDER BY a.id LIMIT 1);

SET @demo_counting_store_id = (SELECT DISTINCT v.store_id FROM `wms_inventory` v
    JOIN `store` s ON s.deleted = 0 AND s.id = v.store_id AND s.status = '0'
    WHERE v.deleted = 0 AND v.quantity > 0 AND v.store_id <> IFNULL(@demo_store_id, 0)
    ORDER BY v.store_id LIMIT 1);
SET @demo_counting_warehouse_id = (SELECT v.warehouse_id FROM `wms_inventory` v
    WHERE v.deleted = 0 AND v.store_id = @demo_counting_store_id AND v.quantity > 0
    ORDER BY v.product_id LIMIT 1);
SET @demo_counting_account_id = (SELECT a.id FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_counting_store_id ORDER BY a.id LIMIT 1);
SET @demo_counting_account_name = (SELECT IFNULL(a.contact_name, a.account) FROM `store_account` a
    WHERE a.deleted = 0 AND a.store_id = @demo_counting_store_id ORDER BY a.id LIMIT 1);

SET @demo_admin_id = (SELECT u.id FROM `sys_user` u WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);
SET @demo_admin_name = (SELECT IFNULL(u.real_name, u.username) FROM `sys_user` u
    WHERE u.deleted = 0 ORDER BY u.id LIMIT 1);

START TRANSACTION;

-- 4.1 盘点中：门店发起全盘，最多生成 5 行明细，实盘先留空
INSERT IGNORE INTO `wms_stocktake_order`
    (`stocktake_no`, `warehouse_id`, `store_id`, `stocktake_type`, `source_type`, `total_items`, `missed_items`,
     `diff_items`, `profit_amount`, `loss_amount`, `diff_amount`, `check_date`, `effective_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT 'PDDEMO20261127001', @demo_counting_warehouse_id, @demo_counting_store_id, '0', 'store_submit', 0, 0,
       0, 0.00, 0.00, 0.00, CURDATE(), NULL, '4',
       @demo_counting_account_id, @demo_counting_account_name, NULL, NULL, NULL, '',
       '月度全盘进行中，已盘部分商品', NOW(), NOW(), 0
FROM DUAL WHERE @demo_counting_store_id IS NOT NULL AND @demo_counting_warehouse_id IS NOT NULL;

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       v.quantity - IFNULL(v.locked_qty, 0), NULL, 0.00, p.reference_price, 0.00, '', NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = o.warehouse_id AND v.quantity > 0
LEFT JOIN `product` p ON p.deleted = 0 AND p.id = v.product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261127001'
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id)
ORDER BY v.product_id
LIMIT 5;

-- 把前 2 行标记为已盘（实盘 = 账面，零差异），演示「已盘 2 / 未盘 N」的进度
UPDATE `wms_stocktake_item` t
JOIN (
    SELECT i.id FROM `wms_stocktake_item` i
    JOIN `wms_stocktake_order` o ON o.deleted = 0 AND o.id = i.stocktake_id AND o.`stocktake_no` = 'PDDEMO20261127001'
    WHERE i.deleted = 0 AND i.actual_qty IS NULL
      AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` x
                      WHERE x.deleted = 0 AND x.stocktake_id = o.id AND x.actual_qty IS NOT NULL)
    ORDER BY i.product_id LIMIT 2
) pick ON pick.id = t.id
SET t.actual_qty = t.book_qty, t.update_time = NOW();

-- 4.2 已生效：总部代登记全盘，全部商品实盘 = 账面，审核通过零差异，不改库存不写流水
INSERT IGNORE INTO `wms_stocktake_order`
    (`stocktake_no`, `warehouse_id`, `store_id`, `stocktake_type`, `source_type`, `total_items`, `missed_items`,
     `diff_items`, `profit_amount`, `loss_amount`, `diff_amount`, `check_date`, `effective_time`, `status`,
     `operator_id`, `operator_name`, `audit_id`, `audit_name`, `audit_time`, `audit_remark`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT 'PDDEMO20261127002', @demo_warehouse_id, @demo_store_id, '0', 'store_submit', 0, 0,
       0, 0.00, 0.00, 0.00, CURDATE(), NOW(), '1',
       @demo_store_account_id, @demo_store_account_name, @demo_admin_id, @demo_admin_name, NOW(), '',
       '月度全盘无差异，已审核生效', NOW(), NOW(), 0
FROM DUAL WHERE @demo_store_id IS NOT NULL AND @demo_warehouse_id IS NOT NULL;

INSERT IGNORE INTO `wms_stocktake_item`
    (`stocktake_id`, `product_id`, `product_code`, `product_name`, `specification`, `unit`,
     `book_qty`, `actual_qty`, `diff_qty`, `unit_price`, `diff_amount`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT o.id, v.product_id, IFNULL(v.product_code, ''), IFNULL(v.product_name, ''), IFNULL(v.specification, ''), IFNULL(v.unit, ''),
       v.quantity - IFNULL(v.locked_qty, 0), v.quantity - IFNULL(v.locked_qty, 0), 0.00, p.reference_price, 0.00, '',
       NOW(), NOW(), 0
FROM `wms_stocktake_order` o
JOIN `wms_inventory` v ON v.deleted = 0 AND v.warehouse_id = o.warehouse_id AND v.quantity > 0
LEFT JOIN `product` p ON p.deleted = 0 AND p.id = v.product_id
WHERE o.deleted = 0 AND o.`stocktake_no` = 'PDDEMO20261127002'
  AND NOT EXISTS (SELECT 1 FROM `wms_stocktake_item` i WHERE i.deleted = 0 AND i.stocktake_id = o.id)
ORDER BY v.product_id
LIMIT 5;

-- 按明细回写两单的项数/漏盘数/差异汇总（重复执行也只会得到同一结果）
UPDATE `wms_stocktake_order` o
SET o.total_items = (SELECT COUNT(*) FROM `wms_stocktake_item` i
                     WHERE i.deleted = 0 AND i.stocktake_id = o.id),
    o.missed_items = (SELECT COUNT(*) FROM `wms_stocktake_item` i
                      WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.actual_qty IS NULL),
    o.update_time = NOW()
WHERE o.deleted = 0 AND o.`stocktake_no` IN ('PDDEMO20261127001', 'PDDEMO20261127002');

COMMIT;

-- 演示数据自检：0 条不是失败，只说明库里没有满足条件的在库商品
SELECT (SELECT COUNT(*) FROM `wms_stocktake_order`
        WHERE deleted = 0 AND `stocktake_no` IN ('PDDEMO20261127001', 'PDDEMO20261127002')) AS demo_orders,
       (SELECT COUNT(*) FROM `wms_inventory_log`
        WHERE deleted = 0 AND source_type = 'wms_stocktake_order'
          AND source_no IN ('PDDEMO20261127001', 'PDDEMO20261127002')) AS demo_logs,
       IF(@demo_store_id IS NULL,
          'SKIPPED：没有 quantity>0 的在库行，演示单不生成（功能不受影响）',
          IF(@demo_counting_store_id IS NULL,
             'PARTIAL：只有一家门店有在库商品，盘点中演示单未生成（已生效单已生成）',
             'OK：盘点中 / 已生效各 1 张，且都不产生库存流水')) AS demo_status;

-- ------------------------------------------------------------
-- 5) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- 盘点单状态分布：应能看到 4-盘点中
-- SELECT `status`, COUNT(*) AS cnt FROM `wms_stocktake_order` WHERE deleted = 0 GROUP BY `status`;
-- 全盘单的未盘项数应与「实盘为空」的明细行数一致
-- SELECT o.stocktake_no, o.total_items, o.missed_items,
--        (SELECT COUNT(*) FROM `wms_stocktake_item` i
--         WHERE i.deleted = 0 AND i.stocktake_id = o.id AND i.actual_qty IS NULL) AS null_rows
-- FROM `wms_stocktake_order` o
-- WHERE o.deleted = 0 AND o.stocktake_type = '0';
-- 演示单不应产生库存流水
-- SELECT COUNT(*) AS demo_logs FROM `wms_inventory_log`
-- WHERE deleted = 0 AND source_no IN ('PDDEMO20261127001', 'PDDEMO20261127002');
-- 账实核对：流水累计应等于库存行数量（与一期脚本同一条）
-- SELECT v.warehouse_id, v.product_id, v.quantity, IFNULL(SUM(l.change_qty), 0) AS log_sum
-- FROM `wms_inventory` v
-- LEFT JOIN `wms_inventory_log` l ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id AND l.product_id = v.product_id
-- WHERE v.deleted = 0
-- GROUP BY v.warehouse_id, v.product_id, v.quantity
-- HAVING v.quantity <> IFNULL(SUM(l.change_qty), 0);
-- ============================================================
-- 六期：单据作废冲销
--   1) 入库单作废按「入库作废回滚」（类型 13）反向冲销，需要 wmsInbound:cancel 动作码
--   2) 出库单作废扩展到已出库，按「出库作废回滚」（类型 14）反向冲回，复用已有 wmsOutbound:cancel
--   3) 刷新 wms_inventory_log.change_type 列注释，去掉类型 14 的“预留”字样
-- 脚本幂等：菜单按 menu_code 定位，重复执行只刷新字段与授权
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检：仓储目录与入库单菜单必须已由一期脚本写入
-- ------------------------------------------------------------
SET @wms_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'wms' AND `deleted` = 0 LIMIT 1);
SET @wms_inbound_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'wms_inbound' AND `deleted` = 0 LIMIT 1);

SELECT IF(@wms_dir_id IS NULL,
          'SKIP：缺少 deleted=0 的仓储目录，请重新导入 supply_chain.sql',
          CONCAT('OK：仓储目录 menu_id = ', @wms_dir_id)) AS step_0_wms_dir_check;
SELECT IF(@wms_inbound_id IS NULL,
          'SKIP：缺少入库单菜单，请重新导入 supply_chain.sql',
          CONCAT('OK：入库单 menu_id = ', @wms_inbound_id)) AS step_0_inbound_check;

-- ------------------------------------------------------------
-- 1) 入库单作废动作码
--    uk_menu_code 会挡住逻辑删除后的重建，先把 deleted 置回再插
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'wms_inbound_cancel' AND deleted = 1;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_inbound_id, '作废入库单', 'wms_inbound_cancel', 'button', NULL, NULL, NULL, NULL, 'wmsInbound:cancel',
       1, '1', '0', '入库单-作废已入库单据并按合格数反向冲销', NOW(), NOW(), 0
FROM DUAL WHERE @wms_inbound_id IS NOT NULL;

-- 已存在时刷新到与前端一致，并重新挂回入库单菜单
UPDATE `sys_menu`
SET parent_id = IFNULL(@wms_inbound_id, parent_id), menu_name = '作废入库单', menu_type = 'button',
    permission = 'wmsInbound:cancel', visible = '1', status = '0',
    remark = '入库单-作废已入库单据并按合格数反向冲销', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_inbound_cancel' AND @wms_inbound_id IS NOT NULL;

-- 出库单作废的说明同步为覆盖已出库单据，权限码不变
UPDATE `sys_menu`
SET remark = '出库单-作废待审核或已出库单据（已出库反向冲回）', update_time = NOW()
WHERE `menu_code` = 'wms_outbound_cancel' AND deleted = 0;

-- ------------------------------------------------------------
-- 2) 授权：超级管理员与采购运营，附带仓储目录与入库单菜单
-- ------------------------------------------------------------
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('wms', 'wms_inbound', 'wms_inbound_cancel')
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 3) 流水变动类型注释：类型 14 已实际写入
--    列不存在时（未执行一期脚本）跳过，避免整段脚本中断
-- ------------------------------------------------------------
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
            'SELECT ''SKIP：缺少 wms_inventory_log.change_type，请重新导入 supply_chain.sql'' AS step_3_comment',
            CONCAT('ALTER TABLE `wms_inventory_log` MODIFY COLUMN `change_type` varchar(32) ',
                   'CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '''' ',
                   'COMMENT ''变动类型: 1-采购入库 2-期初入库 3-盘盈入库 4-调拨入库 5-其他入库 6-退货入库 ',
                   '7-报损出库 8-盘亏出库 9-调拨出库 10-退供出库 11-领用出库 12-其他出库 13-入库作废回滚 14-出库作废回滚'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'wms_inventory_log'
    AND COLUMN_NAME = 'change_type');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 4) 落库结果自检：应看到 仓储目录 / 入库单 / 作废入库单 / 作废出库单 四行
-- ------------------------------------------------------------
SELECT m.menu_code, m.id AS menu_id, m.parent_id, m.menu_type, m.permission,
       (SELECT GROUP_CONCAT(r.id ORDER BY r.id) FROM `sys_role_menu` rm
         JOIN `sys_role` r ON r.id = rm.role_id WHERE rm.menu_id = m.id) AS granted_roles
FROM `sys_menu` m
WHERE m.deleted = 0
  AND m.menu_code IN ('wms', 'wms_inbound', 'wms_inbound_cancel', 'wms_outbound_cancel')
ORDER BY m.menu_type DESC, m.sort_order;

SELECT '入库单作废按钮' AS item,
       (SELECT COUNT(*) FROM `sys_menu`
        WHERE deleted = 0 AND menu_code = 'wms_inbound_cancel' AND permission = 'wmsInbound:cancel') AS cnt,
       IF((SELECT COUNT(*) FROM `sys_menu`
           WHERE deleted = 0 AND menu_code = 'wms_inbound_cancel' AND permission = 'wmsInbound:cancel') = 1,
          'OK', '重跑第 1 节') AS status;
-- ============================================================
-- 七期：库存成本落账
--   1) wms_inventory_log 补 unit_cost / cost_amount，逐笔记录成本快照
--   2) 回填 wms_inventory.unit_cost（只补当前为 0 的行），按历史有效入库明细加权平均
--   3) 新增「库存成本」菜单 wms_cost 与 wmsCost:view 动作码
-- 脚本幂等：列按 information_schema 判断后动态 DDL，菜单按 menu_code 定位，不写死 sys_menu ID
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检：仓储目录、库存表、流水表必须已由一期脚本写入
-- ------------------------------------------------------------
SET @wms_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'wms' AND `deleted` = 0 LIMIT 1);
SET @has_log_table = (SELECT COUNT(*) FROM information_schema.TABLES
                       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log');

SELECT IF(@wms_dir_id IS NULL,
          'SKIP：缺少 deleted=0 的仓储目录，请重新导入 supply_chain.sql',
          CONCAT('OK：仓储目录 menu_id = ', @wms_dir_id)) AS step_0_wms_dir_check;
SELECT IF(@has_log_table = 0,
          'SKIP：缺少 wms_inventory_log，请重新导入 supply_chain.sql',
          'OK：wms_inventory_log 已存在') AS step_0_log_table_check;

-- ------------------------------------------------------------
-- 1) 流水成本列：单价保留 4 位与库存均价一致，金额保留 2 位带符号
--    表已存在时才发 ALTER，避免未跑一期脚本时整段中断
-- ------------------------------------------------------------
SET @ddl = IF(@has_log_table = 0,
  'SELECT ''SKIP：wms_inventory_log 不存在，跳过 unit_cost'' AS step_1_unit_cost',
  IF((SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
         AND COLUMN_NAME = 'unit_cost') = 0,
     'ALTER TABLE `wms_inventory_log` ADD COLUMN `unit_cost` decimal(10, 4) NOT NULL DEFAULT 0.0000 '
       'COMMENT ''成本单价：入库取入账后的移动加权均价，出库取出库前均价'' AFTER `after_qty`',
     'SELECT ''SKIP：wms_inventory_log.unit_cost 已存在'' AS step_1_unit_cost'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF(@has_log_table = 0,
  'SELECT ''SKIP：wms_inventory_log 不存在，跳过 cost_amount'' AS step_1_cost_amount',
  IF((SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
         AND COLUMN_NAME = 'cost_amount') = 0,
     'ALTER TABLE `wms_inventory_log` ADD COLUMN `cost_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 '
       'COMMENT ''成本金额 = 变动数量 × 成本单价，入库为正、出库为负'' AFTER `unit_cost`',
     'SELECT ''SKIP：wms_inventory_log.cost_amount 已存在'' AS step_1_cost_amount'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 一期建列时注释写的是「本期不落账」，这里同步成实际含义
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
            'SELECT ''SKIP：缺少 wms_inventory.unit_cost，请重新导入 supply_chain.sql'' AS step_1_comment',
            'ALTER TABLE `wms_inventory` MODIFY COLUMN `unit_cost` decimal(10, 4) NOT NULL DEFAULT 0.0000 '
              'COMMENT ''库存单位成本（移动加权平均）：入库按本次单价加权更新，出库按当前均价记账、均价不变''')
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE()
    AND TABLE_NAME = 'wms_inventory'
    AND COLUMN_NAME = 'unit_cost');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2) 回填库存均价：只处理 unit_cost 仍为 0 且有已入库单据的库存行
--    单价优先取入库明细的采购单价，缺失时回落到商品参考进价；
--    两侧都无价格的明细不参与加权，避免把均价摊薄成 0
-- ------------------------------------------------------------
SET @ddl = IF(
  (SELECT COUNT(*) FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME IN ('wms_inventory', 'wms_inbound_item', 'wms_inbound_order')) = 3,
  CONCAT(
    'UPDATE `wms_inventory` inv ',
    'JOIN ( ',
    'SELECT o.warehouse_id, i.product_id, ',
    'SUM(i.qualified_qty * COALESCE(NULLIF(i.unit_price, 0), p.reference_price, 0)) AS cost_amount, ',
    'SUM(CASE WHEN COALESCE(NULLIF(i.unit_price, 0), p.reference_price, 0) > 0 ',
    'THEN i.qualified_qty ELSE 0 END) AS cost_qty ',
    'FROM `wms_inbound_item` i ',
    'JOIN `wms_inbound_order` o ON o.id = i.inbound_id AND o.deleted = 0 AND o.status = ''2'' ',
    'LEFT JOIN `product` p ON p.id = i.product_id AND p.deleted = 0 ',
    'WHERE i.deleted = 0 AND i.qualified_qty > 0 ',
    'GROUP BY o.warehouse_id, i.product_id ',
    ') t ON t.warehouse_id = inv.warehouse_id AND t.product_id = inv.product_id ',
    'SET inv.unit_cost = ROUND(t.cost_amount / t.cost_qty, 4) ',
    'WHERE inv.deleted = 0 AND inv.unit_cost = 0 AND t.cost_qty > 0 AND t.cost_amount > 0'),
  'SELECT ''SKIP：缺少库存或入库明细表，请重新导入 supply_chain.sql'' AS step_2_backfill');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) 菜单与授权：库存成本是纯查询页，只到菜单级动作码
--    uk_menu_code 会挡住逻辑删除后的重建，先把 deleted 置回再插
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'wms_cost' AND deleted = 1;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_dir_id, '库存成本', 'wms_cost', 'menu', NULL, 'Coin', '/wms/cost', 'wms/cost/index', 'wmsCost:view',
       7, '0', '0', '门店库存成本、报损与盘盈亏成本', NOW(), NOW(), 0
FROM DUAL WHERE @wms_dir_id IS NOT NULL;

-- 已存在时刷新到与前端一致，并重新挂回仓储目录
UPDATE `sys_menu`
SET parent_id = IFNULL(@wms_dir_id, parent_id), menu_name = '库存成本', menu_type = 'menu', icon = 'Coin',
    path = '/wms/cost', component = 'wms/cost/index', permission = 'wmsCost:view', sort_order = 7,
    visible = '0', status = '0', remark = '门店库存成本、报损与盘盈亏成本',
    deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_cost' AND @wms_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('wms', 'wms_cost')
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 4) 落库结果自检
-- ------------------------------------------------------------
SELECT '流水成本列数（应为 2）' AS item,
       (SELECT COUNT(*) FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
           AND COLUMN_NAME IN ('unit_cost', 'cost_amount')) AS cnt,
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
              AND COLUMN_NAME IN ('unit_cost', 'cost_amount')) = 2,
          'OK', '重跑第 1 节') AS status
UNION ALL
SELECT '已回填成本的库存行',
       (SELECT COUNT(*) FROM `wms_inventory` WHERE deleted = 0 AND unit_cost > 0),
       '仅供核对；历史出库未按均价扣减，回填值按入库加权'
UNION ALL
SELECT '库存成本菜单行数（应为 1）',
       (SELECT COUNT(*) FROM `sys_menu`
         WHERE deleted = 0 AND menu_code = 'wms_cost' AND permission = 'wmsCost:view'),
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE deleted = 0 AND menu_code = 'wms_cost' AND permission = 'wmsCost:view') = 1,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '角色 1/2 的仓储与成本菜单授权行数（应为 4）',
       (SELECT COUNT(*) FROM `sys_role_menu` rm
         JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
         WHERE rm.role_id IN (1, 2) AND m.`menu_code` IN ('wms', 'wms_cost')),
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
            WHERE rm.role_id IN (1, 2) AND m.`menu_code` IN ('wms', 'wms_cost')) = 4,
          'OK', '重跑第 3 节授权段');

-- 5) 报表聚合冒烟：用与 Mapper 相同的 CASE/IFNULL 聚合跑一遍，验证列与语法可执行
SET @smoke = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
      AND COLUMN_NAME IN ('unit_cost', 'cost_amount')) = 2,
  'SELECT ''报表聚合行数'' AS item, COUNT(*) AS cnt, ''OK'' AS status FROM (SELECT store_id, product_id, IFNULL(SUM(CASE WHEN change_qty > 0 THEN cost_amount ELSE 0 END), 0) AS inbound_cost, IFNULL(SUM(CASE WHEN change_qty < 0 THEN -cost_amount ELSE 0 END), 0) AS outbound_cost FROM `wms_inventory_log` WHERE deleted = 0 GROUP BY store_id, product_id) t',
  'SELECT ''报表聚合行数'' AS item, 0 AS cnt, ''跳过：成本列缺失'' AS status');
PREPARE stmt FROM @smoke; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 菜单落库结果：应看到 仓储目录 + 库存成本 两行，granted_roles 至少含 1 与 2
SELECT m.menu_code, m.id AS menu_id, m.parent_id, m.menu_type, m.permission,
       (SELECT GROUP_CONCAT(r.id ORDER BY r.id) FROM `sys_role_menu` rm
         JOIN `sys_role` r ON r.id = rm.role_id WHERE rm.menu_id = m.id) AS granted_roles
FROM `sys_menu` m
WHERE m.deleted = 0
  AND m.menu_code IN ('wms', 'wms_cost')
ORDER BY m.menu_type DESC, m.sort_order;
-- ============================================================
-- 八期：销售单据与销售出库成本快照
--   1) 4 张销售表：销售单 / 销售明细 / 销售退货单 / 销售退货明细
--   2) 库存流水变动类型补充 15-销售出库、16-销售退货入库（只改列注释，不加列）
--   3) 新增「销售管理」一级目录，销售单与销售退货两个页面及动作码
-- 脚本幂等：建表 IF NOT EXISTS，菜单按 menu_code 定位，不写死 sys_menu ID
--
-- 约定：
--   - 销售单提交即生效：同一事务里逐条扣减门店仓库存并写类型 15 流水，
--     出库时点的移动加权均价落到销售明细 cost_unit / cost_amount，作为毛利成本快照。
--   - 毛利按销售业务时间 sale_time 归期；流水 operate_time 取实际执行时间，
--     外部导入补记时两者可能跨期，差异即「跨期补记」，不强行回填流水时间。
--   - 门店端与总部都可手工登记，source_type 分别为 store / manual；外部系统本期不对接，
--     导入入口按 Excel 批量落库，外部单号仍作为幂等键保留。
--   - 退货写类型 16 入库流水，库存侧按当时均价入账；毛利侧冲减原销售明细成本。
--   - 作废只写类型 14 回滚并改单据状态，毛利报表按有效单据取数。
--   - 不造演示数据：销售必须经库存唯一写入口才能保证「库存行数量 = 流水累计」，
--     种子直接插销售单会破坏该不变量，演示单据请在界面上真跑。
--   - 本脚本与八期前端页面同批执行；页面未落地前单独跑菜单段会出现点开 404 的入口。
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检：七期成本列、门店仓、角色先确认，缺项时后面的段会被跳过
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '七期成本列 wms_inventory_log.unit_cost / cost_amount' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
                  AND COLUMN_NAME IN ('unit_cost', 'cost_amount')) = 2,
              'OK', 'MISSING：请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '门店仓 wms_warehouse 与库存表 wms_inventory',
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('wms_warehouse', 'wms_inventory')) = 2,
              'OK', 'MISSING：请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
              'OK', 'MISSING：第 3 节的角色授权不会生效')
    UNION ALL
    SELECT 4, '销售目录是否被逻辑删除（menu_code = sales）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 1 AND menu_code = 'sales'),
              'EXISTS：uk_menu_code 会吞掉重建，第 3 节已就地复活', '无')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构
--    金额 2 位、单价 4 位、数量 2 位，与库存和成本落账精度一致
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `sale_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '销售单ID',
  `sale_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '销售单号，前缀 SO',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `warehouse_id` bigint NOT NULL COMMENT '出库门店仓ID（由门店带出，冗余便于流水回查）',
  `sale_time` datetime NOT NULL COMMENT '销售业务时间，毛利按此归期',
  `source_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'manual' COMMENT '来源：manual-总部代登记 store-门店登记 import-外部导入',
  `external_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '外部单号，导入幂等键；手工登记为空',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '状态：0-生效 1-已作废',
  `total_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '销售数量合计（商品单位不统一，仅作账面登记）',
  `gross_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '销售金额（折前）',
  `discount_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '折扣合计',
  `net_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '净销售额 = 折前金额 − 折扣',
  `total_cost_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '销售成本合计（出库时点移动加权均价快照）',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '登记人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '登记人名称',
  `void_time` datetime NULL DEFAULT NULL COMMENT '作废时间',
  `void_id` bigint NULL DEFAULT NULL COMMENT '作废人ID',
  `void_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '作废人名称',
  `void_reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '作废原因',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_sale_no`(`sale_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  UNIQUE INDEX `uk_sale_external`(`store_id` ASC, `external_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `sale_time` ASC) USING BTREE,
  INDEX `idx_status_time`(`status` ASC, `sale_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '销售单表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `sale_order_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '销售明细ID',
  `order_id` bigint NOT NULL COMMENT '销售单ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码快照',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称快照',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格快照',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位快照',
  `qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '销售数量',
  `sale_price` decimal(12, 4) NOT NULL DEFAULT 0.0000 COMMENT '成交单价（含折前）',
  `gross_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '折前金额 = 数量 × 成交单价',
  `discount_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '行折扣（整单折扣按比例分摊后落行）',
  `net_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '行净销售额',
  `cost_unit` decimal(10, 4) NOT NULL DEFAULT 0.0000 COMMENT '销售成本单价：出库前移动加权均价快照',
  `cost_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '销售成本金额 = 数量 × 成本单价',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_order`(`order_id` ASC) USING BTREE,
  INDEX `idx_product`(`product_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '销售单明细表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `sale_return_order` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '销售退货单ID',
  `return_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '退货单号，前缀 SR',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `sale_order_id` bigint NOT NULL COMMENT '原销售单ID',
  `return_time` datetime NOT NULL COMMENT '退货业务时间，毛利按此归期',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '状态：0-生效 1-已作废',
  `total_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '退货数量合计',
  `refund_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '退款金额（按原行净额单价）',
  `total_cost_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '退货成本合计（取原销售明细成本）',
  `reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '退货原因',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '登记人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '登记人名称',
  `void_time` datetime NULL DEFAULT NULL COMMENT '作废时间',
  `void_id` bigint NULL DEFAULT NULL COMMENT '作废人ID',
  `void_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '作废人名称',
  `void_reason` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '作废原因',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_return_no`(`return_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  INDEX `idx_sale_order`(`sale_order_id` ASC) USING BTREE,
  INDEX `idx_store_time`(`store_id` ASC, `deleted` ASC, `return_time` ASC) USING BTREE,
  INDEX `idx_status_time`(`status` ASC, `return_time` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '销售退货单表' ROW_FORMAT = DYNAMIC;

CREATE TABLE IF NOT EXISTS `sale_return_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '销售退货明细ID',
  `return_order_id` bigint NOT NULL COMMENT '退货单ID',
  `sale_item_id` bigint NOT NULL COMMENT '原销售明细ID（累计退量校验与成本冲减依据）',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `product_code` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品编码快照',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称快照',
  `specification` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '规格快照',
  `unit` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '单位快照',
  `qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT '退货数量',
  `refund_price` decimal(12, 4) NOT NULL DEFAULT 0.0000 COMMENT '退款单价，取原销售明细净额单价',
  `refund_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '退款金额',
  `cost_unit` decimal(10, 4) NOT NULL DEFAULT 0.0000 COMMENT '冲减成本单价，取原销售明细成本单价',
  `cost_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '冲减成本金额',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_return_order`(`return_order_id` ASC) USING BTREE,
  INDEX `idx_sale_item`(`sale_item_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '销售退货明细表' ROW_FORMAT = DYNAMIC;

-- ------------------------------------------------------------
-- 2) 流水类型注释：补 15 / 16，方向按流水符号判，报表聚合不用改
-- ------------------------------------------------------------
SET @ddl = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
      AND COLUMN_NAME = 'change_type') = 1,
  'ALTER TABLE `wms_inventory_log` MODIFY COLUMN `change_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '''' '
    'COMMENT ''变动类型: 1-采购入库 2-期初入库 3-盘盈入库 4-调拨入库 5-其他入库 6-退货入库 7-报损出库 8-盘亏出库 9-调拨出库 10-退供出库 11-领用出库 12-其他出库 13-入库作废回滚 14-出库作废回滚 15-销售出库 16-销售退货入库''',
  'SELECT ''SKIP：缺少 wms_inventory_log.change_type'' AS step_2_comment');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) 菜单与授权：销售管理目录（一级）+ 销售单 / 销售退货 + 动作码
--    一级菜单顺延：采购 1、销售 2、基础 3、报表 4、仓储 5、系统 6
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'sales' AND deleted = 1;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT 0, '销售管理', 'sales', 'directory', NULL, 'ShoppingCart', '/sales', '', NULL, 2, '0', '0',
       '门店销售单、销售退货与毛利分析', NOW(), NOW(), 0;

UPDATE `sys_menu`
SET parent_id = 0, menu_name = '销售管理', menu_type = 'directory', icon = 'ShoppingCart', path = '/sales',
    component = '', permission = NULL, sort_order = 2, visible = '0', status = '0',
    remark = '门店销售单、销售退货与毛利分析', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'sales';

-- 原有目录整体后移一位，销售紧跟采购
UPDATE `sys_menu` SET sort_order = 3, update_time = NOW() WHERE `menu_code` = 'basic' AND deleted = 0;
UPDATE `sys_menu` SET sort_order = 4, update_time = NOW() WHERE `menu_code` = 'report' AND deleted = 0;
UPDATE `sys_menu` SET sort_order = 5, update_time = NOW() WHERE `menu_code` = 'wms' AND deleted = 0;
UPDATE `sys_menu` SET sort_order = 6, update_time = NOW() WHERE `menu_code` = 'system' AND deleted = 0;

SET @sales_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'sales' AND `deleted` = 0 LIMIT 1);
SELECT IF(@sales_dir_id IS NULL,
          'SKIP：销售目录未写入，检查 uk_menu_code 冲突',
          CONCAT('OK：销售目录 menu_id = ', @sales_dir_id)) AS step_3_dir_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sales_dir_id, '销售单', 'sale_order', 'menu', NULL, 'SoldOut', '/sales/order', 'sales/order/index', 'saleOrder:view',
       1, '0', '0', '门店销售登记、导入与作废', NOW(), NOW(), 0
FROM DUAL WHERE @sales_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sales_dir_id, '销售退货', 'sale_return', 'menu', NULL, 'RefreshLeft', '/sales/return', 'sales/return/index', 'saleReturn:view',
       2, '0', '0', '按原销售明细退货并冲减毛利', NOW(), NOW(), 0
FROM DUAL WHERE @sales_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sales_dir_id, '毛利分析', 'sale_report', 'menu', NULL, 'TrendCharts', '/sales/report', 'sales/report/index', 'saleReport:view',
       3, '0', '0', '按门店与商品汇总销售额、成本与毛利', NOW(), NOW(), 0
FROM DUAL WHERE @sales_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = IFNULL(@sales_dir_id, parent_id), menu_name = '销售单', icon = 'SoldOut', path = '/sales/order',
    component = 'sales/order/index', permission = 'saleOrder:view', sort_order = 1, visible = '0', status = '0',
    remark = '门店销售登记、导入与作废', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'sale_order' AND @sales_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = IFNULL(@sales_dir_id, parent_id), menu_name = '销售退货', icon = 'RefreshLeft', path = '/sales/return',
    component = 'sales/return/index', permission = 'saleReturn:view', sort_order = 2, visible = '0', status = '0',
    remark = '按原销售明细退货并冲减毛利', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'sale_return' AND @sales_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = IFNULL(@sales_dir_id, parent_id), menu_name = '毛利分析', icon = 'TrendCharts', path = '/sales/report',
    component = 'sales/report/index', permission = 'saleReport:view', sort_order = 3, visible = '0', status = '0',
    remark = '按门店与商品汇总销售额、成本与毛利', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'sale_report' AND @sales_dir_id IS NOT NULL;

UPDATE `sys_menu` SET deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('sale_order_create', 'sale_order_import', 'sale_order_cancel',
                      'sale_return_create', 'sale_return_cancel') AND deleted = 1;

SET @sale_order_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'sale_order' AND `deleted` = 0 LIMIT 1);
SET @sale_return_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'sale_return' AND `deleted` = 0 LIMIT 1);

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sale_order_id, '登记销售单', 'sale_order_create', 'button', NULL, NULL, NULL, NULL, 'saleOrder:create',
       1, '1', '0', '销售单-手工登记并扣减库存', NOW(), NOW(), 0
FROM DUAL WHERE @sale_order_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sale_order_id, '导入销售单', 'sale_order_import', 'button', NULL, NULL, NULL, NULL, 'saleOrder:import',
       2, '1', '0', '销售单-外部销售数据批量导入', NOW(), NOW(), 0
FROM DUAL WHERE @sale_order_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sale_order_id, '作废销售单', 'sale_order_cancel', 'button', NULL, NULL, NULL, NULL, 'saleOrder:cancel',
       3, '1', '0', '销售单-作废并回滚库存（仅限当期或次日）', NOW(), NOW(), 0
FROM DUAL WHERE @sale_order_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sale_return_id, '登记销售退货', 'sale_return_create', 'button', NULL, NULL, NULL, NULL, 'saleReturn:create',
       1, '1', '0', '销售退货-按原销售明细登记退货', NOW(), NOW(), 0
FROM DUAL WHERE @sale_return_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @sale_return_id, '作废销售退货', 'sale_return_cancel', 'button', NULL, NULL, NULL, NULL, 'saleReturn:cancel',
       2, '1', '0', '销售退货-作废并回滚入库', NOW(), NOW(), 0
FROM DUAL WHERE @sale_return_id IS NOT NULL;

-- 只补超级管理员与采购运营，门店/供应商角色不进入管理端销售页
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
    AND m.`menu_code` IN ('sales', 'sale_order', 'sale_order_create', 'sale_order_import', 'sale_order_cancel',
                          'sale_return', 'sale_return_create', 'sale_return_cancel', 'sale_report')
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 4) 落库结果自检
-- ------------------------------------------------------------
SELECT '销售表数量（应为 4）' AS item,
       (SELECT COUNT(*) FROM information_schema.TABLES
         WHERE TABLE_SCHEMA = DATABASE()
           AND TABLE_NAME IN ('sale_order', 'sale_order_item', 'sale_return_order', 'sale_return_item')) AS cnt,
       IF((SELECT COUNT(*) FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = DATABASE()
              AND TABLE_NAME IN ('sale_order', 'sale_order_item', 'sale_return_order', 'sale_return_item')) = 4,
          'OK', '重跑第 1 节') AS status
UNION ALL
SELECT '流水类型注释含 15/16',
       (SELECT COUNT(*) FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
           AND COLUMN_NAME = 'change_type'
           AND COLUMN_COMMENT LIKE '%15-销售出库%' AND COLUMN_COMMENT LIKE '%16-销售退货入库%'),
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
              AND COLUMN_NAME = 'change_type'
              AND COLUMN_COMMENT LIKE '%15-销售出库%' AND COLUMN_COMMENT LIKE '%16-销售退货入库%') = 1,
          'OK', '重跑第 2 节')
UNION ALL
SELECT '销售菜单行数（应为 9）',
       (SELECT COUNT(*) FROM `sys_menu`
         WHERE deleted = 0 AND `menu_code` IN ('sales', 'sale_order', 'sale_order_create', 'sale_order_import',
                                               'sale_order_cancel', 'sale_return', 'sale_return_create', 'sale_return_cancel',
                                               'sale_report')),
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE deleted = 0 AND `menu_code` IN ('sales', 'sale_order', 'sale_order_create', 'sale_order_import',
                                                  'sale_order_cancel', 'sale_return', 'sale_return_create', 'sale_return_cancel',
                                                  'sale_report')) = 9,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '角色 1/2 的销售菜单授权行数（应为 18）',
       (SELECT COUNT(*) FROM `sys_role_menu` rm
         JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
         WHERE rm.role_id IN (1, 2)
           AND m.`menu_code` IN ('sales', 'sale_order', 'sale_order_create', 'sale_order_import', 'sale_order_cancel',
                                 'sale_return', 'sale_return_create', 'sale_return_cancel', 'sale_report')),
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
            WHERE rm.role_id IN (1, 2)
              AND m.`menu_code` IN ('sales', 'sale_order', 'sale_order_create', 'sale_order_import', 'sale_order_cancel',
                                    'sale_return', 'sale_return_create', 'sale_return_cancel', 'sale_report')) = 18,
          'OK', '重跑第 3 节授权段')
UNION ALL
SELECT '一级菜单排序（采购/销售/基础/报表/仓储/系统）',
       (SELECT GROUP_CONCAT(CONCAT(`menu_code`, '=', `sort_order`) ORDER BY `sort_order`)
          FROM `sys_menu`
         WHERE deleted = 0 AND `menu_code` IN ('purchase', 'sales', 'basic', 'report', 'wms', 'system')),
       '仅供核对，顺序应为 purchase=1 sales=2 basic=3 report=4 wms=5 system=6';

-- 菜单落库结果：应看到 销售目录 + 3 个页面 + 5 个按钮，granted_roles 至少含 1 与 2
SELECT m.menu_code, m.id AS menu_id, m.parent_id, m.menu_type, m.permission,
       (SELECT GROUP_CONCAT(r.id ORDER BY r.id) FROM `sys_role_menu` rm
         JOIN `sys_role` r ON r.id = rm.role_id WHERE rm.menu_id = m.id) AS granted_roles
FROM `sys_menu` m
WHERE m.deleted = 0
  AND m.menu_code IN ('sales', 'sale_order', 'sale_order_create', 'sale_order_import', 'sale_order_cancel',
                      'sale_return', 'sale_return_create', 'sale_return_cancel', 'sale_report')
ORDER BY m.menu_type DESC, m.sort_order;
-- ============================================================
-- 履约异常解除后恢复履约阶段
--   1) purchase_order 增加 pre_abnormal_status：首次上报异常时记录订单所处阶段，
--      异常全部解除后回到该阶段，避免未发货订单被误算成「部分收货(7)」
-- 脚本幂等：列按 information_schema 判断后动态 DDL
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检：采购单表必须已由基线脚本创建
-- ------------------------------------------------------------
SET @has_order_table = (SELECT COUNT(*) FROM information_schema.TABLES
                        WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order');
SELECT IF(@has_order_table = 0,
          'SKIP：缺少 purchase_order，请先执行 supply_chain.sql',
          'OK：purchase_order 已存在') AS step_0_order_table_check;

-- ------------------------------------------------------------
-- 1) 异常前阶段列：只记录未进入收货环节的阶段（0-待配送 ~ 4-门店待收货），
--    异常全部解除后由状态推进器回写到该列并清空
-- ------------------------------------------------------------
SET @ddl = IF(@has_order_table = 0,
  'SELECT ''SKIP：purchase_order 不存在，跳过 pre_abnormal_status'' AS step_1_pre_abnormal_status',
  IF((SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
         AND COLUMN_NAME = 'pre_abnormal_status') = 0,
     'ALTER TABLE `purchase_order` ADD COLUMN `pre_abnormal_status` varchar(32) NULL '
       'COMMENT ''异常前履约阶段，异常全部解除后回到该阶段'' AFTER `status`',
     'SELECT ''SKIP：purchase_order.pre_abnormal_status 已存在'' AS step_1_pre_abnormal_status'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
-- ============================================================
-- 分布式锁收尾：删除 MySQL 锁表 sys_distributed_lock
--   分布式锁已全部迁移到 Redis（Redisson），代码中不再有该表的实体与 Mapper，
--   表内历史锁记录没有业务含义，可直接丢弃
-- 脚本幂等：表不存在时跳过
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检：先确认代码版本已切到 Redis 锁，再执行本脚本
-- ------------------------------------------------------------
SELECT IF(COUNT(*) = 0,
          'SKIP：sys_distributed_lock 不存在，无需处理',
          'OK：sys_distributed_lock 存在，准备删除') AS step_0_lock_table_check
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_distributed_lock';

-- ------------------------------------------------------------
-- 1) 删除锁表
-- ------------------------------------------------------------
DROP TABLE IF EXISTS `sys_distributed_lock`;

SELECT IF(COUNT(*) = 0,
          'OK：sys_distributed_lock 已删除',
          'FAIL：sys_distributed_lock 仍存在') AS step_1_drop_result
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_distributed_lock';
-- ============================================================
-- 补货建议：策略表、建议表、管理端菜单与动作码
--   1) replenishment_policy 只存计算参数，不存业务单据
--   2) replenishment_suggestion 是建议状态的唯一载体：status 0数据不足/1待处理/2已采纳/3已忽略；
--      采纳后由门店建要货单回写 request_id，撤回与驳回再退回 1，不设「已失效」状态值
--   3) 不设 replenishment:adopt：采纳动作在门店端建要货单接口，管理端没有对应写接口
--   4) 唯一键只保证同一天同店同品一行，跨日期的重复提示靠 ignored_until 冷却判断
-- 脚本幂等：建表 IF NOT EXISTS，菜单按 menu_code 定位，不写死 sys_menu 主键
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：只报状态不中断
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, 'sys_menu 与 sys_role_menu 表' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('sys_menu', 'sys_role_menu')) = 2,
              'OK', 'MISSING：先执行 supply_chain.sql 基线') AS status
    UNION ALL
    SELECT 2, 'sys_menu 的 menu_code 唯一索引（幂等种子依赖它）',
           IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_menu'
                  AND INDEX_NAME = 'uk_menu_code'),
              'OK', 'MISSING：基线库缺少 uk_menu_code 索引，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '采购管理目录（menu_code = purchase）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE menu_code = 'purchase' AND deleted = 0),
              'OK', 'MISSING：补货建议菜单没有父级，路由不会注册')
    UNION ALL
    SELECT 4, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
              'OK', 'MISSING：第 3 节的角色授权不会生效')
    UNION ALL
    SELECT 5, '销售、库存、收货与采购明细表（生成任务取数依赖）',
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('sale_order', 'sale_order_item', 'sale_return_order', 'sale_return_item',
                                     'wms_inventory', 'purchase_order', 'purchase_order_item', 'receiving_item',
                                     'receiving_record', 'purchase_order_fulfillment',
                                     'product_supplier_binding')) = 11,
              'OK', 'MISSING：请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 6, '补货建议菜单是否被逻辑删除（menu_code = replenishment）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 1 AND menu_code = 'replenishment'),
              'EXISTS：uk_menu_code 会吞掉重建，第 2 节已就地复活', '无')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `replenishment_policy` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '策略ID',
  `scope_type` tinyint NOT NULL DEFAULT 0 COMMENT '范围类型：0-全局 1-门店 2-分类 3-商品',
  `scope_id` bigint NOT NULL DEFAULT 0 COMMENT '范围ID：全局固定为 0，其余为门店/分类/商品ID',
  `lookback_days` int NOT NULL DEFAULT 28 COMMENT '销售回溯天数（按日历天摊日均）',
  `review_days` int NOT NULL DEFAULT 7 COMMENT '补货复核周期（天）',
  `service_level` decimal(5, 2) NOT NULL DEFAULT 90.00 COMMENT '目标服务水平（%）：90 取 Z=1.28，95 取 Z=1.65',
  `min_order_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '最小起订量，空表示按整件向上取整',
  `ignore_cooldown_days` int NOT NULL DEFAULT 7 COMMENT '忽略后的冷却天数，命中冷却期内不再生成',
  `enabled` tinyint NOT NULL DEFAULT 1 COMMENT '是否启用：1-启用 0-停用',
  `remark` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_policy_scope` (`scope_type` ASC, `scope_id` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '补货策略表';

CREATE TABLE IF NOT EXISTS `replenishment_suggestion` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '建议ID',
  `as_of_date` date NOT NULL COMMENT '计算基准日',
  `store_id` bigint NOT NULL COMMENT '门店ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `avg_daily_qty` decimal(10, 4) NULL DEFAULT NULL COMMENT '日均净需求',
  `daily_stddev` decimal(10, 4) NULL DEFAULT NULL COMMENT '日净需求标准差（含零销售日）',
  `lead_days` int NULL DEFAULT NULL COMMENT '供货周期（天）',
  `available_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '可用库存 = quantity - locked_qty',
  `pending_recv_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '待到货 = 采购数量 - 累计实收',
  `received_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '期间已收合格量 = Σ(实收 - 破损)，只作展示',
  `damaged_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '期间破损数量，只作损耗提示',
  `safety_qty` decimal(10, 4) NULL DEFAULT NULL COMMENT '安全库存',
  `suggested_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '建议补货量，已按最小起订量取整',
  `status` tinyint NOT NULL DEFAULT 1 COMMENT '状态：0-数据不足 1-待处理 2-已采纳 3-已忽略',
  `ignore_time` datetime NULL DEFAULT NULL COMMENT '忽略动作发生时间，仅忽略时写入',
  `ignored_until` date NULL DEFAULT NULL COMMENT '忽略冷却到期日，判定只看这一列',
  `request_id` bigint NULL DEFAULT NULL COMMENT '采纳后生成的要货单ID',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_suggestion_day` (`as_of_date` ASC, `store_id` ASC, `product_id` ASC,
      (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  -- 生成任务一次取回全部仍在冷却的行（status=3 且 ignored_until > 基准日），不带门店条件，
  -- 所以这两列要挨在一起；表按天累积，缺索引就是每天一次越来越大的全表扫
  INDEX `idx_cooldown` (`status` ASC, `ignored_until` ASC) USING BTREE,
  INDEX `idx_store_status` (`store_id` ASC, `status` ASC, `as_of_date` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '补货建议表';

-- ------------------------------------------------------------
-- 2) 菜单：采购管理 → 补货建议，以及生成/忽略/策略三个动作码
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'replenishment' AND deleted = 1;

SET @purchase_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'purchase' AND deleted = 0 LIMIT 1);
SELECT IF(@purchase_dir_id IS NULL,
          'SKIP：采购管理目录不存在，补货建议菜单未写入',
          CONCAT('OK：采购管理目录 menu_id = ', @purchase_dir_id)) AS step_2_parent_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @purchase_dir_id, '补货建议', 'replenishment', 'menu', NULL, 'Refresh', '/replenishment',
       'replenishment/index', 'replenishment:view', 5, '0', '0', '按销售与库存生成的门店补货建议', NOW(), NOW(), 0
FROM DUAL WHERE @purchase_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = IFNULL(@purchase_dir_id, parent_id), menu_name = '补货建议', menu_type = 'menu', icon = 'Refresh',
    path = '/replenishment', component = 'replenishment/index', permission = 'replenishment:view', sort_order = 5,
    visible = '0', status = '0', remark = '按销售与库存生成的门店补货建议', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'replenishment';

SET @replenishment_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'replenishment' AND deleted = 0 LIMIT 1);

-- uk_menu_code 不含 deleted：曾被逻辑删除的动作码仍占着键，INSERT IGNORE 会被吞掉，
-- 所以先就地复活并重新挂到本页，再补新增
UPDATE `sys_menu`
SET parent_id = IFNULL(@replenishment_id, parent_id), menu_type = 'button', visible = '1',
    status = '0', deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('replenishment_generate', 'replenishment_ignore', 'replenishment_policy');

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @replenishment_id, '生成建议', 'replenishment_generate', 'button', NULL, NULL, NULL, NULL,
       'replenishment:generate', 10, '1', '0', '补货建议-手动生成', NOW(), NOW(), 0
FROM DUAL WHERE @replenishment_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @replenishment_id, '忽略建议', 'replenishment_ignore', 'button', NULL, NULL, NULL, NULL,
       'replenishment:ignore', 20, '1', '0', '补货建议-忽略单行并进入冷却', NOW(), NOW(), 0
FROM DUAL WHERE @replenishment_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @replenishment_id, '维护策略', 'replenishment_policy', 'button', NULL, NULL, NULL, NULL,
       'replenishment:policy', 30, '1', '0', '补货策略-新增/编辑/启停用', NOW(), NOW(), 0
FROM DUAL WHERE @replenishment_id IS NOT NULL;

-- ------------------------------------------------------------
-- 3) 授权：超级管理员与采购运营
-- ------------------------------------------------------------
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
 AND m.`menu_code` IN ('replenishment', 'replenishment_generate', 'replenishment_ignore', 'replenishment_policy')
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 4) 全局默认策略：范围 0/0，参数与服务层缺省值一致
-- ------------------------------------------------------------
UPDATE `replenishment_policy` SET deleted = 0, update_time = NOW()
WHERE `scope_type` = 0 AND `scope_id` = 0 AND deleted = 1;

INSERT IGNORE INTO `replenishment_policy`
    (`scope_type`, `scope_id`, `lookback_days`, `review_days`, `service_level`, `min_order_qty`,
     `ignore_cooldown_days`, `enabled`, `remark`, `create_time`, `update_time`, `deleted`)
VALUES (0, 0, 28, 7, 90.00, NULL, 7, 1, '全局默认策略', NOW(), NOW(), 0);

-- ------------------------------------------------------------
-- 5) 落库结果自检
-- ------------------------------------------------------------
SELECT '补货策略表' AS item,
       IF(EXISTS(SELECT 1 FROM information_schema.TABLES
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'replenishment_policy'),
          'OK', 'MISSING：重跑第 1 节') AS status
UNION ALL
SELECT '补货建议表',
       IF(EXISTS(SELECT 1 FROM information_schema.TABLES
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'replenishment_suggestion'),
          'OK', 'MISSING：重跑第 1 节')
UNION ALL
SELECT '补货建议菜单（应为 1）',
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE `menu_code` = 'replenishment' AND deleted = 0) = 1,
          'OK', '重跑第 2 节')
UNION ALL
SELECT '动作码（应为 3）',
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE `menu_code` IN ('replenishment_generate', 'replenishment_ignore', 'replenishment_policy')
              AND deleted = 0) = 3,
          'OK', '重跑第 2 节')
UNION ALL
SELECT '菜单权限码（应为 replenishment:view）',
       IF(IFNULL((SELECT `permission` FROM `sys_menu` WHERE `menu_code` = 'replenishment'
                   AND deleted = 0 LIMIT 1), '') = 'replenishment:view',
          'OK', '重跑第 2 节')
UNION ALL
SELECT '授权角色（应为 2 个角色 × 4 个菜单 = 8 行）',
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
           WHERE m.`menu_code` IN ('replenishment', 'replenishment_generate', 'replenishment_ignore',
                                    'replenishment_policy')
             AND rm.role_id IN (1, 2)) = 8,
          'OK', '检查角色 1/2 与第 2 节菜单是否都存在')
UNION ALL
SELECT '全局默认策略（应为 1）',
       IF((SELECT COUNT(*) FROM `replenishment_policy`
            WHERE `scope_type` = 0 AND `scope_id` = 0 AND deleted = 0) = 1,
          'OK', '重跑第 4 节');
-- ============================================================
-- 总部直接采购：建单即待审核、审核后进入现有履约链、需求按量核销
--   1) purchase_order 补制单人与审核人列：基线里没有 create_by，审核若无主，
--      事后既查不到谁提的也查不到谁批的，驳回理由更没有落点
--   2) 状态新增 9-待审核 / 10-已驳回 / 11-已作废，存量单全部保持原值不回填：
--      历史单本来就是已生效的，回填反而会让它们从统计里消失
--   3) purchase_order_item.agg_item_id 是「哪张单买掉了哪条需求」的唯一依据，
--      没有它就只能在数据库里手改标记
--   4) demand_aggregate_item.purchased_quantity 用数量而不是状态位核销：
--      供应商现货不足只买一部分是常态，置成「已采购」会把剩余需求永久藏起来
--   5) inquiry_status 的 0/1/2 三值不动，purchased_quantity 达到 total_quantity 才置 2，
--      三端状态映射因此零改动
-- 脚本幂等：列按 information_schema 判断后动态 DDL，字典无唯一键用 WHERE NOT EXISTS，
--          菜单按 menu_code 定位且不写死主键
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：只报状态不中断
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, 'purchase_order 与 purchase_order_item 表' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('purchase_order', 'purchase_order_item')) = 2,
              'OK', 'MISSING：先执行 supply_chain.sql 基线') AS status
    UNION ALL
    SELECT 2, 'demand_aggregate_item 表（核销量的载体）',
           IF(EXISTS(SELECT 1 FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'demand_aggregate_item'),
              'OK', 'MISSING：先执行 supply_chain.sql 基线')
    UNION ALL
    SELECT 3, '字典分类 purchase_order_status',
           IF(EXISTS(SELECT 1 FROM sys_dict_category
                WHERE category_code = 'purchase_order_status' AND deleted = 0),
              'OK', 'MISSING：第 4 节的状态字典没有归属，管理端筛选项会是空的')
    UNION ALL
    SELECT 4, '采购履约菜单（menu_code = purchase_order）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE menu_code = 'purchase_order' AND deleted = 0),
              'OK', 'MISSING：采购履约菜单缺失，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 5, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
              'OK', 'MISSING：第 5 节的角色授权不会生效')
    UNION ALL
    SELECT 6, '已存在的直采列（重复执行时第 1 节会逐项跳过）',
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                  AND COLUMN_NAME = 'audit_id'),
              'EXISTS：脚本可重复执行', '未执行')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) purchase_order：制单人与审核人
--    自动定标生成的单 operator_* 留空，只有人工新建的单才写
-- ------------------------------------------------------------
-- pre_abnormal_status 是可选期次的列，不写 AFTER：押在它后面会让没跑那一期的库直接报错
SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                 AND COLUMN_NAME = 'operator_id') = 0,
  'ALTER TABLE `purchase_order` ADD COLUMN `operator_id` bigint NULL '
    'COMMENT ''制单人ID（人工新建的采购单才写，自动定标单为空）''',
  'SELECT ''SKIP：purchase_order.operator_id 已存在'' AS step_1_operator_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                 AND COLUMN_NAME = 'operator_name') = 0,
  'ALTER TABLE `purchase_order` ADD COLUMN `operator_name` varchar(50) NULL '
    'COMMENT ''制单人姓名'' AFTER `operator_id`',
  'SELECT ''SKIP：purchase_order.operator_name 已存在'' AS step_1_operator_name');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                 AND COLUMN_NAME = 'audit_id') = 0,
  'ALTER TABLE `purchase_order` ADD COLUMN `audit_id` bigint NULL '
    'COMMENT ''审核人ID'' AFTER `operator_name`',
  'SELECT ''SKIP：purchase_order.audit_id 已存在'' AS step_1_audit_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                 AND COLUMN_NAME = 'audit_name') = 0,
  'ALTER TABLE `purchase_order` ADD COLUMN `audit_name` varchar(50) NULL '
    'COMMENT ''审核人姓名'' AFTER `audit_id`',
  'SELECT ''SKIP：purchase_order.audit_name 已存在'' AS step_1_audit_name');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                 AND COLUMN_NAME = 'audit_time') = 0,
  'ALTER TABLE `purchase_order` ADD COLUMN `audit_time` datetime NULL '
    'COMMENT ''审核时间'' AFTER `audit_name`',
  'SELECT ''SKIP：purchase_order.audit_time 已存在'' AS step_1_audit_time');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                 AND COLUMN_NAME = 'audit_remark') = 0,
  'ALTER TABLE `purchase_order` ADD COLUMN `audit_remark` varchar(500) NULL DEFAULT '''' '
    'COMMENT ''审核意见（驳回时必填）'' AFTER `audit_time`',
  'SELECT ''SKIP：purchase_order.audit_remark 已存在'' AS step_1_audit_remark');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2) purchase_order_item.agg_item_id
--    待审核期间就要落，否则驳回后无据可退、汇总页也说不出被谁买走
-- ------------------------------------------------------------
SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item'
                 AND COLUMN_NAME = 'agg_item_id') = 0,
  'ALTER TABLE `purchase_order_item` ADD COLUMN `agg_item_id` bigint NULL '
    'COMMENT ''核销的需求汇总明细ID（直接采购来自要货汇总时落，自由新建为空）'' AFTER `quote_item_id`',
  'SELECT ''SKIP：purchase_order_item.agg_item_id 已存在'' AS step_2_agg_item_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = IF((SELECT COUNT(*) FROM information_schema.STATISTICS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item'
                 AND INDEX_NAME = 'idx_agg_item') = 0,
  'ALTER TABLE `purchase_order_item` ADD INDEX `idx_agg_item`(`agg_item_id` ASC) USING BTREE',
  'SELECT ''SKIP：purchase_order_item.idx_agg_item 已存在'' AS step_2_idx_agg_item');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) demand_aggregate_item.purchased_quantity
--    DEFAULT 0 而不是 NULL：占用量要直接参与减法，NULL 会让整行需求凭空消失
-- ------------------------------------------------------------
SET @ddl = IF((SELECT COUNT(*) FROM information_schema.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'demand_aggregate_item'
                 AND COLUMN_NAME = 'purchased_quantity') = 0,
  'ALTER TABLE `demand_aggregate_item` ADD COLUMN `purchased_quantity` decimal(10, 2) NOT NULL DEFAULT 0.00 '
    'COMMENT ''已占用数量（含待审核采购单），剩余需求 = total_quantity - 本列'' AFTER `total_quantity`',
  'SELECT ''SKIP：demand_aggregate_item.purchased_quantity 已存在'' AS step_3_purchased_quantity');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 4) 状态字典：9-待审核 10-已驳回 11-已作废
--    sys_dict_item 没有唯一键（只有主键与普通索引），只能按 category + value 判重
-- ------------------------------------------------------------
SET @po_status_dict = (SELECT `id` FROM `sys_dict_category`
                       WHERE `category_code` = 'purchase_order_status' AND `deleted` = 0 LIMIT 1);
SELECT IF(@po_status_dict IS NULL,
          'SKIP：purchase_order_status 字典分类不存在，状态选项未写入',
          CONCAT('OK：purchase_order_status category_id = ', @po_status_dict)) AS step_4_dict_check;

INSERT INTO `sys_dict_item`
    (`category_id`, `item_label`, `item_value`, `item_code`, `sort_order`, `status`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT @po_status_dict, '待审核', '9', '9', 10, '0', '总部直接采购新建后、审核前的状态', NOW(), NOW(), 0
FROM DUAL WHERE @po_status_dict IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `sys_dict_item`
                   WHERE `category_id` = @po_status_dict AND `item_value` = '9');

INSERT INTO `sys_dict_item`
    (`category_id`, `item_label`, `item_value`, `item_code`, `sort_order`, `status`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT @po_status_dict, '已驳回', '10', '10', 11, '0', '审核未通过，不进入履约', NOW(), NOW(), 0
FROM DUAL WHERE @po_status_dict IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `sys_dict_item`
                   WHERE `category_id` = @po_status_dict AND `item_value` = '10');

INSERT INTO `sys_dict_item`
    (`category_id`, `item_label`, `item_value`, `item_code`, `sort_order`, `status`, `remark`,
     `create_time`, `update_time`, `deleted`)
SELECT @po_status_dict, '已作废', '11', '11', 12, '0', '审核通过后未发货前作废，需求量已释放', NOW(), NOW(), 0
FROM DUAL WHERE @po_status_dict IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `sys_dict_item`
                   WHERE `category_id` = @po_status_dict AND `item_value` = '11');

-- ------------------------------------------------------------
-- 5) 动作码：审核、作废
--    直采新建复用已有的 purchase_order_create：库里它就是一张采购单，
--    现在没有「只给询价不给直采」的分权诉求，多一个码只是多一条要维护的种子
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` IN ('purchase_order_audit', 'purchase_order_void') AND deleted = 1;

SET @p_purchase_order = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'purchase_order' AND deleted = 0 LIMIT 1);
SELECT IF(@p_purchase_order IS NULL,
          'SKIP：采购履约菜单不存在，审核与作废按钮未写入',
          CONCAT('OK：采购履约 menu_id = ', @p_purchase_order)) AS step_5_parent_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @p_purchase_order, '审核采购单', 'purchase_order_audit', 'button', NULL, NULL, NULL, NULL,
       'purchaseOrder:audit', 3, '1', '0', '采购履约-审核通过/驳回', NOW(), NOW(), 0
FROM DUAL WHERE @p_purchase_order IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @p_purchase_order, '作废采购单', 'purchase_order_void', 'button', NULL, NULL, NULL, NULL,
       'purchaseOrder:void', 4, '1', '0', '采购履约-未发货前作废并释放需求占用', NOW(), NOW(), 0
FROM DUAL WHERE @p_purchase_order IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = IFNULL(@p_purchase_order, parent_id), menu_type = 'button', visible = '1',
    status = '0', deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('purchase_order_audit', 'purchase_order_void');

SET @audit_menu_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'purchase_order_audit' AND deleted = 0 LIMIT 1);
SET @void_menu_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'purchase_order_void' AND deleted = 0 LIMIT 1);

INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, @audit_menu_id FROM `sys_role` r
WHERE r.id IN (1, 2) AND r.deleted = 0 AND @audit_menu_id IS NOT NULL;

INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, @void_menu_id FROM `sys_role` r
WHERE r.id IN (1, 2) AND r.deleted = 0 AND @void_menu_id IS NOT NULL;

-- ------------------------------------------------------------
-- 6) 落库结果自检
-- ------------------------------------------------------------
SELECT 'purchase_order 审核列（应为 6）' AS item,
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
              AND COLUMN_NAME IN ('operator_id', 'operator_name', 'audit_id',
                                  'audit_name', 'audit_time', 'audit_remark')) = 6,
          'OK', 'MISSING：重跑第 1 节') AS status
UNION ALL
SELECT 'purchase_order_item.agg_item_id 与索引',
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item'
              AND COLUMN_NAME = 'agg_item_id') = 1
          AND (SELECT COUNT(*) FROM information_schema.STATISTICS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item'
              AND INDEX_NAME = 'idx_agg_item') >= 1,
          'OK', 'MISSING：重跑第 2 节')
UNION ALL
SELECT 'demand_aggregate_item.purchased_quantity（应 NOT NULL 且默认 0）',
       IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'demand_aggregate_item'
              AND COLUMN_NAME = 'purchased_quantity'
              AND IS_NULLABLE = 'NO' AND COLUMN_DEFAULT = '0.00'),
          'OK', 'MISSING：重跑第 3 节')
UNION ALL
SELECT '状态字典（应为 9/10/11 三项）',
       IF((SELECT COUNT(*) FROM `sys_dict_item`
            WHERE `category_id` = @po_status_dict AND `item_value` IN ('9', '10', '11')
              AND `deleted` = 0) = 3,
          'OK', '检查第 0 节字典分类是否存在后重跑第 4 节')
UNION ALL
SELECT '动作码（应为 2）',
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE `menu_code` IN ('purchase_order_audit', 'purchase_order_void')
              AND `deleted` = 0 AND `menu_type` = 'button') = 2,
          'OK', '重跑第 5 节')
UNION ALL
SELECT '授权角色（应为 2 个角色 × 2 个动作码 = 4 行）',
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
           WHERE m.`menu_code` IN ('purchase_order_audit', 'purchase_order_void')
             AND rm.role_id IN (1, 2)) = 4,
          'OK', '检查角色 1/2 与第 5 节动作码是否都存在')
UNION ALL
SELECT '存量采购单状态未被改动（9/10/11 应为 0 行）',
       IF((SELECT COUNT(*) FROM `purchase_order` WHERE `status` IN ('9', '10', '11')) = 0,
          'OK', '异常：本脚本不写业务数据，出现新状态说明基线被污染');
-- ============================================================
-- 门店驳回提醒的已读落点：首页「要货被驳回」待办要能自己清零
--   1) purchase_request.reject_ack_time 记录门店第一次查看驳回原因的时间。
--      驳回是终态，门店在那张单上没有后续动作，没有这个落点待办就只能一直挂着；
--      把「看过」记在前端本地缓存也不行，换设备或清缓存就会重新出现
--   2) 只加列不回填：历史驳回单在门店看过之前继续留在待办里，正是期望行为
-- 脚本幂等：列按 information_schema 判断后动态 DDL
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：要货单表必须已由基线脚本创建
-- ------------------------------------------------------------
SET @has_request_table = (SELECT COUNT(*) FROM information_schema.TABLES
                          WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_request');
SELECT IF(@has_request_table = 0,
          'SKIP：缺少 purchase_request，请先执行 supply_chain.sql',
          'OK：purchase_request 已存在') AS step_0_request_table_check;

-- ------------------------------------------------------------
-- 1) 门店已读驳回提醒的时间：为空即未读，首页待办按「未读」计数
-- ------------------------------------------------------------
SET @ddl = IF(@has_request_table = 0,
  'SELECT ''SKIP：purchase_request 不存在，跳过 reject_ack_time'' AS step_1_reject_ack_time',
  IF((SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_request'
         AND COLUMN_NAME = 'reject_ack_time') = 0,
     'ALTER TABLE `purchase_request` ADD COLUMN `reject_ack_time` datetime NULL '
       'COMMENT ''门店查看驳回原因的时间，为空表示驳回提醒未读'' AFTER `status`',
     'SELECT ''SKIP：purchase_request.reject_ack_time 已存在'' AS step_1_reject_ack_time'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
-- ============================================================
-- P0 精度口径统一：单价列一律 decimal(12, 4)，金额列一律 decimal(14, 2)
--   1) 14 个单价 / 成本单价列由 10,2 或 10,4 加宽到 12,4
--   2) 16 个金额列由 12,2 或 10,2 加宽到 14,2
-- 全部只加宽、不收窄：现有值一位不动，改的只是列元数据。
-- 脚本幂等：每列先查 information_schema，列不存在或已是目标类型时输出 SKIP。
--
-- 为什么必须动单价（不是审美问题，是算不平）：
--   - purchase_order_item.unit_price 只有 2 位，ReceivingInboundSupport 把它原值当
--     成本单价写进库存流水，2 位截断值进入移动加权均价 → 销售成本 → 毛利，误差会
--     随每次入库加权进均价里，事后无法从单据还原。
--   - 报价与采购的小计按 4 位单价算出后落库，单价列本身被 MySQL 舍成 2 位，
--     「存储单价 × 数量 ≠ 已落库金额」，报表侧无法自证，对账要人肉重算。
--   - 销售侧 sale_order_item.sale_price、sale_return_item.refund_price 已经是 12,4，
--     统一到 12,4 是让全部单价列零收窄对齐；成本单价 10,4 → 12,4 同理。
--   - 数量列经全量核对已是 44 列一致 decimal(10, 2)，本脚本不动。
--
-- 执行说明：
--   - DECIMAL 精度变更在 MySQL 8 走表重建（COPY），本项目私有化低流量、表行数小，
--     单表秒级；建议在业务低峰执行，执行前留一份备份。
--   - 基线 supply_chain.sql 与各期建表脚本保持原样不改（历史迁移不重写），
--     全新库按 AGENTS.md 的顺序执行到本脚本即可得到同一口径。
--   - 第 4 节是只读证据段，不改数据：跑完看一眼不自洽行数，决定 P0-3 之后
--     是否需要单独的历史数据对齐脚本。历史单据的金额一旦改数就会破坏已出的对账，
--     所以本脚本不做任何 UPDATE。
-- ============================================================

-- ------------------------------------------------------------
-- 0) 依赖自检：缺哪张表就先补哪期，缺表时后面的列全部走 SKIP 分支
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '询价采购表 quote_item / purchase_order_item' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('quote_item', 'purchase_order_item')) = 2,
              'OK', 'MISSING：先导入基线 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '仓储四表 wms_inbound_item / wms_outbound_item / wms_stocktake_item / wms_transfer_item',
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('wms_inbound_item', 'wms_outbound_item',
                                     'wms_stocktake_item', 'wms_transfer_item')) = 4,
              'OK', 'MISSING：先执行 2026-11-18 / 19 / 21 / 23 四个仓储脚本')
    UNION ALL
    SELECT 3, '成本列 wms_inventory_log.unit_cost',
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
                        AND COLUMN_NAME = 'unit_cost'),
              'OK', 'MISSING：请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 4, '销售明细表 sale_order_item / sale_return_item',
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('sale_order_item', 'sale_return_item')) = 2,
              'OK', 'MISSING：请重新导入 supply_chain.sql')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 单价 / 成本单价 → decimal(12, 4)　14 列
-- ------------------------------------------------------------

-- 1.1 product.reference_price 参考进价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：product.reference_price 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：product.reference_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `product` MODIFY COLUMN `reference_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''参考进价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'product' AND COLUMN_NAME = 'reference_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.2 product_supplier_binding.supply_price 供货价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：product_supplier_binding.supply_price 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：product_supplier_binding.supply_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `product_supplier_binding` MODIFY COLUMN `supply_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''供货价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'product_supplier_binding' AND COLUMN_NAME = 'supply_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.3 purchase_request_item.reference_price 要货明细参考进价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：purchase_request_item.reference_price 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：purchase_request_item.reference_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `purchase_request_item` MODIFY COLUMN `reference_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''参考进价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_request_item' AND COLUMN_NAME = 'reference_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.4 quote_item.unit_price 报价单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：quote_item.unit_price 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：quote_item.unit_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `quote_item` MODIFY COLUMN `unit_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''报价单价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'quote_item' AND COLUMN_NAME = 'unit_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.5 quote_item.purchase_price 中标后核定的采购单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：quote_item.purchase_price 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：quote_item.purchase_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `quote_item` MODIFY COLUMN `purchase_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''采购单价（中标后总部核定）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'quote_item' AND COLUMN_NAME = 'purchase_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.6 purchase_order_item.unit_price 采购单价（成本链路的上游，本次缺陷的主因）
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：purchase_order_item.unit_price 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：purchase_order_item.unit_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `purchase_order_item` MODIFY COLUMN `unit_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''采购单价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item' AND COLUMN_NAME = 'unit_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.7 wms_inbound_item.unit_price 入库单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_inbound_item.unit_price 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：wms_inbound_item.unit_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `wms_inbound_item` MODIFY COLUMN `unit_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''采购单价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inbound_item' AND COLUMN_NAME = 'unit_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.8 wms_outbound_item.unit_price 出库单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_outbound_item.unit_price 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：wms_outbound_item.unit_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `wms_outbound_item` MODIFY COLUMN `unit_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''出库单价（按采购明细单价、登记入参单价、最近合格入库单价、商品参考成本依次取值）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_outbound_item' AND COLUMN_NAME = 'unit_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.9 wms_stocktake_item.unit_price 盘点差异估值单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_stocktake_item.unit_price 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：wms_stocktake_item.unit_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `wms_stocktake_item` MODIFY COLUMN `unit_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''单价（按最近合格入库单价、商品参考成本依次取值，仅用于差异估值）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_item' AND COLUMN_NAME = 'unit_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.10 wms_transfer_item.unit_price 调拨金额登记单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_transfer_item.unit_price 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：wms_transfer_item.unit_price 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `wms_transfer_item` MODIFY COLUMN `unit_price` decimal(12, 4) NULL DEFAULT NULL COMMENT ''单价（最近合格入库价、商品参考成本依次取值，仅用于金额登记）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item' AND COLUMN_NAME = 'unit_price');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.11 wms_inventory.unit_cost 库存移动加权均价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_inventory.unit_cost 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：wms_inventory.unit_cost 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `wms_inventory` MODIFY COLUMN `unit_cost` decimal(12, 4) NOT NULL DEFAULT 0.0000 COMMENT ''库存单位成本（移动加权平均）：入库按本次单价加权更新，出库按当前均价记账、均价不变'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'unit_cost');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.12 wms_inventory_log.unit_cost 流水成本单价快照
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_inventory_log.unit_cost 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：wms_inventory_log.unit_cost 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `wms_inventory_log` MODIFY COLUMN `unit_cost` decimal(12, 4) NOT NULL DEFAULT 0.0000 COMMENT ''成本单价：入库取入账后的移动加权均价，出库取出库前均价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'unit_cost');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.13 sale_order_item.cost_unit 销售成本单价快照
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：sale_order_item.cost_unit 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：sale_order_item.cost_unit 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `sale_order_item` MODIFY COLUMN `cost_unit` decimal(12, 4) NOT NULL DEFAULT 0.0000 COMMENT ''销售成本单价：出库前移动加权均价快照'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sale_order_item' AND COLUMN_NAME = 'cost_unit');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 1.14 sale_return_item.cost_unit 退货冲减成本单价
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：sale_return_item.cost_unit 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(12,4)',
      'SELECT ''SKIP：sale_return_item.cost_unit 已是 decimal(12,4)'' AS skip_note',
      'ALTER TABLE `sale_return_item` MODIFY COLUMN `cost_unit` decimal(12, 4) NOT NULL DEFAULT 0.0000 COMMENT ''冲减成本单价，取原销售明细成本单价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sale_return_item' AND COLUMN_NAME = 'cost_unit');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2) 金额 → decimal(14, 2)　16 列
-- ------------------------------------------------------------

-- 2.1 quote.total_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：quote.total_amount 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：quote.total_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `quote` MODIFY COLUMN `total_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT ''报价总金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'quote' AND COLUMN_NAME = 'total_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.2 quote_item.subtotal
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：quote_item.subtotal 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：quote_item.subtotal 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `quote_item` MODIFY COLUMN `subtotal` decimal(14, 2) NULL DEFAULT NULL COMMENT ''报价小计'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'quote_item' AND COLUMN_NAME = 'subtotal');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.3 purchase_order.total_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：purchase_order.total_amount 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：purchase_order.total_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `purchase_order` MODIFY COLUMN `total_amount` decimal(14, 2) NULL DEFAULT NULL COMMENT ''采购总金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order' AND COLUMN_NAME = 'total_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.4 purchase_order_item.subtotal
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：purchase_order_item.subtotal 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：purchase_order_item.subtotal 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `purchase_order_item` MODIFY COLUMN `subtotal` decimal(14, 2) NULL DEFAULT NULL COMMENT ''小计金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item' AND COLUMN_NAME = 'subtotal');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.5 purchase_order_abnormal.refund_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：purchase_order_abnormal.refund_amount 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：purchase_order_abnormal.refund_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `purchase_order_abnormal` MODIFY COLUMN `refund_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT ''退款金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_abnormal' AND COLUMN_NAME = 'refund_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.6 purchase_order_abnormal.compensation_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：purchase_order_abnormal.compensation_amount 不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：purchase_order_abnormal.compensation_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `purchase_order_abnormal` MODIFY COLUMN `compensation_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT ''赔偿金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_abnormal' AND COLUMN_NAME = 'compensation_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.7 wms_inbound_item.amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_inbound_item.amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_inbound_item.amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_inbound_item` MODIFY COLUMN `amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT ''入库金额（合格数量*单价）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inbound_item' AND COLUMN_NAME = 'amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.8 wms_inbound_order.total_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_inbound_order.total_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_inbound_order.total_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_inbound_order` MODIFY COLUMN `total_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''入库总金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inbound_order' AND COLUMN_NAME = 'total_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.9 wms_outbound_item.amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_outbound_item.amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_outbound_item.amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_outbound_item` MODIFY COLUMN `amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT ''出库金额（出库数量*单价）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_outbound_item' AND COLUMN_NAME = 'amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.10 wms_outbound_order.total_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_outbound_order.total_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_outbound_order.total_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_outbound_order` MODIFY COLUMN `total_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''出库总金额'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_outbound_order' AND COLUMN_NAME = 'total_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.11 wms_stocktake_item.diff_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_stocktake_item.diff_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_stocktake_item.diff_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_stocktake_item` MODIFY COLUMN `diff_amount` decimal(14, 2) NULL DEFAULT 0.00 COMMENT ''差异金额 = 差异数量 × 单价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_item' AND COLUMN_NAME = 'diff_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.12 wms_stocktake_order.profit_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_stocktake_order.profit_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_stocktake_order.profit_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_stocktake_order` MODIFY COLUMN `profit_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''盘盈金额合计'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_order' AND COLUMN_NAME = 'profit_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.13 wms_stocktake_order.loss_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_stocktake_order.loss_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_stocktake_order.loss_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_stocktake_order` MODIFY COLUMN `loss_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''盘亏金额合计（取绝对值）'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_order' AND COLUMN_NAME = 'loss_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.14 wms_stocktake_order.diff_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_stocktake_order.diff_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_stocktake_order.diff_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_stocktake_order` MODIFY COLUMN `diff_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''差异金额净额 = 盘盈 - 盘亏'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_order' AND COLUMN_NAME = 'diff_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.15 wms_transfer_item.amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_transfer_item.amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_transfer_item.amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_transfer_item` MODIFY COLUMN `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''金额 = 调拨数量 × 单价'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item' AND COLUMN_NAME = 'amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 2.16 wms_transfer_order.total_amount
SET @ddl = (
  SELECT IF(COUNT(*) = 0,
    'SELECT ''SKIP：wms_transfer_order.total_amount 不存在，请重新导入 supply_chain.sql'' AS skip_note',
    IF(MAX(COLUMN_TYPE) = 'decimal(14,2)',
      'SELECT ''SKIP：wms_transfer_order.total_amount 已是 decimal(14,2)'' AS skip_note',
      'ALTER TABLE `wms_transfer_order` MODIFY COLUMN `total_amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT ''调拨金额合计'''))
  FROM information_schema.COLUMNS
  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_order' AND COLUMN_NAME = 'total_amount');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) 口径门禁：应返回 0 行
--    单价类列名以 price / cost 结尾（含 cost_unit），金额类以 amount 结尾或名为 subtotal；
--    数量类 decimal(10, 2) 与评分、比率类列（confidence / win_rate / daily_stddev 等）不在口径内
-- ------------------------------------------------------------
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE AS still_off_spec
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND DATA_TYPE = 'decimal'
  AND ((COLUMN_NAME REGEXP '(price$|cost$|cost_unit$)' AND COLUMN_TYPE <> 'decimal(12,4)')
    OR (COLUMN_NAME REGEXP '(amount$|subtotal$)' AND COLUMN_TYPE <> 'decimal(14,2)'))
ORDER BY TABLE_NAME, COLUMN_NAME;

-- ------------------------------------------------------------
-- 4) 存量不自洽证据：只读，不改数据
--    单价列历史上被 2 位存储截断过，所以「加宽后按存储单价重算」不等于已落库金额。
--    行数 > 0 只说明老单据要按 4 位单价重算才能对上，不代表本次加宽出错；
--    是否回填留给 P0-3 之后的数据对齐决策，本脚本不做 UPDATE。
-- ------------------------------------------------------------
SELECT 'quote_item 单价×数量 ≠ 报价小计' AS check_item, COUNT(*) AS inconsistent_rows
  FROM quote_item
 WHERE deleted = 0 AND unit_price IS NOT NULL
   AND ROUND(unit_price * IFNULL(quantity, 0), 2) <> IFNULL(subtotal, 0)
UNION ALL
SELECT 'purchase_order_item 单价×数量 ≠ 小计', COUNT(*)
  FROM purchase_order_item
 WHERE deleted = 0 AND unit_price IS NOT NULL
   AND ROUND(unit_price * IFNULL(quantity, 0), 2) <> IFNULL(subtotal, 0)
UNION ALL
SELECT 'wms_inbound_item 单价×合格量 ≠ 入库金额', COUNT(*)
  FROM wms_inbound_item
 WHERE deleted = 0 AND unit_price IS NOT NULL
   AND ROUND(unit_price * IFNULL(qualified_qty, 0), 2) <> IFNULL(amount, 0)
UNION ALL
SELECT 'wms_outbound_item 单价×出库量 ≠ 出库金额', COUNT(*)
  FROM wms_outbound_item
 WHERE deleted = 0 AND unit_price IS NOT NULL
   AND ROUND(unit_price * IFNULL(outbound_qty, 0), 2) <> IFNULL(amount, 0)
UNION ALL
SELECT 'wms_stocktake_item 单价×差异量 ≠ 差异金额', COUNT(*)
  FROM wms_stocktake_item
 WHERE deleted = 0 AND unit_price IS NOT NULL
   AND ROUND(unit_price * IFNULL(diff_qty, 0), 2) <> IFNULL(diff_amount, 0)
UNION ALL
SELECT 'wms_transfer_item 单价×调拨量 ≠ 金额', COUNT(*)
  FROM wms_transfer_item
 WHERE deleted = 0 AND unit_price IS NOT NULL
   AND ROUND(unit_price * IFNULL(transfer_qty, 0), 2) <> IFNULL(amount, 0)
UNION ALL
SELECT 'wms_inventory_log 变动量×成本单价 ≠ 成本金额', COUNT(*)
  FROM wms_inventory_log
 WHERE deleted = 0 AND unit_cost <> 0
   AND ROUND(change_qty * unit_cost, 2) <> IFNULL(cost_amount, 0)
UNION ALL
SELECT 'sale_order_item 数量×成交单价 ≠ 折前金额', COUNT(*)
  FROM sale_order_item
 WHERE deleted = 0 AND sale_price IS NOT NULL
   AND ROUND(qty * sale_price, 2) <> IFNULL(gross_amount, 0)
UNION ALL
SELECT 'sale_order_item 数量×成本单价 ≠ 成本金额', COUNT(*)
  FROM sale_order_item
 WHERE deleted = 0 AND cost_unit <> 0
   AND ROUND(qty * cost_unit, 2) <> IFNULL(cost_amount, 0)
UNION ALL
SELECT 'sale_return_item 数量×退款单价 ≠ 退款金额', COUNT(*)
  FROM sale_return_item
 WHERE deleted = 0 AND refund_price IS NOT NULL
   AND ROUND(qty * refund_price, 2) <> IFNULL(refund_amount, 0)
UNION ALL
SELECT 'sale_return_item 数量×成本单价 ≠ 冲减成本', COUNT(*)
  FROM sale_return_item
 WHERE deleted = 0 AND cost_unit <> 0
   AND ROUND(qty * cost_unit, 2) <> IFNULL(cost_amount, 0)
UNION ALL
SELECT 'wms_inventory 数量 ≠ 流水累计（台账不变式）', COUNT(*)
  FROM wms_inventory inv
 WHERE inv.deleted = 0
   AND inv.quantity <> (SELECT IFNULL(SUM(l.change_qty), 0)
                          FROM wms_inventory_log l
                         WHERE l.deleted = 0
                           AND l.warehouse_id = inv.warehouse_id
                           AND l.product_id = inv.product_id);

-- ------------------------------------------------------------
-- 5) 收口确认：应列出 32 列（本脚本 30 列 + 销售侧已是 12,4 的两个单价）
-- ------------------------------------------------------------
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, ORDINAL_POSITION
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND DATA_TYPE = 'decimal'
  AND ((COLUMN_NAME REGEXP '(price$|cost$|cost_unit$)' AND COLUMN_TYPE = 'decimal(12,4)')
    OR (COLUMN_NAME REGEXP '(amount$|subtotal$)' AND COLUMN_TYPE = 'decimal(14,2)'))
ORDER BY COLUMN_TYPE, TABLE_NAME, COLUMN_NAME;
-- ============================================================
-- 十期 往来台账：ledger_entry（钱的流水）+ finance_bill/finance_bill_item（发票与付款登记）
--            + supplier.payment_term_days（账期）+ 财务菜单 + 存量单据回填
--   1) ledger_entry 复制 wms_inventory_log 的四个已验证件：source_type/source_id 反查、
--      biz_date + period_key 期间、idempotency_key 幂等、reverse_of 冲销指向；
--      表是 append-only，作废只写反向行，不改历史行
--   2) amount 带符号：增应付为正（下单承诺、收货），冲减为负（退供、折让赔款、反向行）；
--      「Σ 全部行」不是应付余额，四个投影各自求和，口径逐列写在本表注释与 database-design.md
--   3) 收货入账口径 = Σ(实收 − 破损) × 采购单价，与门店仓入库量同源；
--      破损/赔款不藏在差额里，由已结案异常单的 refund_amount + compensation_amount 生成折让行
--   4) due_date 只落收货行，取写入时 supplier.payment_term_days 的快照，
--      账龄因此除「账龄区间」外还能出「逾期」，且不引入行级核销引擎
--   5) 发票/付款是一张结算单（bill_type 分 1/2），确认后按明细行各写一条台账行，
--      三单匹配因此能在 order_item 行级对齐四个投影
--   6) 不含税额拆分（含税口径）、不含科目与凭证、不含关账锁期：period_key 只用于分组
-- 脚本幂等：建表 IF NOT EXISTS，加列查 information_schema，菜单按 menu_code 定位，
--          回填靠 uk_ledger_idempotency 重跑不重复插
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：只报状态不中断
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '采购、收货、退供与供应商表' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('purchase_order', 'purchase_order_item', 'purchase_order_abnormal',
                                     'receiving_record', 'receiving_item', 'wms_outbound_order',
                                     'wms_outbound_item', 'supplier', 'sys_menu', 'sys_role_menu')) = 10,
              'OK', 'MISSING：请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '采购单审核列 audit_time/operator_id（下单行的归期与操作人来源）',
           IF((SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order'
                  AND COLUMN_NAME IN ('audit_time', 'audit_id', 'audit_name', 'operator_id', 'operator_name')) = 5,
              'OK', 'MISSING：请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '异常单结案列 abnormal_status/resolve_time/refund_amount/compensation_amount',
           IF((SELECT COUNT(*) FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_abnormal'
                  AND COLUMN_NAME IN ('abnormal_status', 'resolve_time', 'refund_amount', 'compensation_amount')) = 4,
              'OK', 'MISSING：折让行无法回填，先导入基线 supply_chain.sql')
    UNION ALL
    SELECT 4, '精度口径已收敛（purchase_order_item.unit_price 应为 decimal(12,4)）',
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'purchase_order_item'
                  AND COLUMN_NAME = 'unit_price' AND COLUMN_TYPE = 'decimal(12,4)'),
              'OK', 'MISSING：请重新导入 supply_chain.sql，否则单价仍按 2 位存')
    UNION ALL
    SELECT 5, 'sys_menu 的 menu_code 唯一索引（幂等种子依赖它）',
           IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_menu'
                  AND INDEX_NAME = 'uk_menu_code'),
              'OK', 'MISSING：基线库缺少 uk_menu_code 索引，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 6, '一级目录现状（purchase/basic/report/system 应为 4 个）',
           IF((SELECT COUNT(*) FROM `sys_menu`
                WHERE `menu_type` = 'directory' AND `parent_id` = 0 AND deleted = 0) >= 4,
              'OK', 'CHECK：目录数偏少，先确认基线菜单是否被清理')
    UNION ALL
    SELECT 7, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
              'OK', 'MISSING：第 4 节的角色授权不会生效')
    UNION ALL
    SELECT 8, '财务菜单是否被逻辑删除（menu_code 以 finance 开头）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE deleted = 1 AND menu_code LIKE 'finance%'),
              'EXISTS：uk_menu_code 会吞掉重建，第 3 节已就地复活', '无')
    UNION ALL
    SELECT 9, '待回填存量（活跃采购单 / 已收货明细 / 退供明细 / 已结案赔款）',
           (SELECT CONCAT(COUNT(*), ' / ',
                   (SELECT COUNT(*) FROM receiving_item ri
                      JOIN receiving_record rr ON rr.id = ri.receiving_id AND rr.deleted = 0
                     WHERE ri.deleted = 0 AND rr.status IN ('1', '2', '3') AND rr.abnormal_placeholder = 0), ' / ',
                   (SELECT COUNT(*) FROM wms_outbound_item oi
                      JOIN wms_outbound_order o ON o.id = oi.outbound_id AND o.deleted = 0
                     WHERE oi.deleted = 0 AND o.status = '1' AND o.outbound_type = '1'), ' / ',
                   (SELECT COUNT(*) FROM purchase_order_abnormal
                     WHERE deleted = 0 AND abnormal_status = '2'
                       AND IFNULL(refund_amount, 0) + IFNULL(compensation_amount, 0) > 0))
           FROM purchase_order WHERE deleted = 0 AND IFNULL(status, '0') NOT IN ('9', '10', '11'))
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 表结构
-- ------------------------------------------------------------
-- 往来流水：与 wms_inventory_log 同构，是「钱」的唯一台账
CREATE TABLE IF NOT EXISTS `ledger_entry` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '台账流水ID',
  `party_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'supplier' COMMENT '往来单位类型：supplier-供应商（客户/门店流水本期不进本表）',
  `party_id` bigint NOT NULL COMMENT '往来单位ID（供应商ID）',
  `party_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '往来单位名称快照',
  `entry_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '分录类型：1-采购下单(承诺) 2-采购收货(应付发生) 3-采购退供(冲减) 4-折让赔款(冲减) 5-发票登记 6-付款登记 7-下单作废回滚 8-收货作废回滚 9-退供作废回滚 10-结算单作废回滚；7-10 是 1-6 的反向行，amount 取反',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '带符号金额：增应付为正、冲减与反向行为负。下单承诺=Σ(1+7)；应付发生额=Σ(2+3+4+8+9)；已开票=Σ(5)+Σ(10 中冲发票的行)；已付款=Σ(6)+Σ(10 中冲付款的行)；未开票=应付发生额−已开票；未付=应付发生额−已付款；Σ 全部行不是余额',
  `biz_date` date NOT NULL COMMENT '业务日期（归期依据）：下单取审核通过日、收货取收货日、退供取出库日、折让取结案日、结算单取开票日/付款日；不用 create_time/update_time',
  `period_key` char(6) GENERATED ALWAYS AS (DATE_FORMAT(`biz_date`, '%Y%m')) STORED COMMENT '期间键 yyyyMM，由 biz_date 派生，只用于分组不用于锁期',
  `due_date` date NULL DEFAULT NULL COMMENT '应付到期日：仅收货行写入，= biz_date + 写入时的 supplier.payment_term_days 快照；后续改账期不回溯历史行',
  `order_id` bigint NULL DEFAULT NULL COMMENT '采购单ID，三单匹配的单据维度',
  `order_item_id` bigint NULL DEFAULT NULL COMMENT '采购单明细ID，三单匹配的行级粒度；结算单与折让按行核销时必填，单据级分录可为空',
  `product_id` bigint NULL DEFAULT NULL COMMENT '商品ID，对账单按行展示与差异定位用',
  `source_type` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '来源单据类型：purchase_order_item/receiving_item/wms_outbound_item/purchase_order_abnormal/finance_bill_item；init-存量回填标记写在 remark',
  `source_id` bigint NOT NULL COMMENT '来源单据行ID，与 source_type 一起定位产生本行的那一行',
  `source_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '来源单据编号快照（采购单号/出库单号/结算单号）',
  `reverse_of` bigint NULL DEFAULT NULL COMMENT '冲销指向：反向行记录被它冲掉的原行ID；正向行为空',
  `event_time` datetime NULL DEFAULT NULL COMMENT '事件时间（审核/收货/出库/确认的实际时刻），与 biz_date 配对，不参与归期分桶',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '操作人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '操作人名称快照',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `idempotency_key` varchar(120) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '幂等键：{entry_type}:{source_type}:{source_id}，同一来源行同一分录类型只落一次；回填与业务写入共用同一套键，重跑不重复插',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间（录入日，不作归期）',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除：本表 append-only，作废写反向行而非删除或改行',
  PRIMARY KEY (`id`) USING BTREE,
  -- 纯唯一、不带 deleted 表达式：删行也应当挡住，否则重跑回填会插出第二份
  UNIQUE INDEX `uk_ledger_idempotency` (`idempotency_key` ASC) USING BTREE,
  INDEX `idx_ledger_party` (`party_type` ASC, `party_id` ASC, `biz_date` ASC) USING BTREE,
  INDEX `idx_ledger_order` (`order_id` ASC, `order_item_id` ASC) USING BTREE,
  INDEX `idx_ledger_source` (`source_type` ASC, `source_id` ASC) USING BTREE,
  INDEX `idx_ledger_period` (`period_key` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '往来台账流水表（应付方向，append-only）';

-- 结算单：发票与付款共用一表，bill_type 分流，审核/作废/附件链只写一遍
-- uk_invoice_no 的第二段是表达式：只有未删除的待审核/已确认发票行取 0，其余行取 NULL，
-- NULL 不参与唯一判定，所以付款行、驳回与作废的旧发票都不占号，同一张票只能有一份有效登记
CREATE TABLE IF NOT EXISTS `finance_bill` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '结算单ID',
  `bill_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '结算单号：发票 FB、付款 PA 前缀，服务端生成',
  `bill_type` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL COMMENT '结算类型：1-发票登记 2-付款登记；确认后分别写 ledger_entry 的 5/6 分录',
  `supplier_id` bigint NOT NULL COMMENT '供应商ID',
  `supplier_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '供应商名称快照',
  `bill_date` date NOT NULL COMMENT '票据日期：开票日或付款日，是台账行的 biz_date',
  `invoice_no` varchar(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '发票号码（付款单为空）；不拆税额，登记含税口径；同一号码只允许一条待审核/已确认登记（uk_invoice_no）',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '价税合计或实付金额（含税），须等于明细行合计；服务端按明细求和写入，不接受前端直填',
  `status` varchar(32) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '0' COMMENT '状态：0-待审核 1-已确认 2-已驳回 3-已作废；仅 1 写台账，3 由已确认单写反向行',
  `operator_id` bigint NULL DEFAULT NULL COMMENT '发起人ID',
  `operator_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '发起人名称',
  `audit_id` bigint NULL DEFAULT NULL COMMENT '审核人ID',
  `audit_name` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核人名称',
  `audit_time` datetime NULL DEFAULT NULL COMMENT '审核时间（台账行的 event_time）',
  `audit_remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '审核意见（驳回时必填）',
  `void_time` datetime NULL DEFAULT NULL COMMENT '作废时间',
  `attachment_file_ids` varchar(2000) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT '附件文件ID（JSON 数组，指向 file_upload_info）：发票照片、付款凭证',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  UNIQUE INDEX `uk_bill_no` (`bill_no` ASC, (IF(`deleted` = 0, 0, NULL))) USING BTREE,
  UNIQUE INDEX `uk_invoice_no` (`invoice_no`, (IF(`deleted` = 0 AND `bill_type` = '1' AND `status` IN ('0', '1'), 0, NULL))) USING BTREE,
  INDEX `idx_bill_supplier` (`supplier_id` ASC, `bill_date` ASC) USING BTREE,
  INDEX `idx_bill_type_status` (`bill_type` ASC, `status` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '结算单表（发票/付款登记）';

CREATE TABLE IF NOT EXISTS `finance_bill_item` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '结算明细ID',
  `bill_id` bigint NOT NULL COMMENT '结算单ID',
  `order_id` bigint NULL DEFAULT NULL COMMENT '采购单ID：挂单登记时写入，用于三单匹配；不挂单整单核销时为空',
  `order_item_id` bigint NULL DEFAULT NULL COMMENT '采购单明细ID：行级核销键，与 ledger_entry.order_item_id 同粒度',
  `product_id` bigint NULL DEFAULT NULL COMMENT '商品ID快照',
  `product_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '商品名称快照',
  `quantity` decimal(10, 2) NULL DEFAULT NULL COMMENT '本次开票/付款涉及数量，可空（按金额登记时不填）',
  `amount` decimal(14, 2) NOT NULL DEFAULT 0.00 COMMENT '本行含税金额，正数；合计等于 finance_bill.amount',
  `ledger_id` bigint NULL DEFAULT NULL COMMENT '确认后写入的 ledger_entry 行ID；作废据此定位并写反向行，未确认为空',
  `remark` varchar(500) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT '' COMMENT '备注',
  `create_time` datetime NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` tinyint NULL DEFAULT 0 COMMENT '逻辑删除',
  PRIMARY KEY (`id`) USING BTREE,
  INDEX `idx_bill_item` (`bill_id` ASC) USING BTREE,
  INDEX `idx_bill_item_order` (`order_id` ASC, `order_item_id` ASC) USING BTREE
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '结算明细表';

-- ------------------------------------------------------------
-- 2) 供应商账期：到期日在写入台账行时快照，改账期不影响已入账的到期日
-- ------------------------------------------------------------
SET @supplier_tbl = (SELECT COUNT(*) FROM information_schema.TABLES
                     WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'supplier');
SET @ddl = IF(@supplier_tbl = 0,
    'SELECT ''SKIP：supplier 表不存在，先导入基线 supply_chain.sql'' AS skip_note',
    IF((SELECT COUNT(*) FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'supplier'
           AND COLUMN_NAME = 'payment_term_days') = 0,
      'ALTER TABLE `supplier` ADD COLUMN `payment_term_days` int NOT NULL DEFAULT 30 COMMENT ''结算账期（天）：0-现结；收货行到期日 = 业务日期 + 该天数，写入时快照''',
      'SELECT ''SKIP：supplier.payment_term_days 已存在'' AS skip_note'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) 菜单：财务管理目录 → 应付台账 / 结算登记 / 供应商对账单，加四个动作码
--    目录主键交给自增，只按 menu_code 定位，不写死 sys_menu 主键
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` IN ('finance', 'finance_payable', 'finance_bill', 'finance_statement',
                      'finance_bill_create', 'finance_bill_audit', 'finance_bill_cancel',
                      'finance_statement_export') AND deleted = 1;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
VALUES (0, '财务管理', 'finance', 'directory', NULL, 'Money', '/finance', '', 'finance:view', 5, '0', '0',
        '财务管理（应付台账/结算登记/对账单）', NOW(), NOW(), 0);

SET @finance_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'finance' AND deleted = 0 LIMIT 1);

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '应付台账', 'finance_payable', 'menu', NULL, 'Tickets', '/finance/payable',
       'finance/payable/index', 'finance:payable:view', 1, '0', '0', '往来流水、应付余额与账龄', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '结算登记', 'finance_bill', 'menu', NULL, 'Wallet', '/finance/bill',
       'finance/bill/index', 'finance:bill:view', 2, '0', '0', '发票登记与付款登记，审核后写往来台账', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '供应商对账单', 'finance_statement', 'menu', NULL, 'Document', '/finance/statement',
       'finance/statement/index', 'finance:statement:view', 3, '0', '0', '下单/收货/开票/付款四投影差额与导出', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

-- 动作码：uk_menu_code 不含 deleted，先复活再插，否则被逻辑删除的旧行会吞掉新增
UPDATE `sys_menu`
SET parent_id = IFNULL(@finance_dir_id, parent_id), menu_type = 'button', visible = '1',
    status = '0', deleted = 0, update_time = NOW()
WHERE `menu_code` IN ('finance_bill_create', 'finance_bill_audit', 'finance_bill_cancel',
                      'finance_statement_export');

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '新建结算单', 'finance_bill_create', 'button', NULL, NULL, NULL, NULL,
       'finance:bill:create', 10, '1', '0', '结算登记-新建发票/付款单', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '审核结算单', 'finance_bill_audit', 'button', NULL, NULL, NULL, NULL,
       'finance:bill:audit', 20, '1', '0', '结算登记-确认或驳回，确认才写台账', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '作废结算单', 'finance_bill_cancel', 'button', NULL, NULL, NULL, NULL,
       'finance:bill:cancel', 30, '1', '0', '结算登记-作废并写反向行', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @finance_dir_id, '导出对账单', 'finance_statement_export', 'button', NULL, NULL, NULL, NULL,
       'finance:statement:export', 40, '1', '0', '供应商对账单-导出', NOW(), NOW(), 0
FROM DUAL WHERE @finance_dir_id IS NOT NULL;

-- 页面权限码与路径以本脚本为准，重复执行时对齐而不新建
UPDATE `sys_menu`
SET parent_id = IFNULL(@finance_dir_id, parent_id), menu_type = 'menu', icon = 'Tickets',
    path = '/finance/payable', component = 'finance/payable/index', permission = 'finance:payable:view',
    sort_order = 1, visible = '0', status = '0', remark = '往来流水、应付余额与账龄', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'finance_payable';

UPDATE `sys_menu`
SET parent_id = IFNULL(@finance_dir_id, parent_id), menu_type = 'menu', icon = 'Wallet',
    path = '/finance/bill', component = 'finance/bill/index', permission = 'finance:bill:view',
    sort_order = 2, visible = '0', status = '0', remark = '发票登记与付款登记，审核后写往来台账', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'finance_bill';

UPDATE `sys_menu`
SET parent_id = IFNULL(@finance_dir_id, parent_id), menu_type = 'menu', icon = 'Document',
    path = '/finance/statement', component = 'finance/statement/index', permission = 'finance:statement:view',
    sort_order = 3, visible = '0', status = '0', remark = '下单/收货/开票/付款四投影差额与导出', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'finance_statement';

-- ------------------------------------------------------------
-- 4) 授权：超级管理员与采购运营（门店管理员与供应商本期不开放）
-- ------------------------------------------------------------
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0
 AND m.`menu_code` IN ('finance', 'finance_payable', 'finance_bill', 'finance_statement',
                       'finance_bill_create', 'finance_bill_audit', 'finance_bill_cancel',
                       'finance_statement_export')
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 5) 存量回填：把已有的三类单据投影成台账行
--    只跑一次的初始化对账，之后单据再变动由业务写入点负责；
--    已作废/已驳回/待审核的采购单整体不进（等价于正向行 + 反向行相抵）
-- ------------------------------------------------------------

-- 5.1 下单承诺（1）：按 purchase_order_item 行级；小计未填或为 0 时按数量 × 单价回算
INSERT IGNORE INTO `ledger_entry`
    (`party_type`, `party_id`, `party_name`, `entry_type`, `amount`, `biz_date`, `due_date`,
     `order_id`, `order_item_id`, `product_id`, `source_type`, `source_id`, `source_no`,
     `reverse_of`, `event_time`, `operator_id`, `operator_name`, `remark`, `idempotency_key`,
     `create_time`, `update_time`, `deleted`)
SELECT 'supplier', po.supplier_id, IFNULL(po.supplier_name, ''), '1',
       ROUND(IFNULL(NULLIF(i.subtotal, 0), i.quantity * IFNULL(i.unit_price, 0)), 2),
       COALESCE(DATE(po.audit_time), DATE(po.create_time), CURDATE()),
       NULL,
       po.id, i.id, i.product_id,
       'purchase_order_item', i.id, po.order_no,
       NULL, COALESCE(po.audit_time, po.create_time), po.operator_id, po.operator_name,
       '存量回填：采购单审核通过形成的下单承诺，无审核时间的旧单按录入日归期',
       CONCAT('1:purchase_order_item:', i.id),
       i.create_time, NOW(), 0
FROM `purchase_order_item` i
JOIN `purchase_order` po ON po.id = i.order_id
WHERE i.deleted = 0 AND po.deleted = 0
  AND IFNULL(po.status, '0') NOT IN ('9', '10', '11')
  AND IFNULL(i.quantity, 0) > 0
  -- 算出来是 0 的行不落库，与 LedgerSupport.record 跳过 0 金额的口径一致，否则流水列表里出现空行
  AND ROUND(IFNULL(NULLIF(i.subtotal, 0), i.quantity * IFNULL(i.unit_price, 0)), 2) <> 0
  AND po.supplier_id IS NOT NULL;

-- 5.2 收货应付（2）：Σ(实收 − 破损) × 采购单价，到期日按当时账期
--     状态含 3-异常：异常是处理中的标记，不等于这批货没收到，合格量照常入账；
--     因此第 6 节的重算必须与这里的过滤条件逐字一致，否则差额自检会报假差异
INSERT IGNORE INTO `ledger_entry`
    (`party_type`, `party_id`, `party_name`, `entry_type`, `amount`, `biz_date`, `due_date`,
     `order_id`, `order_item_id`, `product_id`, `source_type`, `source_id`, `source_no`,
     `reverse_of`, `event_time`, `operator_id`, `operator_name`, `remark`, `idempotency_key`,
     `create_time`, `update_time`, `deleted`)
SELECT 'supplier', po.supplier_id, IFNULL(po.supplier_name, ''), '2',
       ROUND((ri.actual_quantity - IFNULL(ri.damaged_quantity, 0)) * poi.unit_price, 2),
       COALESCE(DATE(rr.receiving_time), DATE(rr.create_time), CURDATE()),
       DATE_ADD(COALESCE(DATE(rr.receiving_time), DATE(rr.create_time), CURDATE()),
                INTERVAL IFNULL(s.payment_term_days, 30) DAY),
       po.id, ri.order_item_id, ri.product_id,
       'receiving_item', ri.id, po.order_no,
       NULL, COALESCE(rr.receiving_time, rr.create_time), rr.operator_id, rr.operator_name,
       '存量回填：门店收货确认形成的应付发生额，破损量已扣减',
       CONCAT('2:receiving_item:', ri.id),
       ri.create_time, NOW(), 0
FROM `receiving_item` ri
JOIN `receiving_record` rr ON rr.id = ri.receiving_id
JOIN `purchase_order_item` poi ON poi.id = ri.order_item_id
JOIN `purchase_order` po ON po.id = rr.order_id
LEFT JOIN `supplier` s ON s.id = po.supplier_id
WHERE ri.deleted = 0 AND rr.deleted = 0 AND poi.deleted = 0 AND po.deleted = 0
  AND rr.status IN ('1', '2', '3') AND rr.abnormal_placeholder = 0
  AND IFNULL(po.status, '0') NOT IN ('9', '10', '11')
  AND po.supplier_id IS NOT NULL
  AND poi.unit_price IS NOT NULL
  AND IFNULL(ri.actual_quantity, 0) - IFNULL(ri.damaged_quantity, 0) > 0;

-- 5.3 退供冲减（3）：已出库的采购退货出库单，按 wms_outbound_item 行级取负
--     操作人取审核人（没有审核人的旧单退回制单人）：退供是在审核放行那一刻改应付的，与 WmsOutboundSupport 传入的审核人同口径
INSERT IGNORE INTO `ledger_entry`
    (`party_type`, `party_id`, `party_name`, `entry_type`, `amount`, `biz_date`, `due_date`,
     `order_id`, `order_item_id`, `product_id`, `source_type`, `source_id`, `source_no`,
     `reverse_of`, `event_time`, `operator_id`, `operator_name`, `remark`, `idempotency_key`,
     `create_time`, `update_time`, `deleted`)
SELECT 'supplier', o.supplier_id, IFNULL(o.supplier_name, ''), '3',
       -ROUND(IFNULL(NULLIF(oi.amount, 0), oi.outbound_qty * IFNULL(oi.unit_price, 0)), 2),
       COALESCE(DATE(o.outbound_time), DATE(o.audit_time), DATE(o.create_time), CURDATE()),
       NULL, o.order_id, oi.order_item_id, oi.product_id,
       'wms_outbound_item', oi.id, o.outbound_no,
       NULL, COALESCE(o.outbound_time, o.audit_time, o.create_time),
       IFNULL(o.audit_id, o.operator_id), IFNULL(NULLIF(o.audit_name, ''), o.operator_name),
       '存量回填：采购退货出库冲减应付',
       CONCAT('3:wms_outbound_item:', oi.id),
       oi.create_time, NOW(), 0
FROM `wms_outbound_item` oi
JOIN `wms_outbound_order` o ON o.id = oi.outbound_id
WHERE oi.deleted = 0 AND o.deleted = 0
  AND o.outbound_type = '1' AND o.status = '1'
  AND o.supplier_id IS NOT NULL
  AND ROUND(IFNULL(NULLIF(oi.amount, 0), oi.outbound_qty * IFNULL(oi.unit_price, 0)), 2) <> 0;

-- 5.4 折让赔款（4）：已结案异常单的退款 + 赔偿，取负冲减应付
--     缺结案时间的行不回填（宁缺不造），第 6 节把数量报出来交人工补登
INSERT IGNORE INTO `ledger_entry`
    (`party_type`, `party_id`, `party_name`, `entry_type`, `amount`, `biz_date`, `due_date`,
     `order_id`, `order_item_id`, `product_id`, `source_type`, `source_id`, `source_no`,
     `reverse_of`, `event_time`, `operator_id`, `operator_name`, `remark`, `idempotency_key`,
     `create_time`, `update_time`, `deleted`)
SELECT 'supplier', po.supplier_id, IFNULL(po.supplier_name, ''), '4',
       -ROUND(IFNULL(a.refund_amount, 0) + IFNULL(a.compensation_amount, 0), 2),
       DATE(COALESCE(a.resolve_time, a.admin_handle_time)),
       NULL, a.order_id, NULL, NULL,
       'purchase_order_abnormal', a.id, po.order_no,
       NULL, COALESCE(a.resolve_time, a.admin_handle_time), a.operator_id, a.operator_name,
       '存量回填：履约异常结案的退款与赔偿，按冲减应付处理',
       CONCAT('4:purchase_order_abnormal:', a.id),
       a.create_time, NOW(), 0
FROM `purchase_order_abnormal` a
JOIN `purchase_order` po ON po.id = a.order_id
WHERE a.deleted = 0 AND po.deleted = 0
  AND a.abnormal_status = '2'
  AND IFNULL(po.status, '0') NOT IN ('9', '10', '11')
  AND po.supplier_id IS NOT NULL
  AND IFNULL(a.refund_amount, 0) + IFNULL(a.compensation_amount, 0) > 0
  AND COALESCE(a.resolve_time, a.admin_handle_time) IS NOT NULL;

-- ------------------------------------------------------------
-- 6) 落库结果自检
-- ------------------------------------------------------------
SELECT '往来台账流水表' AS item,
       IF(EXISTS(SELECT 1 FROM information_schema.TABLES
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ledger_entry'),
          'OK', 'MISSING：重跑第 1 节') AS status
UNION ALL
SELECT '结算单表 / 结算明细表',
       IF((SELECT COUNT(*) FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = DATABASE()
              AND TABLE_NAME IN ('finance_bill', 'finance_bill_item')) = 2,
          'OK', 'MISSING：重跑第 1 节')
UNION ALL
SELECT 'ledger_entry 幂等键唯一索引（重跑回填依赖它）',
       IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ledger_entry'
                    AND INDEX_NAME = 'uk_ledger_idempotency' AND NON_UNIQUE = 0),
          'OK', 'MISSING：重跑第 1 节')
UNION ALL
SELECT 'period_key 生成列',
       IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'ledger_entry'
                    AND COLUMN_NAME = 'period_key' AND GENERATION_EXPRESSION <> ''),
          'OK', 'MISSING：重跑第 1 节')
UNION ALL
SELECT '发票号唯一索引',
       IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'finance_bill'
                    AND INDEX_NAME = 'uk_invoice_no'),
          'OK', 'MISSING：表已存在时第 1 节不会补索引，需手工 ALTER 加 uk_invoice_no')
UNION ALL
SELECT 'supplier.payment_term_days',
       IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                  WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'supplier'
                    AND COLUMN_NAME = 'payment_term_days'),
          'OK', 'MISSING：重跑第 2 节')
UNION ALL
SELECT '财务一级目录（应为 1）',
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE `menu_code` = 'finance' AND deleted = 0) = 1,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '财务菜单（应为 3）',
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE `menu_code` IN ('finance_payable', 'finance_bill', 'finance_statement')
              AND deleted = 0) = 3,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '财务动作码（应为 4）',
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE `menu_code` IN ('finance_bill_create', 'finance_bill_audit',
                                  'finance_bill_cancel', 'finance_statement_export')
              AND deleted = 0) = 4,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '菜单 component 与 views 目录一致',
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE `menu_code` IN ('finance_payable', 'finance_bill', 'finance_statement')
              AND deleted = 0
              AND `component` IN ('finance/payable/index', 'finance/bill/index',
                                  'finance/statement/index')) = 3,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '授权角色（应为 2 个角色 × 8 个菜单 = 16 行）',
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
           WHERE m.`menu_code` IN ('finance', 'finance_payable', 'finance_bill', 'finance_statement',
                                   'finance_bill_create', 'finance_bill_audit',
                                   'finance_bill_cancel', 'finance_statement_export')
             AND rm.role_id IN (1, 2)) = 16,
          'OK', '检查角色 1/2 与第 3 节菜单是否都存在')
UNION ALL
SELECT '回填分录分布（1/2/3/4 应分别约等于存量单据行数）',
       (SELECT GROUP_CONCAT(CONCAT(x.entry_type, '=', x.cnt) ORDER BY x.entry_type SEPARATOR ' / ')
          FROM (SELECT entry_type, COUNT(*) AS cnt FROM ledger_entry GROUP BY entry_type) x)
UNION ALL
SELECT '应付发生额（2+3+4 合计，含税）',
       (SELECT IFNULL(FORMAT(SUM(amount), 2), '0.00') FROM ledger_entry
         WHERE entry_type IN ('2', '3', '4'))
UNION ALL
SELECT '下单承诺额（1 合计）',
       (SELECT IFNULL(FORMAT(SUM(amount), 2), '0.00') FROM ledger_entry WHERE entry_type = '1')
UNION ALL
SELECT '收货行与重算差额（应为 0.00）',
       (SELECT IFNULL(FORMAT(
                 (SELECT SUM(amount) FROM ledger_entry WHERE entry_type = '2')
               - (SELECT SUM(ROUND((ri.actual_quantity - IFNULL(ri.damaged_quantity, 0)) * poi.unit_price, 2))
                    FROM receiving_item ri
                    JOIN receiving_record rr ON rr.id = ri.receiving_id AND rr.deleted = 0
                    JOIN purchase_order_item poi ON poi.id = ri.order_item_id AND poi.deleted = 0
                    JOIN purchase_order po ON po.id = rr.order_id AND po.deleted = 0
                   WHERE ri.deleted = 0 AND rr.status IN ('1', '2', '3') AND rr.abnormal_placeholder = 0
                     AND IFNULL(po.status, '0') NOT IN ('9', '10', '11')
                     AND po.supplier_id IS NOT NULL AND poi.unit_price IS NOT NULL
                     AND IFNULL(ri.actual_quantity, 0) - IFNULL(ri.damaged_quantity, 0) > 0), 2), '0.00'))
UNION ALL
SELECT '已收货但无收货台账行的收货明细（应为 0，非 0 多为缺单价）',
       (SELECT COUNT(*) FROM receiving_item ri
          JOIN receiving_record rr ON rr.id = ri.receiving_id AND rr.deleted = 0
          JOIN purchase_order_item poi ON poi.id = ri.order_item_id AND poi.deleted = 0
          JOIN purchase_order po ON po.id = rr.order_id AND po.deleted = 0
         WHERE ri.deleted = 0 AND rr.status IN ('1', '2', '3') AND rr.abnormal_placeholder = 0
           AND IFNULL(po.status, '0') NOT IN ('9', '10', '11')
           AND po.supplier_id IS NOT NULL
           AND IFNULL(ri.actual_quantity, 0) - IFNULL(ri.damaged_quantity, 0) > 0
           AND NOT EXISTS(SELECT 1 FROM ledger_entry le
                           WHERE le.idempotency_key = CONCAT('2:receiving_item:', ri.id)))
UNION ALL
SELECT '活跃采购单但无下单台账行（应为 0，非 0 多为明细数量为 0）',
       (SELECT COUNT(*) FROM purchase_order_item i
          JOIN purchase_order po ON po.id = i.order_id AND po.deleted = 0
         WHERE i.deleted = 0 AND IFNULL(po.status, '0') NOT IN ('9', '10', '11')
           AND IFNULL(i.quantity, 0) > 0 AND po.supplier_id IS NOT NULL
           AND NOT EXISTS(SELECT 1 FROM ledger_entry le
                           WHERE le.idempotency_key = CONCAT('1:purchase_order_item:', i.id)))
UNION ALL
SELECT '已结案赔款但缺结案时间未回填（需人工补登，非 0 不阻塞）',
       (SELECT COUNT(*) FROM purchase_order_abnormal a
          JOIN purchase_order po ON po.id = a.order_id AND po.deleted = 0
         WHERE a.deleted = 0 AND a.abnormal_status = '2'
           AND IFNULL(a.refund_amount, 0) + IFNULL(a.compensation_amount, 0) > 0
           AND COALESCE(a.resolve_time, a.admin_handle_time) IS NULL)
UNION ALL
SELECT '历史破损量折金额（本期只作提示，未生成折让行）',
       (SELECT IFNULL(FORMAT(SUM(IFNULL(ri.damaged_quantity, 0) * IFNULL(poi.unit_price, 0)), 2), '0.00')
          FROM receiving_item ri
          JOIN receiving_record rr ON rr.id = ri.receiving_id AND rr.deleted = 0
          JOIN purchase_order_item poi ON poi.id = ri.order_item_id AND poi.deleted = 0
         WHERE ri.deleted = 0 AND IFNULL(ri.damaged_quantity, 0) > 0)
UNION ALL
SELECT '反向行指不到被冲的原行（应为 0）',
       (SELECT COUNT(*) FROM ledger_entry le
          LEFT JOIN ledger_entry rt ON rt.id = le.reverse_of
         WHERE le.deleted = 0 AND le.reverse_of IS NOT NULL AND rt.id IS NULL);
-- ============================================================
-- 十一期 批次与保质期：库存批次维度、FEFO 出库、原批次恢复凭证、临期预警
--   1) 批次是库存行的新维度，不另建 wms_inventory_batch：
--      uk_inventory 由「仓库+商品」扩成「仓库+商品+批次」，batch_no 为空的行
--      用生成列 batch_key（NULL→''）参与唯一索引，历史行天然落在空批次上。
--      批次号由系统在入库时生成，用户不维护批次，也不设系统级开关；
--      历史库存留在空批次，卖出即止，不做停业期初重算
--   2) available_qty 落列（数量−在途占用），出库与调拨按它校验；
--      此前由读取面现算，批次拆行后同一个商品有多行，聚合与并发扣减都需要列上口径
--   3) 成本按批次移动加权：各批次独立均价，出库取该批次出库前均价；
--      同一单据跨批次出库时，按批次逐行写流水，成本金额相加
--   4) 有效期按 FEFO 消费：先到期先出，无有效期的批次排在最后；
--      收货时由 product.valid_days + 生产日期推算，生产日期可不填
--   5) 退货与作废回到原出库批次：流水 source_item_id 指向原单据明细，
--      restored_qty 记该行已恢复额度（0 表示尚未恢复），wms_stock_restore_action
--      以 action_key 去重，同一作废动作重放不会二次回补
--   6) 本期不出 pending_qty（待上架）、location_id/sku_id（库位与规格）三列，
--      除批次相关列外，库存表结构不改动
-- 脚本幂等：建表 IF NOT EXISTS，加列查 information_schema，索引按 STATISTICS 分支，
--          菜单按 menu_code 定位，回填只补 source_item_id 为空的行
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：只报状态不中断
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, 'WMS 基线表（库存/流水/入库/出库/盘点明细）' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('wms_inventory', 'wms_inventory_log', 'wms_inbound_item',
                                     'wms_outbound_item', 'wms_stocktake_item')) = 5,
              'OK', 'MISSING：请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '收货明细与中转仓表',
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('receiving_item', 'wms_warehouse')) = 2,
              'OK', 'MISSING：先导入 supply_chain.sql 基线')
    UNION ALL
    SELECT 3, '单价精度已收敛（wms_inventory.unit_cost 应为 decimal(12,4)）',
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory'
                  AND COLUMN_NAME = 'unit_cost' AND COLUMN_TYPE = 'decimal(12,4)'),
              'OK', 'MISSING：请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 4, '销售明细表 sale_order_item.order_id（存量销售流水回填的来源）',
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sale_order_item'
                  AND COLUMN_NAME = 'order_id'),
              'OK', 'MISSING：请重新导入 supply_chain.sql；第 7 节会跳过销售流水回填')
    UNION ALL
    SELECT 5, '仓储菜单目录（menu_code = wms，临期预警挂在其下）',
           IF(EXISTS(SELECT 1 FROM sys_menu WHERE menu_code = 'wms' AND deleted = 0),
              'OK', 'MISSING：请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 6, '角色 1 与 2（超级管理员 / 采购运营）',
           IF((SELECT COUNT(*) FROM sys_role WHERE id IN (1, 2) AND deleted = 0) = 2,
              'OK', 'MISSING：第 6 节的角色授权不会生效')
    UNION ALL
    SELECT 7, 'sys_menu 的 menu_code 唯一索引（幂等种子依赖它）',
           IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_menu'
                  AND INDEX_NAME = 'uk_menu_code'),
              'OK', 'MISSING：基线库缺少 uk_menu_code 索引，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 8, '待回填的出库流水（有明细可对应的报损/退供/领用/其他出库与销售出库）',
           (SELECT CONCAT(
                   (SELECT COUNT(*) FROM wms_inventory_log
                     WHERE deleted = 0 AND source_type = 'wms_outbound_order'
                       AND change_type IN ('7', '10', '11', '12') AND change_qty < 0),
                   ' / ',
                   (SELECT COUNT(*) FROM wms_inventory_log
                     WHERE deleted = 0 AND source_type = 'sale_order'
                       AND change_type = '15' AND change_qty < 0)))
) t ORDER BY ord;

-- ------------------------------------------------------------
-- 1) wms_inventory：批次维度、可用量列、有效期与来源供应商
-- ------------------------------------------------------------
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''批次号，空为未分批（历史行与不记批次的手工入库）'' AFTER `product_id`',
        'SELECT ''SKIP：wms_inventory.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD COLUMN `available_qty` decimal(10, 2) NOT NULL DEFAULT 0.00 COMMENT ''可用数量 = 数量 − 在途占用，出库与调拨按此校验'' AFTER `locked_qty`',
        'SELECT ''SKIP：wms_inventory.available_qty 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'available_qty');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD COLUMN `production_date` date NULL DEFAULT NULL COMMENT ''生产日期，批次入库时记录'' AFTER `unit_cost`',
        'SELECT ''SKIP：wms_inventory.production_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'production_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''有效期至，FEFO 按此升序消费，空值排最后'' AFTER `production_date`',
        'SELECT ''SKIP：wms_inventory.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD COLUMN `supplier_id` bigint NULL DEFAULT NULL COMMENT ''入库来源供应商，供批次追溯'' AFTER `expiry_date`',
        'SELECT ''SKIP：wms_inventory.supplier_id 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'supplier_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 生成列只参与唯一索引，实体不映射；历史行 batch_no 为 NULL，batch_key 落成空串
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD COLUMN `batch_key` varchar(50) GENERATED ALWAYS AS (IFNULL(`batch_no`, '''')) STORED COMMENT ''批次归一键(NULL→空串)，供唯一索引使用''',
        'SELECT ''SKIP：wms_inventory.batch_key 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND COLUMN_NAME = 'batch_key');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 唯一索引重建：没有该索引就建，旧口径（缺 batch_key）先删后建，已含批次则跳过
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD UNIQUE INDEX `uk_inventory`(`warehouse_id` ASC, `product_id` ASC, `batch_key` ASC, (IF(`deleted` = 0, 0, NULL)))',
        IF(SUM(`COLUMN_NAME` = 'batch_key') > 0,
           'SELECT ''SKIP：uk_inventory 已含 batch_key'' AS skip_note',
           'ALTER TABLE `wms_inventory` DROP INDEX `uk_inventory`, ADD UNIQUE INDEX `uk_inventory`(`warehouse_id` ASC, `product_id` ASC, `batch_key` ASC, (IF(`deleted` = 0, 0, NULL)))'))
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND INDEX_NAME = 'uk_inventory');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory` ADD INDEX `idx_expiry`(`expiry_date` ASC)',
        'SELECT ''SKIP：wms_inventory.idx_expiry 已存在'' AS skip_note')
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory' AND INDEX_NAME = 'idx_expiry');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 存量行可用量回填：只改与现算值不一致的行，重跑不重复更新
UPDATE `wms_inventory`
SET `available_qty` = `quantity` - `locked_qty`
WHERE `deleted` = 0 AND `available_qty` <> `quantity` - `locked_qty`;

-- ------------------------------------------------------------
-- 2) wms_inventory_log：批次快照、恢复凭证与对账维度
-- ------------------------------------------------------------
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''批次号快照'' AFTER `unit`',
        'SELECT ''SKIP：wms_inventory_log.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `production_date` date NULL DEFAULT NULL COMMENT ''生产日期快照'' AFTER `batch_no`',
        'SELECT ''SKIP：wms_inventory_log.production_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'production_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''有效期快照'' AFTER `production_date`',
        'SELECT ''SKIP：wms_inventory_log.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `supplier_id` bigint NULL DEFAULT NULL COMMENT ''原供应商快照'' AFTER `expiry_date`',
        'SELECT ''SKIP：wms_inventory_log.supplier_id 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'supplier_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `source_item_id` bigint NULL DEFAULT NULL COMMENT ''来源单据明细ID；出库流水指向原明细，退货按此回到原批次'' AFTER `source_no`',
        'SELECT ''SKIP：wms_inventory_log.source_item_id 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'source_item_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `restored_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT ''该流水已恢复数量；NULL 表示历史行额度未核实，0 表示有明细可恢复但尚未恢复'' AFTER `source_item_id`',
        'SELECT ''SKIP：wms_inventory_log.restored_qty 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'restored_qty');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `original_log_id` bigint NULL DEFAULT NULL COMMENT ''恢复关联的原出库流水ID'' AFTER `restored_qty`',
        'SELECT ''SKIP：wms_inventory_log.original_log_id 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'original_log_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `restore_action_id` bigint NULL DEFAULT NULL COMMENT ''恢复动作ID，与 original_log_id 组成同一动作唯一约束'' AFTER `original_log_id`',
        'SELECT ''SKIP：wms_inventory_log.restore_action_id 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'restore_action_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD COLUMN `batch_key` varchar(50) GENERATED ALWAYS AS (IFNULL(`batch_no`, '''')) VIRTUAL COMMENT ''批次归一键(NULL→空串)，对账维度索引用''',
        'SELECT ''SKIP：wms_inventory_log.batch_key 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND COLUMN_NAME = 'batch_key');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD UNIQUE INDEX `uk_restore_log_action`(`original_log_id` ASC, `restore_action_id` ASC)',
        'SELECT ''SKIP：wms_inventory_log.uk_restore_log_action 已存在'' AS skip_note')
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND INDEX_NAME = 'uk_restore_log_action');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD INDEX `idx_restore_source`(`source_type` ASC, `source_id` ASC, `source_item_id` ASC, `id` ASC)',
        'SELECT ''SKIP：wms_inventory_log.idx_restore_source 已存在'' AS skip_note')
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND INDEX_NAME = 'idx_restore_source');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inventory_log` ADD INDEX `idx_inv_log_dim`(`warehouse_id` ASC, `product_id` ASC, `batch_key` ASC, `id` ASC)',
        'SELECT ''SKIP：wms_inventory_log.idx_inv_log_dim 已存在'' AS skip_note')
    FROM information_schema.STATISTICS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log' AND INDEX_NAME = 'idx_inv_log_dim');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 3) wms_stock_restore_action：原批次恢复动作凭证
--    action_key 取「来源类型:来源ID:来源明细ID:动作类型」由业务层拼，
--    同一动作重放时唯一键冲突即视为已恢复，不再二次回补库存
-- ------------------------------------------------------------
CREATE TABLE IF NOT EXISTS `wms_stock_restore_action` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `action_key` varchar(160) COLLATE utf8mb4_bin NOT NULL COMMENT '业务恢复动作唯一键',
  `source_type` varchar(50) NOT NULL COMMENT '恢复来源单据类型：wms_outbound_order/sale_order',
  `source_id` bigint NOT NULL COMMENT '恢复来源单据ID',
  `source_no` varchar(50) NOT NULL COMMENT '恢复来源单据编号',
  `source_item_id` bigint NOT NULL COMMENT '恢复来源单据明细ID',
  `requested_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '请求恢复数量；NULL 表示恢复该明细全部剩余额度',
  `restored_qty` decimal(10, 2) NULL DEFAULT NULL COMMENT '实际恢复数量；NULL 表示未完成，0 表示确无出库可恢复',
  `create_time` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE INDEX `uk_restore_action`(`action_key` ASC),
  INDEX `idx_restore_order`(`source_type` ASC, `source_id` ASC, `source_item_id` ASC)
) ENGINE = InnoDB CHARACTER SET = utf8mb4 COLLATE = utf8mb4_general_ci COMMENT = '原出库恢复动作凭证' ROW_FORMAT = DYNAMIC;

-- ------------------------------------------------------------
-- 4) 单据明细：收货落批次与效期，出入库/盘点记录批次快照
-- ------------------------------------------------------------
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `receiving_item` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''批次号，收货入库时由系统按入库单号生成'' AFTER `unit`',
        'SELECT ''SKIP：receiving_item.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'receiving_item' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `receiving_item` ADD COLUMN `production_date` date NULL DEFAULT NULL COMMENT ''生产日期，门店可选填'' AFTER `batch_no`',
        'SELECT ''SKIP：receiving_item.production_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'receiving_item' AND COLUMN_NAME = 'production_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `receiving_item` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''有效期至，按生产日期+商品保质期推算'' AFTER `production_date`',
        'SELECT ''SKIP：receiving_item.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'receiving_item' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inbound_item` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''批次号快照'' AFTER `unit`',
        'SELECT ''SKIP：wms_inbound_item.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inbound_item' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inbound_item` ADD COLUMN `production_date` date NULL DEFAULT NULL COMMENT ''生产日期快照'' AFTER `batch_no`',
        'SELECT ''SKIP：wms_inbound_item.production_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inbound_item' AND COLUMN_NAME = 'production_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_inbound_item` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''有效期快照'' AFTER `production_date`',
        'SELECT ''SKIP：wms_inbound_item.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inbound_item' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_outbound_item` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''批次号快照；跨批次出库时按批次拆行'' AFTER `unit`',
        'SELECT ''SKIP：wms_outbound_item.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_outbound_item' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_outbound_item` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''有效期快照'' AFTER `batch_no`',
        'SELECT ''SKIP：wms_outbound_item.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_outbound_item' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_stocktake_item` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''批次号快照；批次盘点按行清点'' AFTER `unit`',
        'SELECT ''SKIP：wms_stocktake_item.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_item' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_stocktake_item` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''有效期快照'' AFTER `batch_no`',
        'SELECT ''SKIP：wms_stocktake_item.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stocktake_item' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 5) 主数据：商品保质期与仓库临期预警窗口
-- ------------------------------------------------------------
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `product` ADD COLUMN `valid_days` int NULL DEFAULT NULL COMMENT ''保质期天数，为空表示不按批次管理效期'' AFTER `reference_price`',
        'SELECT ''SKIP：product.valid_days 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'product' AND COLUMN_NAME = 'valid_days');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_warehouse` ADD COLUMN `expiry_warn_days` int NOT NULL DEFAULT 30 COMMENT ''临期预警提前天数，0 表示不预警'' AFTER `status`',
        'SELECT ''SKIP：wms_warehouse.expiry_warn_days 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_warehouse' AND COLUMN_NAME = 'expiry_warn_days');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- 存量仓库由 ADD COLUMN 的 DEFAULT 30 直接补上，无需再 UPDATE

-- ------------------------------------------------------------
-- 6) 管理端菜单：临期预警页（排在全盘/调拨之后、库存流水之前）
-- ------------------------------------------------------------
UPDATE `sys_menu` SET deleted = 0, status = '0', update_time = NOW()
WHERE `menu_code` = 'wms' AND deleted = 1;

SET @wms_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'wms' AND `deleted` = 0 LIMIT 1);

SELECT IF(@wms_dir_id IS NULL,
          'SKIP：没有 deleted=0 的仓储目录，临期预警菜单未写入，请重新导入 supply_chain.sql',
          CONCAT('OK：仓储目录 menu_id = ', @wms_dir_id)) AS step_6_parent_check;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @wms_dir_id, '临期预警', 'wms_expiry', 'menu', NULL, 'AlarmClock', '/wms/expiry', 'wms/expiry/index', 'wmsExpiry:view',
       6, '0', '0', '按批次有效期预警，先进先出提醒', NOW(), NOW(), 0
FROM DUAL WHERE @wms_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET parent_id = IFNULL(@wms_dir_id, parent_id),
    menu_name = '临期预警', icon = 'AlarmClock', path = '/wms/expiry', component = 'wms/expiry/index',
    permission = 'wmsExpiry:view', sort_order = 6, visible = '0', status = '0',
    remark = '按批次有效期预警，先进先出提醒', deleted = 0, update_time = NOW()
WHERE `menu_code` = 'wms_expiry' AND @wms_dir_id IS NOT NULL;

-- 临期预警插在调拨单之后，库存流水顺延一位
UPDATE `sys_menu` SET sort_order = 7, update_time = NOW()
WHERE deleted = 0 AND `menu_code` = 'wms_inventory_log' AND sort_order < 7;

INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.id, m.id FROM `sys_role` r
JOIN `sys_menu` m ON m.deleted = 0 AND m.`menu_code` = 'wms_expiry'
WHERE r.id IN (1, 2);

-- ------------------------------------------------------------
-- 7) 存量出库流水回填恢复额度
--    只回填能一一对应的明细：同一单据同一商品有多行时不猜，留 NULL 由人工核实。
--    真实出库类型（7/10/11/12/15）才有额度；盘亏、调拨出、作废回滚不是该明细的出库，
--    不参与恢复，保持 NULL
-- ------------------------------------------------------------
UPDATE `wms_inventory_log` l
JOIN (
    SELECT oi.outbound_id AS source_id, oi.product_id, MIN(oi.id) AS source_item_id
    FROM `wms_outbound_item` oi
    WHERE oi.deleted = 0
    GROUP BY oi.outbound_id, oi.product_id
    HAVING COUNT(*) = 1
) m ON m.source_id = l.source_id AND m.product_id = l.product_id
SET l.source_item_id = m.source_item_id, l.restored_qty = 0
WHERE l.deleted = 0
  AND l.source_type = 'wms_outbound_order'
  AND l.change_type IN ('7', '10', '11', '12')
  AND l.change_qty < 0
  AND l.source_item_id IS NULL;

UPDATE `wms_inventory_log` l
JOIN (
    SELECT si.order_id AS source_id, si.product_id, MIN(si.id) AS source_item_id
    FROM `sale_order_item` si
    WHERE si.deleted = 0
    GROUP BY si.order_id, si.product_id
    HAVING COUNT(*) = 1
) m ON m.source_id = l.source_id AND m.product_id = l.product_id
SET l.source_item_id = m.source_item_id, l.restored_qty = 0
WHERE l.deleted = 0
  AND l.source_type = 'sale_order'
  AND l.change_type = '15'
  AND l.change_qty < 0
  AND l.source_item_id IS NULL;

-- ------------------------------------------------------------
-- 8) 落库结果自检
-- ------------------------------------------------------------
SELECT '库存可用量≠数量−占用的行数（应为 0）' AS item,
       (SELECT COUNT(*) FROM `wms_inventory`
         WHERE deleted = 0 AND `available_qty` <> `quantity` - `locked_qty`) AS cnt,
       IF((SELECT COUNT(*) FROM `wms_inventory`
            WHERE deleted = 0 AND `available_qty` <> `quantity` - `locked_qty`) = 0,
          'OK', '重跑第 1 节回填段')
UNION ALL
SELECT '分批次对账不平的仓库/商品/批次组合数（应为 0）',
       (SELECT COUNT(*) FROM (
            SELECT v.warehouse_id, v.product_id, v.batch_key,
                   v.quantity, IFNULL(SUM(l.change_qty), 0) AS log_sum
            FROM `wms_inventory` v
            LEFT JOIN `wms_inventory_log` l
                   ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id
                  AND l.product_id = v.product_id AND l.batch_key = v.batch_key
            WHERE v.deleted = 0
            GROUP BY v.warehouse_id, v.product_id, v.batch_key, v.quantity
            HAVING v.quantity <> log_sum) x),
       IF((SELECT COUNT(*) FROM (
            SELECT v.warehouse_id, v.product_id, v.batch_key, v.quantity,
                   IFNULL(SUM(l.change_qty), 0) AS log_sum
            FROM `wms_inventory` v
            LEFT JOIN `wms_inventory_log` l
                   ON l.deleted = 0 AND l.warehouse_id = v.warehouse_id
                  AND l.product_id = v.product_id AND l.batch_key = v.batch_key
            WHERE v.deleted = 0
            GROUP BY v.warehouse_id, v.product_id, v.batch_key, v.quantity
            HAVING v.quantity <> log_sum) x) = 0,
          'OK', '账实不平，先查 idx_inv_log_dim 维度上的流水')
UNION ALL
SELECT '已回填来源明细但恢复额度为空的流水（应为 0）',
       (SELECT COUNT(*) FROM `wms_inventory_log`
         WHERE deleted = 0 AND `source_item_id` IS NOT NULL AND `restored_qty` IS NULL),
       IF((SELECT COUNT(*) FROM `wms_inventory_log`
            WHERE deleted = 0 AND `source_item_id` IS NOT NULL AND `restored_qty` IS NULL) = 0,
          'OK', '第 7 节未覆盖，需手工核实')
UNION ALL
SELECT '额度未核实的出库流水（只提示，不阻断）',
       (SELECT COUNT(*) FROM `wms_inventory_log`
         WHERE deleted = 0 AND `change_qty` < 0
           AND `source_type` IN ('wms_outbound_order', 'sale_order')
           AND `change_type` IN ('7', '10', '11', '12', '15')
           AND `source_item_id` IS NULL),
       'INFO：同一单据同一商品有多行明细或明细已被删除，无法自动对应；相关作废只冲数量，不回原批次'
UNION ALL
SELECT 'wms_inventory 批次相关列数（应为 6：batch_no/available_qty/production_date/expiry_date/supplier_id/batch_key）',
       (SELECT COUNT(*) FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory'
           AND COLUMN_NAME IN ('batch_no', 'available_qty', 'production_date', 'expiry_date', 'supplier_id', 'batch_key')),
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory'
              AND COLUMN_NAME IN ('batch_no', 'available_qty', 'production_date', 'expiry_date', 'supplier_id', 'batch_key')) = 6,
          'OK', '重跑第 1 节')
UNION ALL
SELECT 'wms_inventory_log 恢复相关列数（应为 6：source_item_id/restored_qty/original_log_id/restore_action_id/batch_no/batch_key）',
       (SELECT COUNT(*) FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
           AND COLUMN_NAME IN ('source_item_id', 'restored_qty', 'original_log_id', 'restore_action_id', 'batch_no', 'batch_key')),
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory_log'
              AND COLUMN_NAME IN ('source_item_id', 'restored_qty', 'original_log_id', 'restore_action_id', 'batch_no', 'batch_key')) = 6,
          'OK', '重跑第 2 节')
UNION ALL
SELECT '恢复动作凭证表（应为 1）',
       (SELECT COUNT(*) FROM information_schema.TABLES
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stock_restore_action'),
       IF((SELECT COUNT(*) FROM information_schema.TABLES
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_stock_restore_action') = 1,
          'OK', '重跑第 3 节')
UNION ALL
SELECT '临期预警菜单与角色授权（菜单 1 行 + 授权 2 行）',
       (SELECT CONCAT(
            (SELECT COUNT(*) FROM `sys_menu` WHERE deleted = 0 AND `menu_code` = 'wms_expiry'), ' + ',
            (SELECT COUNT(*) FROM `sys_role_menu` rm
               JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
              WHERE rm.role_id IN (1, 2) AND m.`menu_code` = 'wms_expiry'))),
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE deleted = 0 AND `menu_code` = 'wms_expiry') = 1
          AND (SELECT COUNT(*) FROM `sys_role_menu` rm
                 JOIN `sys_menu` m ON m.id = rm.menu_id AND m.deleted = 0
                WHERE rm.role_id IN (1, 2) AND m.`menu_code` = 'wms_expiry') = 2,
          'OK', '重跑第 6 节');

-- ------------------------------------------------------------
-- 9) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- 批次库存分布
-- SELECT warehouse_id, product_id, batch_no, expiry_date, quantity, available_qty
-- FROM wms_inventory WHERE deleted = 0 AND batch_no IS NOT NULL ORDER BY expiry_date IS NULL, expiry_date;
-- 临期与过期批次（数量 > 0）
-- SELECT warehouse_id, product_id, batch_no, expiry_date, quantity
-- FROM wms_inventory WHERE deleted = 0 AND quantity > 0 AND expiry_date IS NOT NULL
--  AND expiry_date <= DATE_ADD(CURDATE(), INTERVAL 30 DAY) ORDER BY expiry_date;
-- 可恢复额度剩余
-- SELECT l.id, l.source_type, l.source_id, l.source_item_id, l.batch_no,
--        ABS(l.change_qty) - IFNULL(l.restored_qty, 0) AS remain_qty
-- FROM wms_inventory_log l
-- WHERE l.deleted = 0 AND l.restored_qty IS NOT NULL AND ABS(l.change_qty) > l.restored_qty;
-- ============================================================
-- 十一期补丁：调拨批次流转，调拨明细记录实际搬运的批次
--   1) 审核调出时按先到期先出消耗调出仓批次，跨批次会把一条调拨明细拆成多行，
--      首行沿用原明细，其余批次插入子行；调入仓落到同一批次并携带生产日期/有效期/供应商，
--      批次与成本随货走
--   2) 在途占用按批次登记、按批次释放：先入后出时若不指定批次，
--      FEFO 可能锁住调入仓既有库存，收货解锁也会从别的批次释放
--   3) 历史调拨明细批次列为空，表示未分批或拆行前单据，展示为空、解锁按先到期先出兜底
-- 脚本幂等：加列查 information_schema，重复执行只输出 SKIP
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：只报状态不中断
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '调拨明细表与调拨单表' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('wms_transfer_order', 'wms_transfer_item')) = 2,
              'OK', 'MISSING：请重新导入 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, '库存批次列（wms_inventory.batch_no）',
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_inventory'
                  AND COLUMN_NAME = 'batch_no'),
              'OK', 'MISSING：请重新导入 supply_chain.sql')
) t ORDER BY ord;

-- ------------------------------------------------------------
-- 1) wms_transfer_item：实际调拨批次快照
-- ------------------------------------------------------------
SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_transfer_item` ADD COLUMN `batch_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NULL DEFAULT NULL COMMENT ''实际调拨批次；空为未分批或拆行前单据'' AFTER `unit`',
        'SELECT ''SKIP：wms_transfer_item.batch_no 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item' AND COLUMN_NAME = 'batch_no');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_transfer_item` ADD COLUMN `production_date` date NULL DEFAULT NULL COMMENT ''批次生产日期快照'' AFTER `batch_no`',
        'SELECT ''SKIP：wms_transfer_item.production_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item' AND COLUMN_NAME = 'production_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_transfer_item` ADD COLUMN `expiry_date` date NULL DEFAULT NULL COMMENT ''批次有效期快照，调入仓按同一效期落账'' AFTER `production_date`',
        'SELECT ''SKIP：wms_transfer_item.expiry_date 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item' AND COLUMN_NAME = 'expiry_date');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @ddl = (
    SELECT IF(COUNT(*) = 0,
        'ALTER TABLE `wms_transfer_item` ADD COLUMN `supplier_id` bigint NULL DEFAULT NULL COMMENT ''批次原供应商快照，供调入仓批次追溯'' AFTER `expiry_date`',
        'SELECT ''SKIP：wms_transfer_item.supplier_id 已存在'' AS skip_note')
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item' AND COLUMN_NAME = 'supplier_id');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2) 落库结果自检
-- ------------------------------------------------------------
SELECT 'wms_transfer_item 批次相关列数（应为 4：batch_no/production_date/expiry_date/supplier_id）' AS item,
       (SELECT COUNT(*) FROM information_schema.COLUMNS
         WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item'
           AND COLUMN_NAME IN ('batch_no', 'production_date', 'expiry_date', 'supplier_id')) AS cnt,
       IF((SELECT COUNT(*) FROM information_schema.COLUMNS
            WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'wms_transfer_item'
              AND COLUMN_NAME IN ('batch_no', 'production_date', 'expiry_date', 'supplier_id')) = 4,
          'OK', '重跑第 1 节')
UNION ALL
SELECT '待审核调拨明细数（审核后按批次拆行，历史已完成单据保持空批次）',
       (SELECT COUNT(*) FROM `wms_transfer_item` i
          JOIN `wms_transfer_order` o ON o.id = i.transfer_id AND o.deleted = 0
         WHERE i.deleted = 0 AND o.status = '0'),
       'INFO：审核时若调出仓同一商品有多个批次，明细行数会增加';

-- ------------------------------------------------------------
-- 3) 校验（执行后手工核对，注释状态）
-- ------------------------------------------------------------
-- 拆行后的调拨明细批次分布
-- SELECT i.transfer_id, i.product_id, i.batch_no, i.expiry_date, i.transfer_qty
-- FROM wms_transfer_item i
-- WHERE i.deleted = 0 AND i.batch_no IS NOT NULL ORDER BY i.transfer_id, i.id;
-- ============================================================
-- 单店版：系统账号、门店资料与角色权限收敛
--   1) sys_user 增加 notification_enabled，门店端通知偏好统一读系统账号
--   2) 存量 store_account 并入 sys_user（角色 STORE_MGR），门店账号表只留历史
--   3) 退役门店管理相关菜单与调拨：单店只有一家门店，调拨天然无调入门店
--   4) 新增「门店资料」单记录页与维护动作码，替代门店列表
--   5) 角色 3 收敛为单店运营权限：库存/销售/要货/补货，不含审核、成本、报表、财务
-- 脚本幂等：列按 information_schema 判断，菜单按 menu_code 定位，授权主键去重
-- ============================================================

SET NAMES utf8mb4;

-- ------------------------------------------------------------
-- 0) 依赖自检：只报状态不中断
-- ------------------------------------------------------------
SELECT dependency, status FROM (
    SELECT 1 AS ord, '基础表（sys_user/sys_role/sys_menu/sys_role_menu/store/store_account）' AS dependency,
           IF((SELECT COUNT(*) FROM information_schema.TABLES
                WHERE TABLE_SCHEMA = DATABASE()
                  AND TABLE_NAME IN ('sys_user', 'sys_role', 'sys_menu', 'sys_role_menu',
                                     'store', 'store_account')) = 6,
              'OK', 'MISSING：先执行单店基线 supply_chain.sql') AS status
    UNION ALL
    SELECT 2, 'sys_menu 的 menu_code 唯一索引（幂等种子依赖它）',
           IF(EXISTS(SELECT 1 FROM information_schema.STATISTICS
                WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_menu'
                  AND INDEX_NAME = 'uk_menu_code'),
              'OK', 'MISSING：基线库缺少 uk_menu_code 索引，请重新导入 supply_chain.sql')
    UNION ALL
    SELECT 3, '单店基线（库中门店应只有 1 家）',
           IF((SELECT COUNT(*) FROM `store` WHERE deleted = 0) = 1,
              'OK', 'WARN：门店数不是 1，请确认已使用单店基线库')
    UNION ALL
    SELECT 4, '基础档案目录（menu_code = basic）',
           IF(EXISTS(SELECT 1 FROM `sys_menu` WHERE menu_code = 'basic' AND deleted = 0),
              'OK', 'MISSING：门店资料菜单没有父级，路由不会注册')
    UNION ALL
    SELECT 5, '仓储/销售目录与补货菜单（角色 3 授权的定位对象）',
           IF((SELECT COUNT(*) FROM `sys_menu`
                WHERE menu_code IN ('wms', 'sales', 'replenishment') AND deleted = 0) = 3,
              'OK', 'MISSING：请重新导入 supply_chain.sql')
) d ORDER BY ord;

-- ------------------------------------------------------------
-- 1) 系统账号通知开关：口径与 SysUser 一致（0-开启 1-关闭），缺省开启
-- ------------------------------------------------------------
SET @has_user_table = (SELECT COUNT(*) FROM information_schema.TABLES
                       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user');
SET @ddl = IF(@has_user_table = 0,
  'SELECT ''SKIP：sys_user 不存在，跳过 notification_enabled'' AS step_1_notification_enabled',
  IF((SELECT COUNT(*) FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user'
         AND COLUMN_NAME = 'notification_enabled') = 0,
     'ALTER TABLE `sys_user` ADD COLUMN `notification_enabled` varchar(32) NULL DEFAULT ''0'' '
       'COMMENT ''消息通知开关：0-开启（默认开启） 1-关闭'' AFTER `status`',
     'SELECT ''SKIP：sys_user.notification_enabled 已存在'' AS step_1_notification_enabled'));
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- ------------------------------------------------------------
-- 2) 门店账号并入系统用户
--    单店版不再区分门店账号，原账号按同一套凭据升为系统账号，角色为 STORE_MGR；
--    uk_username 含 IF(deleted=0,0,NULL)，逻辑删除的同名行不占键，按活动行判重即可
-- ------------------------------------------------------------
INSERT INTO `sys_user`
    (`username`, `password`, `real_name`, `phone`, `email`, `role_id`, `status`,
     `notification_enabled`, `create_time`, `update_time`, `deleted`)
SELECT a.`account`, a.`password`, IFNULL(a.`contact_name`, a.`account`), a.`contact_phone`, NULL,
       r.`id`, IFNULL(a.`status`, '0'), '0', IFNULL(a.`create_time`, NOW()), NOW(), 0
FROM `store_account` a
JOIN `sys_role` r ON r.`role_code` = 'STORE_MGR' AND r.`deleted` = 0
WHERE a.`deleted` = 0
  AND a.`account` IS NOT NULL
  AND NOT EXISTS (SELECT 1 FROM `sys_user` u WHERE u.`username` = a.`account` AND u.`deleted` = 0);

SELECT CONCAT('门店账号并入系统用户：本次新增 ', ROW_COUNT(), ' 个账号') AS step_2_merged;

-- ------------------------------------------------------------
-- 3) 退役门店管理相关菜单与调拨
--    单店版不再维护门店基数与门店账号；调拨需要调出/调入门店两家，
--    单店只有一家，调拨单在业务上不可成立，相关菜单一并退役
--    sys_role_menu 只有硬删与 FK 级联，软删菜单不会带走授权，这里显式清理
-- ------------------------------------------------------------
DELETE rm FROM `sys_role_menu` rm
JOIN `sys_menu` m ON m.`id` = rm.`menu_id`
WHERE m.`menu_code` IN ('store', 'store_detail', 'store_edit', 'store_account_edit',
                         'wms_transfer', 'wms_transfer_create', 'wms_transfer_audit', 'wms_transfer_cancel');

UPDATE `sys_menu`
SET `deleted` = 1, `update_time` = NOW()
WHERE `menu_code` IN ('store', 'store_detail', 'store_edit', 'store_account_edit',
                      'wms_transfer', 'wms_transfer_create', 'wms_transfer_audit', 'wms_transfer_cancel')
  AND `deleted` = 0;

-- ------------------------------------------------------------
-- 4) 门店资料：基础档案下的单记录页与维护动作码
-- ------------------------------------------------------------
SET @basic_dir_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'basic' AND `deleted` = 0 LIMIT 1);
SELECT IF(@basic_dir_id IS NULL,
          'SKIP：基础档案目录不存在，门店资料菜单未写入',
          CONCAT('OK：基础档案目录 menu_id = ', @basic_dir_id)) AS step_4_parent_check;

-- uk_menu_code 不含 deleted：曾被逻辑删除的动作码仍占着键，先就地复活再补新增
UPDATE `sys_menu`
SET `deleted` = 0, `status` = '0', `update_time` = NOW()
WHERE `menu_code` = 'store_profile' AND `deleted` = 1;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @basic_dir_id, '门店资料', 'store_profile', 'menu', NULL, 'OfficeBuilding', '/store/profile',
       'store/profile/index', 'store:profile:view', 2, '0', '0',
       '单店版门店基本信息与联系方式维护', NOW(), NOW(), 0
FROM DUAL WHERE @basic_dir_id IS NOT NULL;

UPDATE `sys_menu`
SET `parent_id` = IFNULL(@basic_dir_id, `parent_id`), `menu_name` = '门店资料', `menu_type` = 'menu',
    `icon` = 'OfficeBuilding', `path` = '/store/profile', `component` = 'store/profile/index',
    `permission` = 'store:profile:view', `sort_order` = 2, `visible` = '0', `status` = '0',
    `remark` = '单店版门店基本信息与联系方式维护', `deleted` = 0, `update_time` = NOW()
WHERE `menu_code` = 'store_profile';

SET @store_profile_id = (SELECT `id` FROM `sys_menu` WHERE `menu_code` = 'store_profile' AND `deleted` = 0 LIMIT 1);

UPDATE `sys_menu`
SET `parent_id` = IFNULL(@store_profile_id, `parent_id`), `menu_type` = 'button', `visible` = '1',
    `status` = '0', `deleted` = 0, `update_time` = NOW()
WHERE `menu_code` = 'store_profile_edit' AND `deleted` = 1;

INSERT IGNORE INTO `sys_menu`
    (`parent_id`, `menu_name`, `menu_code`, `menu_type`, `module`, `icon`, `path`, `component`, `permission`,
     `sort_order`, `visible`, `status`, `remark`, `create_time`, `update_time`, `deleted`)
SELECT @store_profile_id, '维护门店资料', 'store_profile_edit', 'button', NULL, NULL, NULL, NULL,
       'store:profile:edit', 10, '1', '0', '门店资料-保存基本信息', NOW(), NOW(), 0
FROM DUAL WHERE @store_profile_id IS NOT NULL;

-- ------------------------------------------------------------
-- 5) 角色授权
-- ------------------------------------------------------------
-- 5.1 角色 3 的定位：门店不再是「只读看数」，改为单店日常运营
UPDATE `sys_role`
SET `description` = '单店日常运营：库存、销售、要货与补货，不含审核、成本与财务',
    `update_time` = NOW()
WHERE `role_code` = 'STORE_MGR' AND `deleted` = 0;

-- 5.2 门店资料：超级管理员、采购运营、门店运营都可查看与维护
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id`
FROM `sys_role` r
JOIN `sys_menu` m ON m.`deleted` = 0 AND m.`menu_code` IN ('store_profile', 'store_profile_edit')
WHERE r.`role_code` IN ('SUPER_ADMIN', 'PURCHASE_OP', 'STORE_MGR') AND r.`deleted` = 0;

-- 5.3 角色 3 的运营菜单：采购管理只放要货查看，仓储不含成本，销售不含毛利报表
--     动作码只给建单/作废/导入/补货操作，审核类留给管理员与采购运营
INSERT IGNORE INTO `sys_role_menu` (`role_id`, `menu_id`)
SELECT r.`id`, m.`id`
FROM `sys_role` r
JOIN `sys_menu` m ON m.`deleted` = 0
 AND m.`menu_code` IN (
    -- 目录与页面
    'purchase', 'basic', 'wms', 'sales',
    'purchase_request', 'product_list', 'replenishment', 'store_profile',
    'wms_inventory', 'wms_inbound', 'wms_inventory_log', 'wms_outbound',
    'wms_stocktake', 'wms_expiry',
    'sale_order', 'sale_return',
    -- 动作码
    'replenishment_generate', 'replenishment_ignore', 'replenishment_policy',
    'wms_inbound_cancel', 'wms_outbound_create', 'wms_outbound_cancel',
    'wms_stocktake_create', 'wms_stocktake_cancel',
    'sale_order_create', 'sale_order_import', 'sale_order_cancel',
    'sale_return_create', 'sale_return_cancel',
    'store_profile_edit'
 )
WHERE r.`role_code` = 'STORE_MGR' AND r.`deleted` = 0;

-- ------------------------------------------------------------
-- 6) 落库结果自检
-- ------------------------------------------------------------
SELECT item, status FROM (
    SELECT 1 AS ord, '系统用户通知列' AS item,
           IF(EXISTS(SELECT 1 FROM information_schema.COLUMNS
                      WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'sys_user'
                        AND COLUMN_NAME = 'notification_enabled'),
              'OK', 'MISSING：重跑第 1 节') AS status
UNION ALL
SELECT 2, '活动门店数（应为 1）',
       IF((SELECT COUNT(*) FROM `store` WHERE deleted = 0) = 1,
          'OK', 'CHECK：门店数不是 1')
UNION ALL
SELECT 3, '门店账号未并入系统用户的行数（应为 0）',
       IF((SELECT COUNT(*) FROM `store_account` a
            WHERE a.`deleted` = 0 AND a.`account` IS NOT NULL
              AND NOT EXISTS (SELECT 1 FROM `sys_user` u
                              WHERE u.`username` = a.`account` AND u.`deleted` = 0)) = 0,
          'OK', '重跑第 2 节')
UNION ALL
SELECT 4, '退役菜单为已删除（应为 8）',
       IF((SELECT COUNT(*) FROM `sys_menu`
            WHERE `menu_code` IN ('store', 'store_detail', 'store_edit', 'store_account_edit',
                                  'wms_transfer', 'wms_transfer_create', 'wms_transfer_audit',
                                  'wms_transfer_cancel')
              AND `deleted` = 1) = 8,
          'OK', '重跑第 3 节')
UNION ALL
SELECT 5, '退役菜单的角色授权（应为 0 行）',
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_menu` m ON m.`id` = rm.`menu_id`
           WHERE m.`menu_code` IN ('store', 'store_detail', 'store_edit', 'store_account_edit',
                                   'wms_transfer', 'wms_transfer_create', 'wms_transfer_audit',
                                   'wms_transfer_cancel')) = 0,
          'OK', '重跑第 3 节')
UNION ALL
SELECT 6, '门店资料菜单（应为 1）',
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE `menu_code` = 'store_profile' AND `deleted` = 0) = 1,
          'OK', '重跑第 4 节')
UNION ALL
SELECT 7, '门店资料动作码（应为 1）',
       IF((SELECT COUNT(*) FROM `sys_menu` WHERE `menu_code` = 'store_profile_edit' AND `deleted` = 0) = 1,
          'OK', '重跑第 4 节')
UNION ALL
SELECT 8, '角色 3 运营授权（应为 30 行）',
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_role` r ON r.`id` = rm.`role_id` AND r.`role_code` = 'STORE_MGR'
            JOIN `sys_menu` m ON m.`id` = rm.`menu_id` AND m.`deleted` = 0
           WHERE m.`menu_code` IN (
              'purchase', 'basic', 'wms', 'sales',
              'purchase_request', 'product_list', 'replenishment', 'store_profile',
              'wms_inventory', 'wms_inbound', 'wms_inventory_log', 'wms_outbound',
              'wms_stocktake', 'wms_expiry',
              'sale_order', 'sale_return',
              'replenishment_generate', 'replenishment_ignore', 'replenishment_policy',
              'wms_inbound_cancel', 'wms_outbound_create', 'wms_outbound_cancel',
              'wms_stocktake_create', 'wms_stocktake_cancel',
              'sale_order_create', 'sale_order_import', 'sale_order_cancel',
              'sale_return_create', 'sale_return_cancel',
              'store_profile_edit')) = 30,
          'OK', '少于 30 时核对第 5 节授权清单')
UNION ALL
SELECT 9, '角色 3 越权授权（应为 0 行）',
       IF((SELECT COUNT(*) FROM `sys_role_menu` rm
            JOIN `sys_role` r ON r.`id` = rm.`role_id` AND r.`role_code` = 'STORE_MGR'
            JOIN `sys_menu` m ON m.`id` = rm.`menu_id`
           WHERE m.`menu_code` IN (
              'wms_cost', 'sale_report', 'report', 'report_overview',
              'finance_payable', 'finance_bill', 'finance_statement',
              'system', 'supplier', 'supplier_detail', 'inquiry',
              'purchase_order', 'purchase_order_abnormal',
              'purchase_request_audit', 'purchase_order_audit', 'purchase_order_void',
              'wms_outbound_audit', 'wms_stocktake_audit',
              'wms_transfer', 'wms_transfer_create', 'wms_transfer_cancel', 'wms_transfer_audit')) = 0,
          'OK', '检查第 5.3 节的授权清单')
) d ORDER BY ord;
