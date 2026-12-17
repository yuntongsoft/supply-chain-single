/**
 * 登录权限快照，用于小程序端入口与按钮显隐。
 * 命中规则与后端 sys_menu.permission 一致（如 wmsOutbound:create）。
 * 一个入口或按钮只判接口注解上的那一个权限码：写成「任一命中」的清单会让
 * 缺码角色进入页面后才收到 403，入口显示与数据可见性就此分叉。
 */
import { userInfo } from './session.js'

function storedPermissions() {
	return Array.isArray(userInfo.value.permissions) ? userInfo.value.permissions : null
}

/** 旧登录态没有权限快照时放行，避免升级后一登录只剩首页与我的 */
export function hasPerm(code) {
	if (!code) return true
	const list = storedPermissions()
	if (list === null) return true
	return list.indexOf(code) >= 0
}
