# 开发指南

面向新贡献者。功能清单、业务规则与迭代规划以根目录 [README.md](README.md) 为准；后端模块速查见 `supply-chain-backend/README.md`。

## 仓库结构

| 路径 | 说明 |
| --- | --- |
| `pom.xml` | Maven 聚合工程，同时作为 BOM 统一管理第三方依赖版本 |
| `supply-chain-backend` | Spring Boot 3 后端，唯一 Maven 子模块 |
| `supply-chain-admin` | Vue 3 + TypeScript + Element Plus 管理后台，pnpm 管理 |
| `supply-chain-app` | uni-app 小程序，包含门店端与供应商端 |
| `docs/database-design.md` | 表关系、关键字段与库存台账、往来台账不变式 |
| `docs/screenshots` | README 使用的截图 |

后端业务代码在 `com.supplychain.module` 下按模块分包：`dashboard`、`dict`、`file`、`finance`、`inquiry`、`product`、`purchase`、`report`、`sales`、`store`、`supplier`、`system`、`wms`；公共能力在 `com.supplychain.common`。

这是单店系统：没有总部与多门店概念，管理后台与小程序共用 `sys_user` 登录，业务数据恒落在一家门店，权限决定谁能看到哪些菜单与操作。供应商端通过 `/api/supplier` 独立登录。

## 环境要求

- JDK 17
- Maven 3.8+
- MySQL 8.0.13+（迁移脚本使用函数索引）
- Redis 6.0+（登录态会话与分布式锁，本地默认 `localhost:6379`）
- Node.js 18+ 与 pnpm（管理后台以 `pnpm-lock.yaml` 为准）
- HBuilderX（运行微信小程序）

## 本地启动

### 数据库

开发环境读取 `application-dev.yml`：`localhost:3306` 的 `gitee_supply_chain_single`；账号默认 `root`，密码不写入仓库，启动前通过 `SPRING_DATASOURCE_PASSWORD` 环境变量提供。库名独立，避免本机共用一个 MySQL 时和其他库互相覆盖。

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS gitee_supply_chain_single DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
mysql -u root -p gitee_supply_chain_single < supply-chain-backend/sql/supply_chain.sql
```

`supply_chain.sql` 是初始化全集：建表 DDL 与种子都在里面，按文件内顺序自上而下执行，导入一次即建好完整库。每段都可重复执行，缺前置数据时输出 `MISSING`/`SKIP` 自检行而不是静默跳过。金额精度收敛这类已定稿的结构期次已并回这份基线，新库导完就是最终精度的列，不需要再补跑历史脚本。`sql/` 下另有 `2026-12-13-wms-batch-reconcile.sql` 只读对账工具，不参与初始化。

后续结构或种子变更以新增 `YYYY-MM-DD-主题.sql` 迁移脚本交付，按文件名排序执行；已执行过的迁移脚本不再修改。新增表或列时先跑迁移再启动新版本后端，否则接口会因缺表缺列报错。

批次口径上线后可用 `supply-chain-backend/sql/2026-12-13-wms-batch-reconcile.sql` 对账：只有 SELECT，不建对象、不挂 compose，核对按批次的账实相等、恢复额度、空批次存量与临期分布。

### Redis

登录态会话与分布式锁都走 Redis，后端启动时建立连接，Redis 不可用时直接启动失败。Sa-Token 的会话数据由 `SaTokenRedisDao` 基于 Redisson 存进 Redis，键统一在 `supply-chain:satoken:` 前缀下（本机 Redis 常被多个项目共用，Sa-Token 默认键只带 token 名，不加前缀会和其他应用互相覆盖）；清空这些键或更换 `database` 会让已签发的 Token 全部失效。本地默认连接 `localhost:6379`、无密码、`database 0`：

```bash
docker run -d --name supply-chain-redis -p 6379:6379 redis:7-alpine
```

### 后端

```bash
cd supply-chain-backend
mvn clean package
java -jar target/supply-chain-backend.jar
```

默认启用 `dev` 配置，端口 `8081`，接口文档 `http://localhost:8081/doc.html`。生产启动追加 `--spring.profiles.active=prod`。

`mvn clean package` 会执行单元测试；只为快速打包时可加 `-DskipTests`，但提交前必须补跑测试。

### 管理后台

```bash
cd supply-chain-admin
pnpm install
pnpm dev
```

访问 `http://localhost:3000`，Vite 已把 `/api` 代理到 `http://localhost:8081`。提交前至少执行 `pnpm typecheck`；发布构建用 `pnpm build`。

### 小程序

用 HBuilderX 打开 `supply-chain-app`，运行到微信小程序模拟器。后端地址由 `VITE_API_BASE_URL` 注入，入口在 `utils/request.js`；未配置时开发环境回退到源码中的本机联调地址，生产构建必须显式注入。正式发布还需在微信公众平台配置 request 合法域名。

## 后端约定

### 包结构

```
module/<模块>/
├── controller/admin|supplier
├── service/ 与 service/impl/
├── mapper/（XML 在 resources/mapper）
├── entity/
├── vo/       # 请求入参
├── dto/      # 响应出参
└── support/  # 无状态计算、校验、事务支撑
```

不是每个模块都有全部目录，新代码就近放入现有分层，不要另起一套结构。

### 接口与数据对象

- 管理端查询入参用 `XxxQueryVO`，写操作入参用 `XxxSaveVO`、`XxxAuditVO` 等；响应统一用 `XxxDTO`，不要把 entity 直接返回给前端。
- 统一返回 `Result<T>`；分页返回 `Result<PageResult<T>>`，分页入参用 `PageParam`，兼容 `page/pageSize` 与 `page/size`，每页上限 100。
- 参数校验使用 `jakarta.validation` 注解并在 Controller 加 `@Valid`；业务失败抛 `BusinessException(errorCode, message)`，由 `GlobalExceptionHandler` 统一转换。
- Controller 加 `@Tag` 与 `@Operation`，保证 `/doc.html` 可读。

### 认证与权限

- 使用 Sa-Token，登录后请求头为 `Authorization: Bearer <token>`；登录态与会话存 Redis，多实例共享，不要改回默认内存 DAO。
- 路由前缀只剩两组：`/api/admin/**` 落在 `sys_user`（管理后台与小程序同一账号），`/api/supplier/**` 落在 `supplier_account`；`EndpointSurfaceScanTest` 拦住门店端前缀回潮。loginId 统一带命名空间（`u_{id}` / `s_{id}`，分隔符不能是冒号——Sa-Token 默认拒绝含 `:` 的 loginId），两张表各自自增、同号是常态，裸数字会让 7 号供应商顶掉 7 号员工的会话或被当成同一个操作人。
- 员工 Token 两端通用，能做什么只看权限码；供应商 Token 与员工 Token 不能互调，判定只看 loginId 前缀（`LoginIdUtil`），不看会话里的 `source`。登录入参的 `client`（`web`/`miniapp`）只做 Sa-Token device 与 `sys_log.source` 归因，不参与授权。
- 取当前账号只走 `LoginUserUtil`：员工ID用 `getUserId`、供应商账号ID用 `getSupplierAccountId`、审计字段用 `getOperatorId`；不要直接 `StpUtil.getLoginIdAsLong()`，也不要按 `source` 分支判权限。`LoginIdNamespaceScanTest` 在构建期拦这两类越界。
- 类级 `@SaCheckPermission` 只兜读接口（`wmsInbound:view`）；写接口必须在方法上另标动作码（`wmsInbound:cancel`、`wmsStocktake:audit`），拿查看码当动作码等于把审核开放给所有能看列表的人。
- 权限链路有三条构建期门禁，缺一处就只在用户点进去时才暴露：`AdminEndpointPermissionScanTest` 拦漏标动作码的管理端写接口（仅登录态自身操作和上传在白名单），`PermissionCodeSeedScanTest` 拦「注解上有码但 `sys_menu` 没种子」和「整页门禁菜单没授超级管理员」，`CostFieldScanTest` 拦「响应带成本字段却既不走抹除、也不声明成本门禁码」。
- 需要审计的写操作加 `@OperationLog(module, operationType, description)`，描述支持 `#{#id}` 形式的 SpEL。
- 不要随意往 `SaTokenConfig` 的公开路径里加接口。

### 数据访问与事务

- MyBatis-Plus：主键自增、逻辑删除字段 `deleted`、下划线转驼峰；复杂 SQL 放 `resources/mapper/**/*.xml`。
- 多表或多行写入加 `@Transactional(rollbackFor = Exception.class)`。
- 并发扣减、状态流转用条件更新、`selectForUpdate` 或唯一索引保证幂等，不要先查后改。
- 分布式锁统一用 `DistributedLock` 的模板方法：锁在事务外获取，锁内开启并提交业务事务，提交后释放；不要在 `@Transactional` 方法内直接加锁。
- 单价用 `decimal(12,4)`，金额用 `decimal(14,2)`，数量用 `decimal(10,2)`；Java 侧统一 `BigDecimal`，写入前先过 `common/util/DecimalScale` 归到列口径，再参与乘算，否则「库里单价 × 数量 = 库里金额」不成立。列口径的完整表述与统计量例外见 `docs/database-design.md`。

### 业务不变量

- 所有库存变动必须走 `InventoryMovementSupport`，禁止直接更新 `wms_inventory`。
- 库存行 `quantity` 必须等于该仓库该商品该批次全部 `wms_inventory_log.change_qty` 之和。
- `wms_inventory.locked_qty` 只承载调拨在途占用；可用量 = `quantity - locked_qty`，出库、调拨、盘点都按可用量校验。
- 批次是库存行的维度：唯一键为 `(warehouse_id, product_id, batch_key)`，`batch_key` 是 `batch_no` 的空值归一键，历史行与不分批的入库落在空批次上；批次号由系统在入库时生成，不支持手工维护、拆批或并批。
- 批次拆行后同一商品在库存里有多行，读取聚合与流水扣减都按批次行，不要退回按商品现算。
- 出库与销售按 FEFO（先到期先出，无有效期排最后）消费，跨批次时按批次拆明细行并逐行写流水；单据明细存批次快照，出入库与盘点记 `batch_no` 与 `expiry_date`，入库另记生产日期，调拨另记生产日期与供应商。
- 成本按批次移动加权，各批次独立均价，跨批次出库按批次逐行记成本金额。
- 退货与作废回到原出库批次：流水 `source_item_id` 指回原单据明细，`restored_qty` 记该行已恢复额度（`NULL` 为未核实的历史行、`0` 为有明细但尚未恢复），`wms_stock_restore_action.action_key` 与流水 `uk_restore_log_action` 保证同一恢复动作重放不二次回补；不能按商品随便挑个批次补回。
- 临期口径：有效期当天仍算可售，只有 `daysToExpiry < 0` 才是已过期；库存徽标的窗口取仓库 `wms_warehouse.expiry_warn_days`（`0` 表示不预警），临期预警页另用页面选择的提前天数（默认 30，后端夹到 1~365），已过期批次不受窗口限制；两处都按「已过期 / 7 天内 / 预警期内」分桶，第 7 天算 7 天内。
- 作废与冲销通过写反向流水完成，不删除历史流水。
- 成本、进价与毛利只跟角色走，不跟接口前缀走：判定统一在 `CostVisibilityUtil`（权限码 `wmsCost:view`），库存域在 `WmsCostViewSupport`、销售域在 `SaleCostViewSupport` 于 DTO 组装出口抹除，采购域在 `PurchaseOrderConverter` 同一处出口抹除，同一份响应两端读到的一致；「库存成本」与「毛利分析」两张报表整页另由 `wmsCost:view`、`saleReport:view` 门禁，不做字段级抹除。读价与写价共用这把闸：预编辑采购单带单价提交要先过 `wmsCost:view`，否则角色读到的是抹空的价，原样回传等于把采购价改成 0。
- 销售提交与成本快照在同一事务内完成；退货按累计可退量校验；销售与退货作废仅限业务时间为当日或次日。
- 单据归期看业务日期（`sale_time`、`return_time`、`check_date`），没有业务日期的看事件时间；`create_time` 是录入日、`update_time` 会被任何改动刷新，两者都不作期间归集。提交与审核只补填业务日期，不得覆盖人已填的值，完整口径见 `docs/database-design.md` 的「时间与期间口径」。
- `purchase_order.status` 的 `9`/`10`/`11`（待审核、已驳回、已作废）不进履约、库存、在途、风险与报表分母；读取面按这三值枚举排除（Java 用 `PurchaseOrderStatus.INACTIVE_VALUES`，XML 用 `NOT IN`），不要用「状态小于某值」的范围比较。
- 直接采购建单只占用需求不起履约：提交即 `9`；`9` 是唯一可改档，改单必须「先退本单旧占用 → 再按新行占用 → 整单换明细」，顺序反过来会把自己占的量当成别人买走的，锁键取新旧需求行的并集并排重排序；审核通过的同一事务里才建 `purchase_order_fulfillment` 并通知供应商；驳回与作废按 `purchase_order_item.agg_item_id` 把数量退回 `demand_aggregate_item.purchased_quantity`。
- `demand_aggregate_item.purchased_quantity` 只由直接采购写入；剩余需求 = `total_quantity - purchased_quantity`，它是询价建单与门店自动分配共用的唯一分母，不分批次、不设唯一索引，分批采购靠同一批 `agg_item_id` 的分布式锁加条件更新防超占。
- 门店端首页待办只列门店自己做得动、做完即清零的事项，每行计数与落点列表用同一接口同一筛选；驳回这类终态提醒要有已读落点（`purchase_request.reject_ack_time` 由门店看完原因时写入），不能永久挂在待办里，也不能靠前端本地缓存。
- 往来台账 `ledger_entry` 是应付方向的唯一事实源，只有 `LedgerSupport` 的 `record` / `restateCommitment` / `reverse` / `reverseByKey` 能写：`LedgerEntryMapper` 不出 finance 模块、`new LedgerEntry(` 只出现在这一处、任何 mapper XML 不对台账下 DML，`LedgerWriteAccessScanTest` 在构建期拦住这三类越界。表 append-only，作废写 `reverse_of` 指回原行的反向行，不删行、不改额；唯一例外是下单承诺（`1`）可整行重述金额，结算分录（`5`/`6`）入账后只能作废。
- 台账余额是投影不是列：承诺 = Σ(`1`,`7`)、应付发生额 = Σ(`2`,`3`,`4`,`8`,`9`)、已开票与已付款各含 `10` 里对应那一半，未付 = 应付发生额 − 已付款；`10` 是发票与付款共用的反向行，只凭自己的类型分不清冲的是哪类，必须顺 `reverse_of` 连回原行归位，写死 `entry_type IN (...)` 就会算错。读写台账都要带 `party_type = 'supplier'`，`party_id` 与门店、仓库主键共用一段数值空间。
- 账龄不落行级核销表，读取时按业务日期先进先出摊派，恒等式「未到期 + 四个逾期桶 − 超付 = 未付」必须成立；「还有余额」的判定档只有 `LedgerSupport.OPEN_UNIT`（0.005）一个来源，XML 的 `HAVING` 字面量由 `LedgerSqlParityTest` 钉回它。
- 结算单只有审核通过才写台账，并把行ID回写 `finance_bill_item.ledger_id`，作废据此逐行冲回且只填 `void_time`；`amount` 由明细求和、不接受前端直填，含税口径不拆税额；同一发票号只允许一条待审核/已确认登记（`uk_invoice_no` 函数索引 + 登记前查重 + 索引冲突翻译）。
- 新增分录类型要同时改四处：`StatusEnum.LedgerEntryType`（含 `NEGATIVE_VALUES` 与 `reverseOf`）、`LedgerEntryMapper.xml` 的投影、`PayableAgingSupport` 的槽位/冲减归类、管理端 `utils/dict.ts` 的 `ledger_entry_type` 兜底项；缺一处就会出现台账页与账龄卡各说一套。
- 补货建议与询价供应商名单是纯规则计算：门店分配沿用 `InquiryStoreAllocationSupport.autoAllocateStores` 的剩余需求分母，供货周期与询价截止日统一用最近秩法取 P90 并给样本下限与脏值过滤。
- 系统是单组织多角色，不使用 `tenant_id`；数据边界靠门店、供应商和业务单据绑定。

### 单店边界

- 门店数量恒为一家：`supply-chain.single-store.store-id` 指定唯一门店，`SingleStoreSupport` 把写入入参的门店归一为它、越店直接抛 `STORE_SCOPE_DENIED`；`SingleStoreStartupCheck` 在启动时校验库里恰好一家未删除门店且 ID 与配置一致，不满足就拒绝启动。
- 登录、权限与通知都由 `sys_user` 承担；`store_account` 表不参与业务，业务代码不要读它，门店账号统一用 `sys_user` 登录。
- 不提供门店间调拨：只有一家门店，没有调入门店；`wms_transfer*` 表保留结构，新功能不要挂在调拨链路上。
- 补货建议是纯规则计算：本仓库不含模型调用、模型管理与调用记录。

## 管理后台约定

- 路由由后端菜单动态生成，菜单的 `component` 对应 `src/views/{component}.vue`。新增页面除了 Vue 文件，还必须在迁移脚本里插入菜单记录，否则路由不会注册。
- 接口统一写在 `src/api/index.ts`，`src/api/request.ts` 的 `baseURL` 是 `/api/admin`，响应拦截器会解包 `data` 字段。
- 401 会清理登录态并回登录页，403 只提示无权限、不清 Token；不要在前端重复处理这两类状态。
- 按钮权限用 `v-permission`；一次点击会连续调用多个接口的按钮用 `v-permission.all`，避免中途 403。
- 成本与进价列用 `utils/useCostView.ts` 的 `canViewCost` 整列 `v-if`，不把后端抹空后的字段渲染成一列破折号；金额统一走 `utils/format.ts` 的 `formatMoney`，空值落破折号而不是 ¥0.00。
- 页面按业务域分目录（如 `views/wms`、`views/sales`），与后端模块不必一一对应；提交前跑 `pnpm typecheck`。

## 小程序约定

- 门店端页面在 `pages/store/**`，供应商端在 `pages/supplier/**`，两端不要互相引用页面。门店端即员工端，与管理后台共用 `sys_user` 和同一组 `/api/admin` 接口，不另开门店端接口面。
- 请求封装在 `utils/request.js`，统一携带 Token，并区分 401（清登录态）与 403（提示并退回上一页）。切回前台这类后台补数据的请求传 `silent: true`，失败只 reject 不弹提示、不改页面栈。
- 会话快照的唯一来源是 `utils/session.js`：登录用 `setUserInfo` 成对写内存与 storage，登出、401 与改密强制重登一律走 `clearSession`。不要在页面里单独 `removeStorageSync('token')`——权限快照就在 `userInfo.permissions` 里，只清 Token 会让下一个账号短暂读到上一个人的权限。
- 业务接口按端拆在 `utils/store-api.js`、`utils/supplier-api.js`、`utils/store-receipt-api.js` 等文件。
- 菜单入口与操作按钮只按 `utils/perm.js` 的 `hasPerm` 判单个权限码，TabBar 用 `components/CustomTabBar.vue` 的 `perm` 声明所需动作码；判「任一命中」会让入口显示与数据可见性分叉，缺码角色进页面后才收到 403。权限键缺失时放行（历史登录态），有该键时缺码即隐藏。
- 状态映射与字典读取使用 `utils/status.js`、`utils/dict.js`，不要在页面里硬编码状态文案。
- 图标统一走 `components/ScIcon.vue` + `utils/icons.js`（24×24 描边字形 + 按业务域分的语义色，SVG 现拼成 base64），不再新增 `static/icon` 位图引用：位图改尺寸就发糊，选中态要另画一张，圆角与投影还各自烘死在图里。一级入口用 `solid` 实色底配白色图形，行内次级才用淡底；同一组并列图标的 tone 必须属于同一套业务域配色。
- 成本、进价与毛利不在小程序里另判权限：后端已按 `wmsCost:view` 把这些字段抹成 `null`，页面按「值是否为 `null`」整项隐藏（判 `!value` 会连 0 一起藏掉），不要在前端再读一次权限码。

## 数据库迁移

- 每次结构或种子变更新增一个 `YYYY-MM-DD-主题.sql`（主题用英文短横线连接），不要直接改 `supply_chain.sql` 来演进结构，也不要改已执行过的迁移脚本。
- 脚本必须可重复执行：建表用 `CREATE TABLE IF NOT EXISTS`，加列前查 `information_schema`，种子用唯一键或 `WHERE NOT EXISTS` 去重。
- 菜单按 `menu_code` 定位，禁止写死 `sys_menu` 主键。历史上写死 ID 曾覆盖 4 个按钮权限；`uk_menu_code` 还会吞掉重复编码。`sys_config` 的 `uk_config_key` 与 `sys_menu` 的 `uk_menu_code` 都不含 `deleted` 表达式，被逻辑删除的旧行仍占用键，幂等种子要先 `UPDATE` 复活再 `INSERT`。
- 按钮动作码必须挂在带读码的页面菜单下：`PermissionServiceImpl.expandWithAncestors` 会沿 `parent_id` 上溯，把按钮连同它的父菜单、祖父菜单的 `permission` 一起算进角色权限，所以授了动作码就自动带上所在页面的读码。父菜单缺读码（孤儿按钮）才会出现「能点按钮却进不了页面」；`supply_chain.sql` 第 6.5 节按「按钮 ⇒ 父菜单读码」幂等回填，落库自检里统计孤儿按钮。
- 脚本开头放依赖自检查询，缺前置数据时明确提示重新导入 `supply_chain.sql`，参考 `supply_chain.sql` 里「门店销售」段的依赖自检。
- 不要插入绕过库存写入口的演示单据，否则会破坏「库存数量 = 流水累计」；演示段写的流水与它对应的库存改账必须共用同一个判定条件，否则重导到被改过的行上只落流水不动数量。凭证类单据（调拨生成的出库单）要连源单存在才建，单店没有调拨单时不能留下孤立单据。
- 种子中的密码与联系方式保持哈希或脱敏值，不要回填真实账号和手机号。
- 新增 `sys_config` 键必须同时交付读取方与「改值即变行为」的断言用例，否则就是死键；判定读取要覆盖「行缺失 / `status=1` / `config_value` 非 `'1'`」三态且都不抛异常，表读不到时同样判未启用。

## 测试与提交

```bash
# 后端单元测试（Mockito，不依赖数据库）
cd supply-chain-backend
mvn test

# 后端完整构建（含测试）
mvn clean package

# 管理后台类型检查与构建
cd supply-chain-admin
pnpm typecheck
pnpm build
```

- 单元测试通过、构建通过都只是门禁，不等于功能已验证。提交前必须跑通受影响链路的端到端流程，尤其是库存、审核、作废与跨端展示。
- `mvn test` 会同时生成 JaCoCo 覆盖率报告：`supply-chain-backend/target/site/jacoco/index.html`。覆盖率只用于观察趋势，不设阈值门禁，不要为刷数字写空测试；新增测试优先覆盖刚修复的缺陷与状态流转分支。报告排除 entity、dto、vo、enums 等纯数据类，统计口径只含业务代码。
- 不要提交 `target/`、`dist/`、`node_modules/` 等构建产物。
- 提交前检查 `git status`，避免把本地配置、日志和密钥带进提交。

## 配置与安全

- 开发配置在 `application-dev.yml`；生产配置在 `application-prod.yml`，不提供数据源默认值，缺少环境变量会直接启动失败。
- 生产必须提供：`SPRING_DATASOURCE_URL`、`SPRING_DATASOURCE_USERNAME`、`SPRING_DATASOURCE_PASSWORD`、`SPRING_DATA_REDIS_HOST`、`SPRING_DATA_REDIS_PORT`、`SPRING_DATA_REDIS_PASSWORD`、`FILE_ACCESS_SECRET`（至少 32 字节）、`FILE_SERVER_URL`、`CORS_ALLOWED_ORIGINS`。
- `application-dev.yml` 里的文件签名密钥只用于本地，不能带到生产。
- 生产关闭接口文档；不要在 prod 打开 `springdoc` 或恢复 Knife4j 增强。
- 不提交密钥、真实手机号、邮箱和明文密码。

## 依赖与代码风格

- 版本统一在根 `pom.xml` 的 `properties` 与 `dependencyManagement` 中管理，子模块声明依赖时不写 `<version>`。
- Knife4j 4.5.0 的增强器与 springdoc 2.8.x 不兼容，当前 `knife4j.enable=false`；升级前先核对 springdoc 版本。
- 遵循根目录 `.editorconfig`：UTF-8、LF；Java/XML 4 空格，前端、YAML、SQL 2 空格。
- 注释用中文，只解释非显而易见的“为什么”；不要写步骤编号、复述代码或模板化 Javadoc。
- 构造器注入统一用 Lombok `@RequiredArgsConstructor`。

## 不要做

- 不要引入 `tenant_id` 或多租户改造。
- 不要绕过 `InventoryMovementSupport` 直接改库存表，也不要绕过 `LedgerSupport` 写 `ledger_entry`。
- 不要绕过 `CostVisibilityUtil` 的权限判定，向没有 `wmsCost:view` 的角色返回成本、进价与毛利。
- 不要写非幂等迁移、不要修改历史迁移脚本、不要写死菜单主键。
- 不要提交密钥、真实个人信息或未脱敏种子数据。
- 不要引入 Actuator、指标、APM、traceId、告警等运维监控组件；本项目是私有化低流量部署。
- 不要引入门店切换、门店账号登录或调拨入口；恒定一家门店，改门店范围只能改 `single-store.store-id` 并换库。
- 不要引入模型调用、模型管理或调用记录链路，补货建议保持纯规则计算。
- 不要在未完成端到端验证时提交代码或宣称功能完成。