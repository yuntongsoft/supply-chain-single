import { computed } from 'vue'
import { useUserStore } from '@/store/user'

/**
 * 成本与进价的展示开关，与后端 `wmsCost:view` 同一把闸。
 * 单店没有总部与门店的分级，能不能看成本只取决于角色权限，
 * 所以无权限时整列不渲染，而不是渲染成一列后端已经抹掉的破折号。
 */
export function useCostView() {
  const userStore = useUserStore()
  const canViewCost = computed(() => userStore.hasPermission('wmsCost:view'))
  return { canViewCost }
}
