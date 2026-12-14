// 商品
export interface Product {
  id: number
  code: string
  name: string
  brand: string
  spec: string
  unit: string
  category: string
  refPrice: number
  supplierCount: number
  status: number // 1=上架, 0=下架
  image?: string
  remark?: string
}

// 供应商
export interface Supplier {
  id: number
  name: string
  contact: string
  phone: string
  category: string
  level: string // A/B/C
  score: number
  status: number
  quoteCount: number
  winRate: number
}

// 门店
export interface Store {
  id: number
  name: string
  region: string
  level: string
  contact: string
  phone: string
  status: number
  requestCount: number
}

// 要货单
export interface PurchaseRequest {
  id: number
  code: string
  storeName: string
  productName: string
  quantity: number
  urgency: string
  submitTime: string
  status: string
}

// 询价单
export interface Inquiry {
  id: number
  code: string
  productCount: number
  supplierCount: number
  mode: string
  deadline: string
  status: string
}

// 采购单
export interface PurchaseOrder {
  id: number
  code: string
  supplierName: string
  storeCount: number
  productCount: number
  totalAmount: number
  status: string
  createTime: string
}

// 报价
export interface Quote {
  supplierId: number
  supplierName: string
  unitPrice: number
  totalPrice: number
  deliveryCycle: string
  qualityGuarantee: string
  deliveryMode: string
  score: number
  images: string[]
}

// API 通用类型
export interface AjaxJson<T = unknown> {
  code: number
  data: T
  msg: string
}

export interface PageParam {
  pageNum?: number
  pageSize?: number
  page?: number
  size?: number
}

export interface PageResult<T> {
  records: T[]
  total: number
  page: number
  size: number
  pages?: number
}

/** 管理端补货建议行；由需求、在途、安全库存等既有口径算出 */
export interface ReplenishmentSuggestion {
  id: number
  asOfDate: string
  storeId: number
  storeName?: string
  productId: number
  productCode?: string
  productName?: string
  specification?: string
  unit?: string
  avgDailyQty?: number
  dailyStddev?: number
  leadDays?: number
  availableQty?: number
  pendingRecvQty?: number
  receivedQty?: number
  damagedQty?: number
  safetyQty?: number
  suggestedQty?: number
  /** 0-数据不足 1-待处理 2-已采纳 3-已忽略 */
  status: number
  /** 数据不足时缺的是哪一项，其他状态为空 */
  statusHint?: string
  ignoreTime?: string
  ignoredUntil?: string
  requestId?: number
  requestNo?: string
  requestStatus?: string
}

/** 补货建议筛选条件 */
export interface ReplenishmentQuery {
  storeId?: number
  status?: number
  startDate?: string
  endDate?: string
  keyword?: string
}

/** 补货策略：范围命中哪一行就整行生效 */
export interface ReplenishmentPolicy {
  id?: number
  /** 0-全局 1-门店 2-分类 3-商品 */
  scopeType: number
  scopeId?: number
  /** 范围对象名称，全局为「全部商品」 */
  scopeName?: string
  lookbackDays: number
  reviewDays: number
  serviceLevel: number
  minOrderQty?: number | null
  ignoreCooldownDays: number
  enabled: number
  remark?: string
  createTime?: string
  updateTime?: string
}

// ==================== 往来台账与结算 ====================

/**
 * 供应商应付汇总：四个投影各是一句话，没有哪一列单独等于「欠多少」。
 * 金额列由 SQL 按分录类型分桶，账龄列由付款先进先出摊派后回填，
 * 未付 = 五个账龄桶之和 − 超付，负数表示超付
 */
export interface SupplierPayable {
  supplierId: number
  supplierName?: string
  /** 下单承诺：已下单未收货也在这一列，不能并进应付发生额 */
  commitAmount?: number | null
  payableAmount?: number | null
  invoicedAmount?: number | null
  paidAmount?: number | null
  /** 负数表示开票超出已发生额 */
  uninvoicedAmount?: number | null
  /** 负数表示超付 */
  unpaidAmount?: number | null
  notDueAmount?: number | null
  overdue30Amount?: number | null
  overdue60Amount?: number | null
  overdue90Amount?: number | null
  overdue90PlusAmount?: number | null
  overdueAmount?: number | null
  overpaidAmount?: number | null
  earliestDueDate?: string | null
  earliestBizDate?: string | null
  /** 供应商当前账期，仅作解释；历史行的到期日是写入时快照 */
  paymentTermDays?: number | null
}

/** 应付账龄分布：台账页顶部卡片，与列表同一批筛选条件 */
export interface PayableAging {
  supplierCount?: number
  unpaidAmount?: number | null
  notDueAmount?: number | null
  overdue30Amount?: number | null
  overdue60Amount?: number | null
  overdue90Amount?: number | null
  overdue90PlusAmount?: number | null
  overdueAmount?: number | null
  overpaidAmount?: number | null
  earliestDueDate?: string | null
}

/** 往来流水行：只读投影，方向由 amount 的符号解释 */
export interface LedgerEntry {
  id: number
  supplierId?: number
  supplierName?: string
  /** 1-采购下单 2-采购收货 3-采购退供 4-折让赔款 5-发票登记 6-付款登记 7-10-各类作废回滚 */
  entryType?: string
  amount?: number | null
  bizDate?: string
  periodKey?: string
  /** 只有收货行有值，反向行的到期日为空 */
  dueDate?: string | null
  orderId?: number | null
  orderItemId?: number | null
  productId?: number | null
  sourceType?: string
  sourceId?: number | null
  sourceNo?: string
  reverseOf?: number | null
  eventTime?: string
  operatorName?: string
  remark?: string
}

/** 应付台账筛选：余额是时点数，不做期间筛选 */
export interface PayableQuery {
  supplierId?: number
  keyword?: string
  onlyUnpaid?: boolean
}

/** 往来流水筛选：流量按业务日期归期 */
export interface LedgerEntryQuery {
  supplierId?: number
  entryType?: string
  orderId?: number
  keyword?: string
  startDate?: string
  endDate?: string
}

/** 结算明细行 */
export interface FinanceBillItem {
  id?: number
  orderId?: number | null
  orderItemId?: number | null
  orderNo?: string
  productId?: number | null
  productName?: string
  quantity?: number | null
  amount?: number | null
  /** 有值表示该金额已写入往来台账 */
  ledgerId?: number | null
  remark?: string
}

/** 结算单：发票与付款共用一套字段，只有已确认的单进台账 */
export interface FinanceBill {
  id?: number
  billNo?: string
  /** 1-发票登记 2-付款登记 */
  billType?: string
  supplierId?: number
  supplierName?: string
  billDate?: string
  invoiceNo?: string
  amount?: number | null
  /** 0-待审核 1-已确认 2-已驳回 3-已作废 */
  status?: string
  operatorName?: string
  auditName?: string
  auditTime?: string
  auditRemark?: string
  voidTime?: string
  createTime?: string
  attachmentFileIds?: string
  remark?: string
  items?: FinanceBillItem[]
}

/** 结算单筛选 */
export interface FinanceBillQuery {
  billType?: string
  supplierId?: number
  status?: string
  keyword?: string
  startDate?: string
  endDate?: string
}

/** 结算单登记入参：合计金额由服务端按明细求和，前端不传 */
export interface FinanceBillSave {
  billType: string
  supplierId?: number
  billDate?: string
  invoiceNo?: string
  attachmentFileIds?: string
  remark?: string
  items: Array<{
    orderId?: number | null
    /** 选到采购明细即按行核销，只挂单不填则按整单核销 */
    orderItemId?: number | null
    quantity?: number | null
    amount?: number | null
    remark?: string
  }>
}

/** 对账单行：一张采购单的四投影差额 */
export interface StatementOrderLine {
  orderId?: number | null
  orderNo?: string
  firstBizDate?: string
  lastBizDate?: string
  /** 0 表示本期无动销、只是还挂着余额 */
  periodEntryCount?: number
  commitAmount?: number | null
  payableAmount?: number | null
  invoicedAmount?: number | null
  paidAmount?: number | null
  uninvoicedAmount?: number | null
  unpaidAmount?: number | null
  earliestDueDate?: string | null
}

/**
 * 供应商对账单：期初/本期/期末是流量切片，未开票与未付差额取截至期末的全量口径，
 * 各行合计必然等于表头
 */
export interface PayableStatement {
  supplierId?: number
  supplierName?: string
  startDate?: string
  endDate?: string
  openingUnpaidAmount?: number | null
  periodPayableAmount?: number | null
  periodInvoicedAmount?: number | null
  periodPaidAmount?: number | null
  closingUnpaidAmount?: number | null
  closingUninvoicedAmount?: number | null
  commitAmount?: number | null
  payableAmount?: number | null
  invoicedAmount?: number | null
  paidAmount?: number | null
  /** 0 表示开票额都不超过已发生额，三单口径自洽 */
  invoiceExceededCount?: number
  overpaidCount?: number
  lines?: StatementOrderLine[]
}

/** 对账单筛选：供应商必填，期间留空由服务端取本月 */
export interface PayableStatementQuery {
  supplierId?: number
  startDate?: string
  endDate?: string
}
