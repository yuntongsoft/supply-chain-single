package com.supplychain.module.sales.support;

import com.supplychain.module.sales.vo.SaleImportMappingVO;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 销售导入的表头认列：按别名表在本地认列，认不出的必需列由缺列提示交回人工处理。
 * 认列结论回显给前端确认后，导入提交只按确认过的映射重放，保证「预览即落库」。
 *
 * @author supply-chain
 * @since 2026-12-07
 */
@Slf4j
@Component
public class SalesImportSupport {

    public static final String EXTERNAL_NO = "externalNo";
    public static final String STORE_CODE = "storeCode";
    public static final String SALE_TIME = "saleTime";
    public static final String PRODUCT_CODE = "productCode";
    public static final String PRODUCT_NAME = "productName";
    public static final String SPECIFICATION = "specification";
    public static final String QTY = "qty";
    public static final String SALE_PRICE = "salePrice";
    public static final String DOC_DISCOUNT = "docDiscount";
    public static final String LINE_DISCOUNT = "lineDiscount";
    public static final String REMARK = "remark";

    /** 目标列标识 → 中文名，列表里展示与缺列提示都用中文名 */
    private static final Map<String, String> LABELS = new LinkedHashMap<>();

    /** 归一后的中文名或英文标识 → 目标列标识，前端回传中文名或英文标识都能接 */
    private static final Map<String, String> TARGET_BY_KEY = new LinkedHashMap<>();

    /** 认列顺序即优先级：「整单折扣」要排在「折扣」前，否则会被行折扣的短别名抢走 */
    private static final List<String> TARGET_ORDER = List.of(
            EXTERNAL_NO, STORE_CODE, SALE_TIME, PRODUCT_CODE, PRODUCT_NAME, SPECIFICATION,
            QTY, SALE_PRICE, DOC_DISCOUNT, LINE_DISCOUNT, REMARK);

    private static final Map<String, String[]> ALIASES = new LinkedHashMap<>();

    static {
        LABELS.put(EXTERNAL_NO, "外部单号");
        LABELS.put(STORE_CODE, "门店编码");
        LABELS.put(SALE_TIME, "销售时间");
        LABELS.put(PRODUCT_CODE, "商品编码");
        LABELS.put(PRODUCT_NAME, "商品名称");
        LABELS.put(SPECIFICATION, "规格");
        LABELS.put(QTY, "数量");
        LABELS.put(SALE_PRICE, "成交单价");
        LABELS.put(DOC_DISCOUNT, "整单折扣");
        LABELS.put(LINE_DISCOUNT, "行折扣");
        LABELS.put(REMARK, "备注");

        ALIASES.put(EXTERNAL_NO, new String[]{
                "外部单号", "外部订单号", "原单号", "小票号", "交易单号", "订单编号", "单据编号", "销售单号", "单号"});
        ALIASES.put(STORE_CODE, new String[]{
                "门店编码", "门店编号", "门店代码", "店铺编码", "店铺编号", "门店", "店铺"});
        ALIASES.put(SALE_TIME, new String[]{
                "销售时间", "交易时间", "成交时间", "销售日期", "交易日期", "日期", "时间"});
        ALIASES.put(PRODUCT_CODE, new String[]{
                "商品编码", "产品编码", "物料编码", "商品编号", "产品编号", "货号", "条码", "条形码", "sku", "编码", "编号"});
        ALIASES.put(PRODUCT_NAME, new String[]{
                "商品名称", "产品名称", "物料名称", "货品名称", "品名", "名称", "商品"});
        ALIASES.put(SPECIFICATION, new String[]{"规格型号", "规格", "型号"});
        ALIASES.put(QTY, new String[]{"销售数量", "成交数量", "数量", "件数"});
        ALIASES.put(SALE_PRICE, new String[]{"成交单价", "销售单价", "售价", "单价", "价格"});
        ALIASES.put(DOC_DISCOUNT, new String[]{"整单折扣", "整单优惠", "总折扣", "单据折扣"});
        ALIASES.put(LINE_DISCOUNT, new String[]{"行折扣", "折扣金额", "行优惠", "折扣"});
        ALIASES.put(REMARK, new String[]{"备注说明", "备注", "说明"});

        LABELS.forEach((code, label) -> {
            TARGET_BY_KEY.put(normalize(code), code);
            TARGET_BY_KEY.put(normalize(label), code);
        });
    }

    /**
     * 解析表头：按别名表在本地认一遍，认不出的列留给缺列提示。
     */
    public Resolution resolve(List<String> header) {
        Map<String, Integer> layout = resolveLocal(header);
        return new Resolution(layout, mappingsOf(layout, header));
    }

    /**
     * 提交时按前端确认过的映射重放：只认文件首行逐字命中的原表头，目标列允许写中文名或英文标识。
     * 表头原文对不上说明文件已换过，宁可让这一列空着也不能凭一句话改列位。
     */
    public Map<String, Integer> applyProvided(List<String> header, Collection<SaleImportMappingVO.MappingItem> provided) {
        Map<String, Integer> layout = new LinkedHashMap<>();
        if (provided == null || provided.isEmpty()) {
            return layout;
        }
        Set<Integer> taken = new LinkedHashSet<>();
        for (SaleImportMappingVO.MappingItem item : provided) {
            if (item == null) {
                continue;
            }
            String code = codeOf(item.getTargetColumn());
            String source = normalize(item.getSourceHeader());
            if (code == null || source.isEmpty() || layout.containsKey(code)) {
                continue;
            }
            for (int index = 0; index < header.size(); index++) {
                if (!taken.contains(index) && source.equals(normalize(header.get(index)))) {
                    layout.put(code, index);
                    taken.add(index);
                    break;
                }
            }
        }
        return layout;
    }

    /** 缺列提示只列填不进去的必需项；认不出规格与备注不影响导入 */
    public List<String> missingRequiredLabels(Map<String, Integer> layout) {
        List<String> missing = new ArrayList<>(4);
        if (!layout.containsKey(EXTERNAL_NO)) {
            missing.add(LABELS.get(EXTERNAL_NO));
        }
        if (!layout.containsKey(STORE_CODE)) {
            missing.add(LABELS.get(STORE_CODE));
        }
        if (!layout.containsKey(SALE_TIME)) {
            missing.add(LABELS.get(SALE_TIME));
        }
        if (!layout.containsKey(QTY)) {
            missing.add(LABELS.get(QTY));
        }
        if (!layout.containsKey(PRODUCT_CODE) && !layout.containsKey(PRODUCT_NAME)) {
            missing.add(LABELS.get(PRODUCT_CODE) + "或" + LABELS.get(PRODUCT_NAME));
        }
        return missing;
    }

    public boolean hasRequired(Map<String, Integer> layout) {
        return missingRequiredLabels(layout).isEmpty();
    }

    public List<String> labelsOf(Collection<String> codes) {
        List<String> labels = new ArrayList<>(codes == null ? 0 : codes.size());
        if (codes != null) {
            for (String code : codes) {
                String label = LABELS.get(code);
                if (label != null) {
                    labels.add(label);
                }
            }
        }
        return labels;
    }

    public List<String> unmappedHeaders(List<String> header, Map<String, Integer> layout) {
        Set<Integer> used = new LinkedHashSet<>(layout.values());
        List<String> unmapped = new ArrayList<>();
        for (int index = 0; index < header.size(); index++) {
            String raw = text(header.get(index));
            if (raw != null && !used.contains(index)) {
                unmapped.add(raw);
            }
        }
        return unmapped;
    }

    /**
     * 归一：全角折半角，只留数字、字母与汉字并转小写。
     * 「商品编码」「商品编码SKU」「Product Code」要落到同一个可比较形态上
     */
    public static String normalize(String value) {
        if (value == null) {
            return "";
        }
        StringBuilder out = new StringBuilder(value.length());
        for (int index = 0; index < value.length(); index++) {
            char c = value.charAt(index);
            if (c >= 0xFF01 && c <= 0xFF5E) {
                c = (char) (c - 0xFEE0);
            }
            if (Character.isLetterOrDigit(c)) {
                out.append(Character.toLowerCase(c));
            }
        }
        return out.toString();
    }

    private Map<String, Integer> resolveLocal(List<String> header) {
        Map<String, Integer> layout = new LinkedHashMap<>();
        Set<Integer> taken = new LinkedHashSet<>();
        for (String target : TARGET_ORDER) {
            String[] aliases = ALIASES.get(target);
            // 两轮：先整格等于别名，再包含别名。一轮做完会让「数量」抢在「销售数量」之前
            for (int pass = 0; pass < 2 && !layout.containsKey(target); pass++) {
                for (int index = 0; index < header.size(); index++) {
                    if (taken.contains(index) || !headerHit(header.get(index), aliases, pass == 0)) {
                        continue;
                    }
                    layout.put(target, index);
                    taken.add(index);
                    break;
                }
            }
        }
        return layout;
    }

    private boolean headerHit(String cell, String[] aliases, boolean exactOnly) {
        String header = normalize(cell);
        if (header.isEmpty()) {
            return false;
        }
        if (PRODUCT_CODE.equals(aliases[0]) && isProductNameHeader(header)) {
            return false;
        }
        for (String alias : aliases) {
            String normalized = normalize(alias);
            if (exactOnly ? header.equals(normalized) : header.contains(normalized)) {
                return true;
            }
        }
        return false;
    }

    /**
     * 「商品名称」「品名」这类列不能被商品编码的「名称」「编码」泛别名抢走，
     * 名称类词根出现在编码列的判定里说明这一列其实是名称
     */
    private static boolean isProductNameHeader(String header) {
        return header.contains("名称") || header.contains("品名");
    }

    private List<SaleImportMappingVO.MappingItem> mappingsOf(Map<String, Integer> layout, List<String> header) {
        List<SaleImportMappingVO.MappingItem> mappings = new ArrayList<>(layout.size());
        for (String target : TARGET_ORDER) {
            Integer index = layout.get(target);
            if (index == null || index >= header.size()) {
                continue;
            }
            mappings.add(new SaleImportMappingVO.MappingItem(header.get(index), target));
        }
        return mappings;
    }

    private static String codeOf(String target) {
        return target == null ? null : TARGET_BY_KEY.get(normalize(target));
    }

    private static String text(Object value) {
        if (value == null) {
            return null;
        }
        String raw = String.valueOf(value).trim();
        return raw.isEmpty() ? null : raw;
    }

    /** 一次认列的结果：命中的列与对应的映射 */
    public record Resolution(Map<String, Integer> layout, List<SaleImportMappingVO.MappingItem> mappings) {
    }
}
