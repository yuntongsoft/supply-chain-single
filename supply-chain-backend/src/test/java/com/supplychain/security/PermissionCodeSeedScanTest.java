package com.supplychain.security;

import cn.dev33.satoken.annotation.SaCheckPermission;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.springframework.core.annotation.AnnotatedElementUtils;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.lang.reflect.AnnotatedElement;
import java.lang.reflect.Method;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.regex.Pattern;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 权限码与种子数据对账门禁。
 * @SaCheckPermission 上写的每个码都必须在 sys_menu 种子里有对应记录，否则这个接口对所有角色都是 403：
 * 代码看着有权限控制，库里却没有可授的按钮，问题只在用户点进去时才暴露。整页门禁的菜单还要确认
 * 超级管理员拿得到，否则新库导完第一次打开后台就看不到成本页与毛利报表。
 *
 * @author supply-chain
 * @since 2026-12-15
 */
class PermissionCodeSeedScanTest {

    /** 整页门禁的菜单：权限码与菜单编码成对出现，缺一条就是「接口能调、页面进不去」 */
    private static final Map<String, String> GATED_MENUS = Map.of(
            "wmsCost:view", "wms_cost",
            "saleReport:view", "sale_report");

    /** 权限码的形状：至少两段冒号分隔，段内是字母数字与连字符 */
    private static final Pattern CODE = Pattern.compile("[A-Za-z][A-Za-z0-9]*(?::[A-Za-z0-9-]+)+");

    /** 授权语句里指向超级管理员的写法：按角色编码，或按种子固定的 id 1 */
    private static final Pattern SUPER_ADMIN = Pattern.compile("'SUPER_ADMIN'|\\bIN\\s*\\(\\s*1\\b|\\bVALUES\\s*\\(\\s*1\\s*,");

    /** 解析量下限：低于它说明 sql/ 没读全或正则失效，后面的对账会退化成空跑 */
    private static final int MIN_DECLARED_CODES = 60;
    private static final int MIN_SEEDED_CODES = 60;

    private static List<Class<?>> controllers;
    private static List<String> menuStatements;
    private static List<String> grantStatements;
    private static Set<String> seededCodes;

    @BeforeAll
    static void loadControllersAndSeed() throws Exception {
        controllers = AdminEndpointSurface.restControllers();
        List<String> statements = new ArrayList<>();
        try (Stream<Path> files = Files.list(sqlDir())) {
            List<Path> scripts = files.filter(path -> path.getFileName().toString().endsWith(".sql"))
                    .sorted()
                    .toList();
            assertTrue(scripts.size() >= 1, "sql/ 下没有任何脚本，种子对账无法进行");
            for (Path script : scripts) {
                statements.addAll(List.of(codeLinesOnly(read(script)).split(";")));
            }
        }
        menuStatements = statements.stream().filter(statement -> statement.contains("sys_menu")).toList();
        grantStatements = statements.stream()
                .filter(statement -> statement.contains("sys_role_menu"))
                .toList();
        seededCodes = new LinkedHashSet<>();
        for (String statement : menuStatements) {
            CODE.matcher(statement).results().map(match -> match.group()).forEach(seededCodes::add);
        }
    }

    @Test
    void everyDeclaredPermissionCodeIsSeedable() {
        List<String> declared = declaredCodes();
        assertTrue(declared.size() >= MIN_DECLARED_CODES,
                "只解析到 " + declared.size() + " 个权限码，注解写法或扫描面变了");
        assertTrue(seededCodes.size() >= MIN_SEEDED_CODES,
                "只解析到 " + seededCodes.size() + " 个种子权限码，sql/ 目录可能没读全");

        List<String> missing = declared.stream().filter(code -> !seededCodes.contains(code)).sorted().toList();
        assertTrue(missing.isEmpty(),
                "以下权限码没有 sys_menu 种子记录，任何角色都授不出去:\n" + String.join("\n", missing));
    }

    @Test
    void costAndMarginMenusAreGrantedToSuperAdmin() {
        for (Map.Entry<String, String> entry : GATED_MENUS.entrySet()) {
            String code = entry.getKey();
            String menuCode = entry.getValue();
            assertTrue(seededCodes.contains(code), code + " 没有作为菜单权限码种下");
            assertTrue(menuStatements.stream().anyMatch(statement -> statement.contains("'" + menuCode + "'")
                            && statement.contains("'" + code + "'")),
                    menuCode + " 菜单没有种下权限码 " + code);
            assertTrue(grantStatements.stream().anyMatch(statement -> statement.contains("'" + menuCode + "'")
                            && SUPER_ADMIN.matcher(statement).find()),
                    menuCode + " 没有授权给超级管理员，新库第一次打开就看不到这一页");
        }
    }

    /** 类级与方法级注解上的码都要收：类级兜读接口，方法级兜写接口 */
    private static List<String> declaredCodes() {
        Set<String> codes = new LinkedHashSet<>();
        for (Class<?> controller : controllers) {
            collect(controller, codes);
            for (Method method : controller.getDeclaredMethods()) {
                collect(method, codes);
            }
        }
        return List.copyOf(codes);
    }

    private static void collect(AnnotatedElement element, Set<String> codes) {
        SaCheckPermission declared =
                AnnotatedElementUtils.findMergedAnnotation(element, SaCheckPermission.class);
        if (declared != null) {
            codes.addAll(List.of(declared.value()));
        }
    }

    /** 注释里提到的权限码不算种下，按语句体对账 */
    private static String codeLinesOnly(String sql) {
        return sql.lines()
                .filter(line -> !line.stripLeading().startsWith("--"))
                .collect(Collectors.joining("\n"));
    }

    private static Path sqlDir() {
        Path local = Path.of("sql");
        if (Files.isDirectory(local)) {
            return local;
        }
        Path fromRepoRoot = Path.of("supply-chain-backend/sql");
        assertTrue(Files.isDirectory(fromRepoRoot), "静态门禁需能定位到 supply-chain-backend/sql");
        return fromRepoRoot;
    }

    private static String read(Path file) {
        try {
            return Files.readString(file, StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }
}
