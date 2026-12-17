package com.supplychain.common.util;

import org.junit.jupiter.api.Test;

import java.util.Arrays;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * 摘要口径：最多三件、超三件补「等」，重名与缺名都不能让摘要变成「、乙」这类残句
 */
class ProductSummaryUtilTest {

    @Test
    void joinsUpToThreeNames() {
        assertEquals("甲", ProductSummaryUtil.of(List.of("甲")));
        assertEquals("甲、乙", ProductSummaryUtil.of(List.of("甲", "乙")));
        assertEquals("甲、乙、丙", ProductSummaryUtil.of(List.of("甲", "乙", "丙")));
    }

    @Test
    void appendsSuffixOnlyWhenNamesAreDropped() {
        assertEquals("甲、乙、丙 等", ProductSummaryUtil.of(List.of("甲", "乙", "丙", "丁")));
        // 四行明细但只有三件不同商品：全部名字都已列出，不该补「等」
        assertEquals("甲、乙、丙", ProductSummaryUtil.of(List.of("甲", "乙", "丙", "甲")));
    }

    @Test
    void toleratesMissingNames() {
        assertEquals("", ProductSummaryUtil.of(List.of()));
        assertEquals("", ProductSummaryUtil.of(Arrays.asList(null, "")));
        assertEquals("乙", ProductSummaryUtil.of(Arrays.asList(null, "乙", "")));
    }
}
