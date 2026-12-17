import { ref } from 'vue'

/**
 * 本地会话快照的唯一内存来源：登录写入，clearSession 统一清空，页面与 utils/perm.js 都读它。
 * 用 ref 而不是各自 getStorageSync，后台改授权后刷新快照能让已渲染页面重新显隐。
 */
export const userInfo = ref(uni.getStorageSync('userInfo') || {})

/** 内存快照与 storage 必须成对更新，否则冷启动读到的和页面看到的是两份账号信息 */
export function setUserInfo(info) {
  userInfo.value = info || {}
  if (info) {
    uni.setStorageSync('userInfo', info)
  } else {
    uni.removeStorageSync('userInfo')
  }
}

/** 会话失效的清场入口（登出、401、改密强制重登）：storage 整体抹掉后还要把内存快照归零，否则下一个账号进 App 先看到上一个人的姓名 */
export function clearSession() {
  uni.clearStorageSync()
  userInfo.value = {}
}
