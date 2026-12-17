package com.supplychain.security;

import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;

import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 账号命名空间静态门禁：会话的建立与销毁都要带 u_/s_ 前缀，source 只许出现在日志归因里。
 * 这两条靠注释守不住——谁都能补一句 StpUtil.getLoginIdAsLong() 或 "admin".equals(getSource())，
 * 而 sys_user 与 supplier_account 各自自增，同号是常态：裸数字让 7 号供应商顶到 7 号员工，
 * 会话里的 source 又能被登录入口随意写，拿它判权限就等于把授权交给客户端入参。
 *
 * @author supply-chain
 * @since 2026-12-15
 */
class LoginIdNamespaceScanTest {

    /** 唯一允许直接读 loginId 原文的地方，其他代码要用 LoginUserUtil 的解析与谓词 */
    private static final String LOGIN_ID_READER = "com/supplychain/common/util/LoginUserUtil.java";

    /** sys_log.source 的写入方，只有它们可以读会话里的来源标记 */
    private static final List<String> SOURCE_READERS = List.of(
            "com/supplychain/common/aspect/OperationLogAspect.java",
            "com/supplychain/common/util/OperationLogUtil.java",
            "com/supplychain/common/util/LoginUserUtil.java");

    private static final Pattern RAW_LOGIN_ID = Pattern.compile("StpUtil\\.getLoginId(AsLong|AsNumber)\\s*\\(");
    private static final Pattern SESSION_WRITE = Pattern.compile("StpUtil\\.(login|logout)\\(([^)]*)\\)");
    private static final Pattern SOURCE_READ = Pattern.compile("get\\(\"source\"\\)|LoginUserUtil\\.getSource\\(\\)");

    @Test
    void loginIdMustNeverBeReadAsABareNumber() {
        List<String> violations = new ArrayList<>();
        int parsed = 0;
        for (Path file : sources()) {
            String path = relativize(file);
            Matcher raw = RAW_LOGIN_ID.matcher(read(file));
            while (raw.find()) {
                violations.add(path + " -> " + raw.group());
            }
            if (path.startsWith("com/supplychain/common/util/LoginUserUtil.java")) {
                parsed += count(read(file), "LoginIdUtil.");
            }
        }
        // 反向钉住：解析确实收在 LoginUserUtil 里，否则「一条都没扫到」和「全部合规」是同一条绿
        assertTrue(parsed >= 3, "LoginUserUtil 里只剩 " + parsed + " 处 LoginIdUtil 调用，解析口径可能已经散出去");
        assertTrue(violations.isEmpty(),
                "取登录账号要过 LoginUserUtil 的命名空间解析:\n" + String.join("\n", violations));
    }

    /**
     * loginId 原文只许在 LoginUserUtil 里读一次：拦截器与业务判定都用它的解析结果，
     * 否则任何一处都能拿裸数字当 sys_user ID 用，命名空间就白加了
     */
    @Test
    void loginIdIsParsedInExactlyOnePlace() {
        List<String> violations = new ArrayList<>();
        int reads = 0;
        for (Path file : sources()) {
            String path = relativize(file);
            String source = read(file);
            reads += count(source, "StpUtil.getLoginIdAsString()");
            if (LOGIN_ID_READER.equals(path)) {
                if (!source.contains("LoginIdUtil.")) {
                    violations.add(path + " 读 loginId 却没过 LoginIdUtil");
                }
                continue;
            }
            if (source.contains("StpUtil.getLoginIdAsString()")) {
                violations.add(path + " 直接读 loginId 原文");
            }
        }
        assertTrue(reads >= 3, "全仓只有 " + reads + " 处读 loginId 原文，扫描面可能没生效");
        assertTrue(violations.isEmpty(),
                "账号类型只能从 loginId 命名空间得出:\n" + String.join("\n", violations));
    }

    @Test
    void sessionsMustBeCreatedAndKilledWithTheirNamespace() {
        List<String> violations = new ArrayList<>();
        int named = 0;
        for (Path file : sources()) {
            Matcher session = SESSION_WRITE.matcher(read(file));
            while (session.find()) {
                String argument = session.group(2).trim();
                if (argument.isEmpty()) {
                    // 无参 logout 只踢当前会话，不涉及账号ID
                    continue;
                }
                if (argument.contains("LoginIdUtil.")) {
                    named++;
                } else {
                    violations.add(relativize(file) + " -> StpUtil." + session.group(1) + "(" + argument + ")");
                }
            }
        }
        assertTrue(named >= 7, "只有 " + named + " 处带命名空间的会话读写，建立与踢人的口子可能没收敛");
        assertTrue(violations.isEmpty(),
                "建立或按ID踢会话都要用 LoginIdUtil 拼出 u_/s_ 前缀，否则同号账号互相命中:\n"
                        + String.join("\n", violations));
    }

    @Test
    void sourceMustStayAnAuditLabel() {
        List<String> violations = new ArrayList<>();
        int reads = 0;
        for (Path file : sources()) {
            String path = relativize(file);
            Matcher read = SOURCE_READ.matcher(read(file));
            while (read.find()) {
                reads++;
                if (!SOURCE_READERS.contains(path)) {
                    violations.add(path + " -> " + read.group());
                }
            }
        }
        assertTrue(reads >= 4, "全仓只读到 " + reads + " 处来源标记，来源判定的写法可能已经换掉");
        assertTrue(violations.isEmpty(),
                "source 只用于 sys_log 归因与展示，授权要看权限码与 loginId 命名空间:\n"
                        + String.join("\n", violations));
    }

    private List<Path> sources() {
        Path root = sourceRoot();
        List<Path> files = new ArrayList<>();
        try (Stream<Path> stream = Files.walk(root)) {
            stream.filter(Files::isRegularFile).filter(p -> p.toString().endsWith(".java")).forEach(files::add);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
        assertTrue(files.size() >= 300, "只扫到 " + files.size() + " 个源文件，扫描面可能没读全");
        return files;
    }

    private int count(String source, String needle) {
        int total = 0;
        for (int i = source.indexOf(needle); i >= 0; i = source.indexOf(needle, i + needle.length())) {
            total++;
        }
        return total;
    }

    private Path sourceRoot() {
        Path direct = Path.of("src/main/java");
        if (Files.isDirectory(direct)) {
            return direct;
        }
        Path fromRepoRoot = Path.of("supply-chain-backend/src/main/java");
        assertTrue(Files.isDirectory(fromRepoRoot), "静态门禁需以 supply-chain-backend 为工作目录运行");
        return fromRepoRoot;
    }

    private String read(Path file) {
        try {
            return Files.readString(file, StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new UncheckedIOException(e);
        }
    }

    private String relativize(Path file) {
        return file.toString().replace('\\', '/')
                .replace(sourceRoot().toString().replace('\\', '/') + "/", "");
    }
}
