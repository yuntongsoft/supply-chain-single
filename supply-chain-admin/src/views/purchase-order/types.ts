/**
 * 采购履约模块的类型定义。
 * 列表、卡片视图与各操作弹窗共用。
 */

/** 采购单（列表行；items 仅用于统计商品数，明细结构由详情接口返回） */
export interface PurchaseOrder {
  id: number
  orderNo: string
  supplierId?: number
  supplierName: string
  totalAmount: number
  status: string
  createTime: string
  /** 配送模式：0 直配 / 1 集采集配 */
  deliveryMode?: number
  /** 是否走越库流程：1 是 */
  crossDock?: number
  /** 询价定标生成的单有值；直接采购建单为 null，作废只放给人工新建的单 */
  inquiryId?: number | null
  /** 制单人：只有人工新建的采购单才写 */
  operatorName?: string
  auditName?: string
  auditTime?: string
  auditRemark?: string
  /** 采购说明：直采单建单时填写，审核页要看它才知道制单人要的是什么 */
  remark?: string
  /** 期望到货时间，直接采购单建单时可填 */
  deliveryTime?: string
  items?: PurchaseOrderItemLine[]
}

/** 采购单明细行：列表只用它数商品数，详情与审核用它摊数量与单价 */
export interface PurchaseOrderItemLine {
  id?: number
  storeId?: number
  storeName?: string
  productName?: string
  productCode?: string
  specification?: string
  unit?: string
  quantity?: number
  unitPrice?: number
  pickingStatus?: string
}

/** 顶部统计卡数据 */
export interface PurchaseOrderStatistics {
  pendingAudit?: number
  pendingPicking?: number
  picking?: number
  shipped?: number
  pendingReceive?: number
  completed?: number
  abnormal?: number
}

/**
 * 可直接采购的要货单下拉项：服务端只返回还有剩余需求的单，
 * 整单买满或已进询价流程的不会出现，驳回/作废退回占用后又会回来。
 */
export interface ManualPurchaseRequestOption {
  requestId: number
  requestNo: string
  storeName?: string
  expectedArrivalTime?: string
  /** 还有剩余需求的商品行数 */
  openItemCount?: number
}

/**
 * 直接采购候选行：一条已审核要货单里该供应商可供、且还有剩余的需求。
 * 后端按 product_supplier_binding 过滤，页面不再判绑定；
 * 单价默认取供货价，可在表单里改成实际成交价。
 */
export interface ManualPurchaseCandidate {
  aggItemId: number
  requestId: number
  requestNo: string
  storeId: number
  storeName: string
  productId: number
  productName: string
  productCode?: string
  specification?: string
  unit?: string
  totalQuantity: number
  purchasedQuantity: number
  remainingQuantity: number
  /** 编辑回显时本单在该需求行已占的数量，建单时不下发 */
  orderedQuantity?: number
  /** 编辑回显时本单该行已保存的采购单价，用于回填而不是退回供货价 */
  orderedPrice?: number | null
  supplyPrice?: number | null
  /** 0 主供 / 1 备选 */
  supplierType?: number
}

/** 履约异常记录（列表行） */
export interface AbnormalRecord {
  id: number
  orderNo: string
  supplierName: string
  abnormalType: string
  description: string
  abnormalStatus: number | string
  operatorName: string
  createTime: string
}

/** 履约异常统计数据 */
export interface AbnormalStatistics {
  /** 异常总数（各状态之和） */
  total?: number
  pending?: number
  processing?: number
  resolved?: number
  /** 已关闭（abnormal_status=3） */
  closed?: number
  escalated?: number
  todayNew?: number
}
