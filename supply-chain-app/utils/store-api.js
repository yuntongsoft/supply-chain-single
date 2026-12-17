import request, { getBaseUrl, resolveFilePreviewUrl } from './request'

// 门店端与管理后台走同一组 /api/admin 接口：同一份列表与详情，
// 能看哪些、能做哪些由角色权限码决定，不在接口层按访问端分叉

export function getPurchaseRequestList(params) {
  return request({
    url: '/api/admin/purchase-request/list',
    method: 'GET',
    params
  })
}

export function getPurchaseRequestDetail(id) {
  return request({
    url: `/api/admin/purchase-request/${id}`,
    method: 'GET'
  })
}

export function createPurchaseRequest(data) {
  return request({
    url: '/api/admin/purchase-request/create',
    method: 'POST',
    data
  })
}

/**
 * 本门店最近一次测算的补货建议，供新建要货单时「按建议填充」
 */
export function getReplenishmentSuggestions() {
  return request({
    url: '/api/admin/replenishment/actionable',
    method: 'GET'
  })
}

export function withdrawPurchaseRequest(id) {
  return request({
    url: `/api/admin/purchase-request/${id}/withdraw`,
    method: 'POST'
  })
}

/**
 * 门店看完驳回原因后确认提醒：首页「要货被驳回」待办不再统计该单
 */
export function ackPurchaseRequestReject(id) {
  return request({
    url: `/api/admin/purchase-request/${id}/reject-ack`,
    method: 'POST'
  })
}

/**
 * 选品分页：只下发启用商品与精简字段，分页口径与后台新增单据选品一致
 */
export function getProductList(params) {
  return request({
    url: '/api/admin/product/options',
    method: 'GET',
    params
  })
}

export function getProductCategories() {
  return request({
    url: '/api/admin/product/category/options',
    method: 'GET'
  })
}

// 消息通知：收件人自助接口，谓词里恒带当前账号，只看得到发给自己的消息
export function getNotificationList(params) {
  return request({
    url: '/api/admin/system/notification/my-list',
    method: 'GET',
    params
  })
}

export function markNotificationRead(id) {
  return request({
    url: `/api/admin/system/notification/${id}/read`,
    method: 'POST'
  })
}

export function markAllNotificationRead() {
  return request({
    url: '/api/admin/system/notification/read-all',
    method: 'POST'
  })
}

export function getNotificationPreference() {
  return request({
    url: '/api/admin/system/notification/preference',
    method: 'GET'
  })
}

export function updateNotificationPreference(data) {
  return request({
    url: '/api/admin/system/notification/preference',
    method: 'POST',
    data
  })
}

export function getUnreadCount() {
  return request({
    url: '/api/admin/system/notification/unread-count',
    method: 'GET'
  })
}

// 采购单：门店看的是本店采购进度，确认收货在 store-receipt-api.js

export function getPurchaseOrderList(params) {
  return request({
    url: '/api/admin/purchase-order/list',
    method: 'GET',
    params
  })
}

/**
 * 采购单统计：下发的是履约分段数量，页面按自己的卡片归并
 */
export function getPurchaseOrderStatistics() {
  return request({
    url: '/api/admin/purchase-order/statistics',
    method: 'GET'
  })
}

export function getPurchaseOrderDetail(id) {
  return request({
    url: `/api/admin/purchase-order/${id}`,
    method: 'GET'
  })
}

// 异常工单：门店提报与查询，与后台共用同一张工单表

export function submitAbnormal(orderId, data) {
  return request({
    url: `/api/admin/purchase-order-abnormal/submit/${orderId}`,
    method: 'POST',
    data
  })
}

export function getStoreAbnormalList(params) {
  return request({
    url: '/api/admin/purchase-order-abnormal/page',
    method: 'GET',
    params
  })
}

export function getStoreAbnormalStats() {
  return request({
    url: '/api/admin/purchase-order-abnormal/statistics',
    method: 'GET'
  })
}

export function getAbnormalDetail(id) {
  return request({
    url: `/api/admin/purchase-order-abnormal/${id}`,
    method: 'GET'
  })
}

// 文件接口：出库凭证与异常证据落在同一张文件表，上传与预览各一个入口

export function uploadImage(filePath) {
  return new Promise((resolve, reject) => {
    uni.uploadFile({
      url: getBaseUrl() + '/api/admin/file/upload',
      filePath: filePath,
      name: 'file',
      // 超时兜底：上传大图时避免永久挂起
      timeout: 30000,
      header: {
        'Authorization': 'Bearer ' + uni.getStorageSync('token')
      },
      success: (res) => {
        let data
        try {
          data = JSON.parse(res.data)
        } catch (e) {
          // 网关/代理异常时可能返回 HTML，解析失败必须 reject，否则页面一直卡在「上传中」
          reject(new Error('上传响应异常，请重试'))
          return
        }
        if (data.code === 200) {
          resolve(data.data)
        } else {
          reject(new Error(data.msg || '上传失败'))
        }
      },
      fail: (err) => {
        reject(err)
      }
    })
  })
}

/**
 * 预览地址已归一化到当前 App 所连服务器：后端拼的是对外访问地址（PC 入口），
 * 原样使用在手机上会打不开，见 request.js 的 resolveFilePreviewUrl
 */
export function getFilePreviewUrl(id) {
  return request({
    url: '/api/admin/file/getFilePreviewUrl',
    method: 'GET',
    params: { id }
  }).then(res => {
    if (res && res.data) {
      res.data = resolveFilePreviewUrl(res.data)
    }
    return res
  })
}

// WMS 仓储管理接口：门店发起的单据由后端按会话来源记渠道，入参不再带 sourceType
// 入库由收货确认自动生成，门店只查询；出库申请、盘点登记由门店发起、管理员审核

export function getStoreInventoryList(params) {
  return request({
    url: '/api/admin/wms/inventory/list',
    method: 'GET',
    params
  })
}

export function getStoreInventorySummary() {
  return request({
    url: '/api/admin/wms/inventory/summary',
    method: 'GET'
  })
}

export function getStoreInboundList(params) {
  return request({
    url: '/api/admin/wms/inbound/list',
    method: 'GET',
    params
  })
}

export function getStoreInboundDetail(id) {
  return request({
    url: `/api/admin/wms/inbound/${id}`,
    method: 'GET'
  })
}

export function getStoreInventoryLogList(params) {
  return request({
    url: '/api/admin/wms/inventory/log/list',
    method: 'GET',
    params
  })
}

// 出库申请接口：门店只发起与撤回，扣库存由管理员审核触发

export function getStoreOutboundList(params) {
  return request({
    url: '/api/admin/wms/outbound/list',
    method: 'GET',
    params
  })
}

export function getStoreOutboundDetail(id) {
  return request({
    url: `/api/admin/wms/outbound/${id}`,
    method: 'GET'
  })
}

/**
 * 发起出库申请：门店报损、领用、其他出库；采购退货由管理后台登记（发起渠道由后端按会话来源落）
 */
export function createStoreOutbound(data) {
  return request({
    url: '/api/admin/wms/outbound/create',
    method: 'POST',
    data
  })
}

export function withdrawStoreOutbound(id) {
  return request({
    url: `/api/admin/wms/outbound/${id}/cancel`,
    method: 'POST'
  })
}

export function getOutboundPreviewUrl(orderId, id) {
  return request({
    url: '/api/admin/wms/outbound/material/getFilePreviewUrl',
    method: 'GET',
    params: { orderId, id }
  }).then(res => {
    if (res && res.data) {
      res.data = resolveFilePreviewUrl(res.data)
    }
    return res
  })
}

// 盘点接口：门店录入本店实盘数量，差异改账由管理员审核触发

export function getStoreStocktakeList(params) {
  return request({
    url: '/api/admin/wms/stocktake/list',
    method: 'GET',
    params
  })
}

export function getStoreStocktakeDetail(id) {
  return request({
    url: `/api/admin/wms/stocktake/${id}`,
    method: 'GET'
  })
}

export function createStoreStocktake(data) {
  return request({
    url: '/api/admin/wms/stocktake/create',
    method: 'POST',
    data
  })
}

/**
 * 保存全盘实盘数量（可分批续录）
 */
export function saveStoreStocktake(id, data) {
  return request({
    url: `/api/admin/wms/stocktake/${id}/save`,
    method: 'POST',
    data
  })
}

/**
 * 提交全盘结果等待管理员审核；有未盘项时需带 confirmMissed
 */
export function submitStoreStocktake(id, data) {
  return request({
    url: `/api/admin/wms/stocktake/${id}/submit`,
    method: 'POST',
    data
  })
}

export function withdrawStoreStocktake(id) {
  return request({
    url: `/api/admin/wms/stocktake/${id}/cancel`,
    method: 'POST'
  })
}

// 销售接口：门店登记当日销售或补录，提交即扣减本店库存
// 与管理端共用同一组接口，能不能看到成本由 wmsCost:view 决定，不在接口层分叉

export function getStoreSaleList(params) {
  return request({
    url: '/api/admin/sales/order/list',
    method: 'GET',
    params
  })
}

export function getStoreSaleDetail(id) {
  return request({
    url: `/api/admin/sales/order/${id}`,
    method: 'GET'
  })
}

/**
 * 登记销售单：录入渠道由后端按会话来源落，导入才走 import
 */
export function createStoreSale(data) {
  return request({
    url: '/api/admin/sales/order/create',
    method: 'POST',
    data
  })
}

/**
 * 作废本店销售单（限当日或次日）
 */
export function cancelStoreSale(id) {
  return request({
    url: `/api/admin/sales/order/${id}/cancel`,
    method: 'POST'
  })
}
