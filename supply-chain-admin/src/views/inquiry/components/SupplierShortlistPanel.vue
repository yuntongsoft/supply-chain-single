<template>
  <div v-if="shown" class="sl-shortlist">
    <div class="sl-head">
      <el-icon class="sl-icon"><DataLine /></el-icon>
      <span class="sl-title">询价供应商名单</span>
      <span v-if="loading && data" class="sl-state">名单更新中</span>
    </div>

    <template v-if="data">
      <div v-if="data.deadline" class="sl-deadline">
        <span class="dl-label">建议截止</span>
        <span class="dl-time">{{ deadlineText }}</span>
        <span v-if="data.deadlineNote" class="dl-note">{{ data.deadlineNote }}</span>
        <el-button type="primary" size="small" plain @click="fillDeadline">填入截止日期</el-button>
      </div>

      <p v-if="unboundProducts > 0" class="sl-warn">
        其中 {{ unboundProducts }} 个商品没有启用中的供应商绑定，本次不会有供应商收到它们的报价
      </p>

      <div v-if="pickable && rows.length > 0" class="sl-list">
        <div
            v-for="row in visibleRows"
            :key="row.supplierId"
            class="sup-row"
            :class="{ 'is-recommended': row.recommended }"
        >
          <div class="sup-line">
            <span class="sup-name">{{ row.supplierName }}</span>
            <el-tag v-if="row.recommended" size="small" effect="plain">推荐位</el-tag>
            <el-tag v-if="row.enabled === false" size="small" type="danger" effect="plain">已禁用</el-tag>
          </div>
          <p v-if="row.reasons?.length" class="sup-reason">{{ row.reasons.join('；') }}</p>
        </div>
        <el-button v-if="hiddenCount > 0" size="small" text bg @click="expanded = !expanded">
          {{ expanded ? '收起' : `展开其余 ${hiddenCount} 家有绑定的供应商` }}
        </el-button>
        <div v-if="canApply" class="sl-foot">
          <el-button type="primary" size="small" @click="emit('apply', recommendedIds)">按建议勾选</el-button>
          <span class="sl-foot-hint">勾完仍可手工增删，提交仍走原来的询价流程</span>
        </div>
      </div>
      <p v-else-if="pickable" class="sl-hint">这些商品都还没有启用中的供应商绑定，名单里不会有可选的供应商</p>
      <p v-else class="sl-hint">自动询价按绑定关系发给全部供应商，这里只建议报价截止时间</p>
    </template>

    <p v-else class="sl-hint">{{ hint }}</p>
  </div>
</template>

<script setup lang="ts">
/**
 * 询价名单面板：只摊「该请谁 + 几号截止」两件事，勾选和截止日期仍写回父组件的表单，
 * 本组件不产生第二个提交入口。名单与截止日由绑定关系与历史报价响应算出。
 */
import { computed, ref, watch } from 'vue'
import { DataLine } from '@element-plus/icons-vue'
import { inquiryApi } from '@/api'
import type { SupplierShortlist, SupplierShortlistRow } from '../types'

/** 默认只摊最靠前的几家，其余点开：面板不该比下面的供应商表格还长 */
const COLLAPSED_ROWS = 5

const props = withDefaults(
    defineProps<{
      /** 本次勾选的商品 ID，名单与截止日都按这批商品算 */
      productIds: number[]
      /** 自动询价没有勾选环节，此时只留截止日建议 */
      pickable?: boolean
    }>(),
    { pickable: true }
)

const emit = defineEmits<{ apply: [supplierIds: number[]]; useDeadline: [deadline: string] }>()

const data = ref<SupplierShortlist | null>(null)
const loading = ref(false)
const failed = ref(false)
const expanded = ref(false)
/** 商品每改一次勾选就可能发一次请求，只认最后一次的结果 */
let round = 0

const shown = computed(() => props.productIds.length > 0)

const rows = computed<SupplierShortlistRow[]>(() => data.value?.suppliers || [])
const recommendedIds = computed(() => rows.value.filter((row) => row.recommended).map((row) => row.supplierId))
const canApply = computed(() => props.pickable && recommendedIds.value.length > 0)
const visibleRows = computed(() => (expanded.value ? rows.value : rows.value.slice(0, COLLAPSED_ROWS)))
const hiddenCount = computed(() => Math.max(rows.value.length - COLLAPSED_ROWS, 0))
const unboundProducts = computed(() => data.value?.productsWithoutBinding || 0)
const deadlineText = computed(() => (data.value?.deadline || '').slice(0, 16))

const hint = computed(() => {
  if (loading.value) {
    return '正在按这批商品的绑定关系与历史报价计算'
  }
  if (failed.value) {
    return '名单没算出来，不影响手工选供应商'
  }
  return '先勾选商品，这里给出建议名单与报价截止日'
})

const watchKey = computed(() => props.productIds.join(','))

const fillDeadline = () => {
  if (data.value?.deadline) {
    emit('useDeadline', data.value.deadline)
  }
}

function load() {
  if (!shown.value || !watchKey.value) {
    data.value = null
    loading.value = false
    failed.value = false
    return
  }
  const current = ++round
  loading.value = true
  failed.value = false
  inquiryApi
      .supplierShortlist(props.productIds)
      .then((res) => {
        if (current !== round) {
          return
        }
        data.value = (res as SupplierShortlist | null) || null
        expanded.value = false
      })
      .catch(() => {
        if (current !== round) {
          return
        }
        data.value = null
        failed.value = true
      })
      .finally(() => {
        if (current === round) {
          loading.value = false
        }
      })
}

watch([watchKey, shown], load, { immediate: true })
</script>

<style scoped>
.sl-shortlist {
  border: 1px solid #e0e4ef;
  border-radius: 8px;
  background: #f8f9ff;
  padding: 10px 14px;
  margin-bottom: 12px;
}

.sl-head {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.sl-icon {
  color: #6172f3;
}

.sl-title {
  font-size: 13px;
  font-weight: 600;
  color: #1b2233;
}

.sl-state {
  font-size: 12px;
  color: #5c6679;
}

.sl-deadline {
  display: flex;
  align-items: baseline;
  gap: 10px;
  flex-wrap: wrap;
  margin-top: 8px;
  background: #ffffff;
  border: 1px solid #d9defa;
  border-radius: 6px;
  padding: 8px 10px;
}

.dl-label {
  font-size: 12px;
  color: #8a94a6;
}

.dl-time {
  font-size: 14px;
  font-weight: 600;
  color: #1b2233;
  font-variant-numeric: tabular-nums;
}

.dl-note {
  font-size: 12px;
  color: #5c6679;
}

.sl-deadline .el-button {
  margin-left: auto;
}

.sl-list {
  margin-top: 8px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}

.sup-row {
  font-size: 13px;
}

.sup-row.is-recommended {
  background: #ffffff;
  border: 1px solid #d9defa;
  border-radius: 6px;
  padding: 6px 10px;
}

.sup-line {
  display: flex;
  align-items: center;
  gap: 8px;
  flex-wrap: wrap;
}

.sup-name {
  font-weight: 600;
  color: #1b2233;
}

.sup-reason {
  margin: 2px 0 0;
  font-size: 12px;
  color: #5c6679;
}

.sl-warn {
  margin: 8px 0 0;
  font-size: 12px;
  color: #b54708;
}

.sl-hint {
  margin: 8px 0 0;
  font-size: 12px;
  color: #5c6679;
}

.sl-foot {
  display: flex;
  align-items: center;
  gap: 10px;
  flex-wrap: wrap;
  margin-top: 2px;
}

.sl-foot-hint {
  font-size: 12px;
  color: #8a94a6;
}
</style>
