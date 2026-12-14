package com.supplychain.module.store.service.impl;

import cn.dev33.satoken.stp.SaTokenInfo;
import cn.dev33.satoken.stp.StpUtil;
import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.supplychain.common.enums.StatusEnum;
import com.supplychain.common.exception.BusinessException;
import com.supplychain.common.security.LoginAttemptGuard;
import com.supplychain.common.util.PasswordUtil;
import com.supplychain.module.store.dto.StoreLoginDTO;
import com.supplychain.module.store.entity.Store;
import com.supplychain.module.store.entity.StoreAccount;
import com.supplychain.module.store.mapper.StoreMapper;
import com.supplychain.module.store.service.StoreAuthService;
import com.supplychain.module.store.support.SingleStoreSupport;
import com.supplychain.module.store.vo.StoreChangePasswordVO;
import com.supplychain.module.store.vo.StoreLoginVO;
import com.supplychain.module.system.dto.AdminUserDTO;
import com.supplychain.module.system.entity.SysUser;
import com.supplychain.module.system.mapper.SysUserMapper;
import com.supplychain.module.system.service.PermissionService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.util.Collections;
import java.util.List;

/**
 * 门店端认证 Service 实现
 * 单店版门店端不再有独立账号表，登录走 sys_user，门店由配置固定
 *
 * @author supply-chain
 * @since 2026-06-18
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class StoreAuthServiceImpl implements StoreAuthService {

    /** 系统账号 Mapper，门店端与后台共用同一张 sys_user */
    private final SysUserMapper sysUserMapper;
    /** 门店 Mapper，用于校验固定门店是否存在且未被禁用 */
    private final StoreMapper storeMapper;
    /** 登录失败次数限制 */
    private final LoginAttemptGuard loginAttemptGuard;
    /** 权限查询，供小程序按角色初始化入口与按钮 */
    private final PermissionService permissionService;
    /** 单店边界，提供当前门店ID */
    private final SingleStoreSupport singleStoreSupport;

    /**
     * 门店端登录：用系统账号校验账号状态与密码（兼容旧版 MD5 并自动升级为 BCrypt），
     * 再校验固定门店可用性并建立会话
     */
    @Override
    public StoreLoginDTO login(StoreLoginVO vo) {
        loginAttemptGuard.checkAllowed("store", vo.getUsername());
        SysUser user = sysUserMapper.selectOne(
                new LambdaQueryWrapper<SysUser>().eq(SysUser::getUsername, vo.getUsername()));
        if (user == null) {
            loginAttemptGuard.recordFailure("store", vo.getUsername());
            throw new BusinessException("LOGIN_FAILED", "账号或密码错误");
        }
        if (StatusEnum.CommontStatus.DISABLED.getValue().equals(user.getStatus())) {
            throw new BusinessException("ACCOUNT_DISABLED", "账号已被禁用，请联系管理员");
        }
        if (!PasswordUtil.matches(vo.getPassword(), user.getPassword())) {
            loginAttemptGuard.recordFailure("store", vo.getUsername());
            throw new BusinessException("LOGIN_FAILED", "账号或密码错误");
        }
        if (PasswordUtil.shouldUpgrade(vo.getPassword(), user.getPassword())) {
            SysUser upgrade = new SysUser();
            upgrade.setId(user.getId());
            upgrade.setPassword(PasswordUtil.encode(vo.getPassword()));
            sysUserMapper.updateById(upgrade);
            log.info("[门店登录] 旧版密码哈希已升级为BCrypt, userId: {}", user.getId());
        }

        Long storeId = singleStoreSupport.currentStoreId();
        Store store = storeMapper.selectById(storeId);
        if (store == null) {
            throw new BusinessException("STORE_NOT_FOUND", "门店不存在");
        }
        if (StatusEnum.CommontStatus.DISABLED.getValue().equals(store.getStatus())) {
            throw new BusinessException("STORE_DISABLED", "门店已被禁用，请联系管理员");
        }

        StpUtil.login(user.getId(), "store");
        SaTokenInfo tokenInfo = StpUtil.getTokenInfo();

        // 下游门店接口仍按 StoreAccount 形状读取会话；单店版用系统账号合成一份
        StoreAccount account = toStoreAccount(user, storeId);
        StpUtil.getTokenSession().set("account", account);
        StpUtil.getTokenSession().set("user", user);
        StpUtil.getTokenSession().set("source", "store");
        StpUtil.getTokenSession().set("store", store);

        List<String> permissions = permissionService.getPermissionCodes(user.getId());
        if (permissions == null) {
            permissions = Collections.emptyList();
        }

        loginAttemptGuard.clear("store", vo.getUsername());
        log.info("[门店登录] 登录成功, userId: {}, storeId: {}", user.getId(), storeId);
        return StoreLoginDTO.builder()
                .token(tokenInfo.getTokenValue())
                .account(account)
                .user(toUserDTO(user))
                .store(store)
                .storeId(storeId)
                .permissions(permissions)
                .build();
    }

    /** 注销当前门店端登录会话 */
    @Override
    public void logout() {
        StpUtil.logout();
    }

    /**
     * 修改当前登录账号密码，校验旧密码与两次新密码一致性后以 BCrypt 存储
     */
    @Override
    public void changePassword(StoreChangePasswordVO vo) {
        Long userId = StpUtil.getLoginIdAsLong();

        SysUser user = sysUserMapper.selectById(userId);
        if (user == null) {
            throw new BusinessException("ACCOUNT_NOT_FOUND", "账号不存在");
        }
        if (!PasswordUtil.matches(vo.getOldPassword(), user.getPassword())) {
            throw new BusinessException("OLD_PASSWORD_ERROR", "旧密码错误");
        }
        if (!vo.getNewPassword().equals(vo.getConfirmPassword())) {
            throw new BusinessException("PASSWORD_MISMATCH", "新密码与确认密码不一致");
        }

        SysUser update = new SysUser();
        update.setId(userId);
        update.setPassword(PasswordUtil.encode(vo.getNewPassword()));
        sysUserMapper.updateById(update);

        // 密码已变更，PC 与小程序两端的旧 Token 一并失效
        StpUtil.logout(userId);
        log.info("[门店端] 账号密码修改成功, userId: {}", userId);
    }

    private StoreAccount toStoreAccount(SysUser user, Long storeId) {
        StoreAccount account = new StoreAccount();
        account.setId(user.getId());
        account.setStoreId(storeId);
        account.setAccount(user.getUsername());
        account.setContactName(user.getRealName());
        account.setContactPhone(user.getPhone());
        account.setStatus(user.getStatus());
        return account;
    }

    private AdminUserDTO toUserDTO(SysUser user) {
        return AdminUserDTO.builder()
                .id(user.getId())
                .username(user.getUsername())
                .realName(user.getRealName())
                .phone(user.getPhone())
                .email(user.getEmail())
                .roleId(user.getRoleId())
                .status(user.getStatus())
                .createTime(user.getCreateTime())
                .build();
    }
}
