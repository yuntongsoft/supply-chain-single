# supply-chain-backend

单店采购、仓储与销售协同系统的 Spring Boot 后端。功能范围、业务不变量与本地启动以仓库根目录 [README.md](../README.md) 和 [AGENTS.md](../AGENTS.md) 为准，本文件只给后端模块的速查。

## 运行

```bash
mvn clean package
java -jar target/supply-chain-backend.jar
```

默认启用 `dev` 配置，端口 `8081`，接口文档 http://localhost:8081/doc.html 。开发库为 `gitee_supply_chain_single`，密码通过 `SPRING_DATASOURCE_PASSWORD` 注入；登录态与分布式锁依赖 Redis，连不上会直接启动失败。

## 模块

```
src/main/java/com/supplychain/
├── common/        # Result、异常、日志、锁、脱敏、工具
└── module/
    ├── dashboard/ # 看板取数
    ├── dict/      # 字典
    ├── file/      # 文件上传与签名下载
    ├── finance/   # 应付台账、结算单、对账单
    ├── inquiry/   # 询价、报价、定标
    ├── product/   # 商品与品类
    ├── purchase/  # 要货、采购单、履约、异常、补货建议
    ├── report/    # 报表与周报
    ├── sales/     # 销售、退货、毛利
    ├── store/     # 门店资料与单店边界
    ├── supplier/  # 供应商档案与账号
    ├── system/    # 用户、角色、菜单、参数、日志、通知
    └── wms/       # 门店仓、出入库、盘点、库存、成本、临期预警
```

模块内按 `controller/admin|store|supplier` → `service` → `mapper` 分层，复杂 SQL 在 `src/main/resources/mapper/`，迁移脚本在 `sql/`。

## 测试

```bash
mvn test
```

单测用 Mockito，不依赖数据库与 Redis；覆盖率报告生成在 `target/site/jacoco/index.html`。库存、审核、作废与跨端展示的改动还要在本地跑通端到端流程。
