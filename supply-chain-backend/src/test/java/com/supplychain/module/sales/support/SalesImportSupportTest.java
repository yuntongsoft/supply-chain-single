package com.supplychain.module.sales.support;

import com.supplychain.module.sales.vo.SaleImportMappingVO;
import org.junit.jupiter.api.Test;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/**
 * 销售导入认列要钉住的口径：常见中文表头按别名表在本地认列；
 * 提交只认首行逐字命中的原表头；缺列提示只列必需的几项。
 *
 * @author supply-chain
 * @since 2026-12-07
 */
class SalesImportSupportTest {

    private final SalesImportSupport support = new SalesImportSupport();

    @Test
    void commonAliasesResolveLocally() {
        List<String> header = List.of("外部单号", "门店编码", "销售时间", "商品编码", "商品名称", "规格",
                "数量", "成交单价", "行折扣", "整单折扣", "备注");

        SalesImportSupport.Resolution resolution = support.resolve(header);

        assertTrue(support.hasRequired(resolution.layout()));
        assertEquals(11, resolution.mappings().size());
        assertEquals(0, resolution.layout().get(SalesImportSupport.EXTERNAL_NO));
        assertEquals(3, resolution.layout().get(SalesImportSupport.PRODUCT_CODE));
        assertEquals(7, resolution.layout().get(SalesImportSupport.SALE_PRICE));
        assertEquals(8, resolution.layout().get(SalesImportSupport.LINE_DISCOUNT));
        assertEquals(9, resolution.layout().get(SalesImportSupport.DOC_DISCOUNT));
    }

    @Test
    void applyProvidedOnlyAcceptsVerbatimHeadersAndKnownTargets() {
        List<String> header = List.of("外部单号", "门店编码", "销售时间", "商品编码", "数量", "成交单价");

        Map<String, Integer> layout = support.applyProvided(header, List.of(
                new SaleImportMappingVO.MappingItem("外部单号", "externalNo"),
                new SaleImportMappingVO.MappingItem("不存在的列", "storeCode"),
                new SaleImportMappingVO.MappingItem("商品编码", "不存在的目标"),
                new SaleImportMappingVO.MappingItem("数量", "qty"),
                new SaleImportMappingVO.MappingItem("成交单价", "成交单价")));

        assertEquals(3, layout.size());
        assertEquals(0, layout.get(SalesImportSupport.EXTERNAL_NO));
        assertEquals(4, layout.get(SalesImportSupport.QTY));
        assertEquals(5, layout.get(SalesImportSupport.SALE_PRICE));
    }

    @Test
    void missingRequiredLabelsCallOutEveryUnfilledMustHaveColumn() {
        Map<String, Integer> layout = new LinkedHashMap<>();
        layout.put(SalesImportSupport.EXTERNAL_NO, 0);
        layout.put(SalesImportSupport.STORE_CODE, 1);

        List<String> missing = support.missingRequiredLabels(layout);

        assertTrue(missing.contains("销售时间"));
        assertTrue(missing.contains("数量"));
        assertTrue(missing.contains("商品编码或商品名称"));
        assertFalse(support.hasRequired(layout));
    }

    @Test
    void unmappedHeadersSkipsColumnsAlreadyUsed() {
        List<String> header = List.of("外部单号", "无关列");

        assertEquals(List.of("无关列"),
                support.unmappedHeaders(header, Map.of(SalesImportSupport.EXTERNAL_NO, 0)));
    }
}
