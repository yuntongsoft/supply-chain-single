import request from './request'

/**
 * 收货列表按订单状态筛选，'all' 与不传都落到「全部」分支：
 * null-待收货, '5'-已收货, 'all'-全部，其余值按 purchase_order.status 匹配
 */
export function getPendingReceivingList(params) {
  return request({
    url: '/api/admin/receiving/pending-list',
    method: 'GET',
    params
  })
}

export function confirmReceiving(id, data) {
  return request({
    url: `/api/admin/receiving/${id}/confirm`,
    method: 'POST',
    data
  })
}
