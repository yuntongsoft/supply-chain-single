import request from './request'
import { setUserInfo, userInfo } from './session'

/**
 * 认证接口集中在这里：两端登录/登出/改密 + 员工会话上下文刷新。
 * 门店端与管理后台是同一批 sys_user 账号，只按 client 区分登录设备，能不能操作仍由权限码决定。
 */
export default {
  supplierLogin: (data) => {
    return request.post('/api/supplier/auth/login', data).then(res => res.data)
  },

  storeLogin: (data) => {
    return request.post('/api/admin/auth/login', { ...data, client: 'miniapp' }).then(res => res.data)
  },

  supplierLogout: () => {
    return request.post('/api/supplier/auth/logout')
  },

  storeLogout: () => {
    return request.post('/api/admin/auth/logout')
  },

  // 供应商账号在后端比对确认密码，员工端复用管理后台接口只收原密码与新密码
  changeSupplierPassword: (data) => {
    return request.post('/api/supplier/auth/change-password', data)
  },

  changeStaffPassword: (data) => {
    return request.put('/api/admin/auth/change-password', data)
  },

  /**
   * 员工会话上下文（权限码、门店名）实时取回并写进本地快照。
   * 登录响应只含账号本身，这两项另有接口，后台改授权后切回小程序即生效，不必重登。
   * 单个接口失败只保留旧值，不能让首页与「我的」因此打不开。
   */
  refreshStaffContext: async () => {
    const [permissions, profile] = await Promise.all([
      request({ url: '/api/admin/system/menu/user-permissions', silent: true }).catch(() => null),
      request({ url: '/api/admin/store/profile', silent: true }).catch(() => null)
    ])

    // 在途时若被 401 清过会话，就不要把旧快照再写回本地
    if (!userInfo.value.role) return userInfo.value

    const next = { ...userInfo.value }
    if (permissions && Array.isArray(permissions.data)) {
      next.permissions = permissions.data
    }
    if (profile && profile.data) {
      next.storeName = profile.data.storeName || ''
    }
    setUserInfo(next)
    return next
  }
}
