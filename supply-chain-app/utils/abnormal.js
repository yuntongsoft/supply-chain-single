/**
 * 采购异常的类型文案与状态分桶
 *
 * 背景：提交页使用后端枚举（QUALITY_ISSUE / QUANTITY_SHORTAGE ...），但
 * - 字典表 abnormal_type 缺少 OVERDUE_PICKING / OVERDUE_SHIPPING 两项；
 * - 历史数据中存在旧枚举（QUALITY / SHORTAGE ...），字典查不到会直接显示原始值。
 * 这里集中提供「字典 → 内置枚举 → 旧值兜底」的翻译，供列表与详情共用。
 */
import { getDictItems, getDictLabel } from './dict'

/** 与后端 StatusEnum.AbnormalType 对齐的中文映射 */
export const ABNORMAL_TYPE_LABELS = {
  QUALITY_ISSUE: '质量问题',
  QUANTITY_SHORTAGE: '数量短缺',
  WRONG_PRODUCT: '错发商品',
  DELAY_DELIVERY: '延迟配送',
  OVERDUE_PICKING: '逾期未配货',
  OVERDUE_SHIPPING: '逾期未发货',
  PRICE_DISPUTE: '价格争议',
  OTHER: '其他异常',
  // 历史脏数据中的旧枚举
  QUALITY: '质量问题',
  SHORTAGE: '数量短缺',
  QUANTITY: '数量短缺',
  WRONG: '错发商品',
  DELAY: '延迟配送',
  OVERDUE: '逾期未发货',
  PRICE: '价格争议'
}

/**
 * 获取异常类型显示文案
 * @param {string} value 后端返回的 abnormalType
 * @returns {string} 中文文案，空值显示 —
 */
export function getAbnormalTypeLabel(value) {
  if (value === null || value === undefined || value === '') return '—'
  const dictLabel = getDictLabel('abnormal_type', value, '')
  if (dictLabel) return dictLabel
  return ABNORMAL_TYPE_LABELS[value] || String(value)
}

/**
 * 统计接口下发的是逐状态数量，列表筛选与统计卡用的是三个展示桶，
 * 合并口径与后端 StatusEnum.AbnormalStatus.bucketMembers 一致：
 * 已升级算进处理中，已关闭算进已解决
 * @param {Object} data 后端 PurchaseOrderAbnormalStatisticsDTO
 * @returns {{pending: number, processing: number, resolved: number}}
 */
export function abnormalBuckets(data) {
  const stats = data || {}
  const count = (value) => Number(value) || 0
  return {
    pending: count(stats.pending),
    processing: count(stats.processing) + count(stats.escalated),
    resolved: count(stats.resolved) + count(stats.closed)
  }
}

const STATUS_BUCKETS = ['0', '1', '2']

/**
 * 异常列表的状态筛选项：候选与统计卡共用三个展示桶，文案取 abnormal_status 字典
 * @returns {Array<{value: string|null, label: string}>}
 */
export function abnormalStatusOptions() {
  return [
    { value: null, label: '全部状态' },
    ...getDictItems('abnormal_status')
      .filter(item => STATUS_BUCKETS.includes(String(item.itemValue)))
      .map(item => ({ value: String(item.itemValue), label: item.itemLabel }))
  ]
}
