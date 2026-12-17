package com.supplychain.common.util;

import java.util.List;
import java.util.stream.Collectors;

/**
 * 单据商品摘要的统一口径：最多列出前三件商品名，还有更多时补「等」。
 * 项数由 DTO 上的 itemCount / productCount 单独承载，摘要里不重复带数字。
 */
public final class ProductSummaryUtil {

    private static final int NAMED_LIMIT = 3;

    private ProductSummaryUtil() {
    }

    public static String of(List<String> productNames) {
        List<String> distinct = productNames.stream()
                .filter(name -> name != null && !name.isEmpty())
                .distinct()
                .collect(Collectors.toList());
        if (distinct.isEmpty()) {
            return "";
        }
        String joined = String.join("、", distinct.stream().limit(NAMED_LIMIT).collect(Collectors.toList()));
        return distinct.size() > NAMED_LIMIT ? joined + " 等" : joined;
    }
}
