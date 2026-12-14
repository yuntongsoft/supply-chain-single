/**
 * 登录时后端按角色下发的权限码快照，用于小程序端入口与按钮显隐。
 * 命中规则与后端 sys_menu.permission 一致（如 wmsOutbound:create）。
 */

function storedPermissions() {
	const info = uni.getStorageSync('userInfo') || {}
	return Array.isArray(info.permissions) ? info.permissions : null
}

/** 旧登录态没有权限快照时放行，避免升级后一登录只剩首页与我的 */
export function hasPerm(code) {
	if (!code) return true
	const list = storedPermissions()
	if (list === null) return true
	return list.indexOf(code) >= 0
}

/** 传入任一权限码命中即放行，用于同一入口可由多个角色抵达的场景 */
export function hasAnyPerm(codes) {
	if (!codes || codes.length === 0) return true
	return codes.some((code) => hasPerm(code))
}
