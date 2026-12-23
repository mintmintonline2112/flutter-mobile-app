package com.example.backend.common.util;

import java.text.Normalizer;
import java.util.Locale;

/** Xử lý chuỗi dùng chung. */
public final class TextUtils {

    private TextUtils() {
    }

    /** Cắt khoảng trắng hai đầu; chuỗi rỗng thành null. */
    public static String trimToNull(String text) {
        return text == null || text.isBlank() ? null : text.strip();
    }

    /** Tìm chuỗi con, không phân biệt hoa thường và dấu tiếng Việt. */
    public static boolean containsIgnoreAccent(String text, String keyword) {
        return normalize(text).contains(normalize(keyword));
    }

    private static String normalize(String text) {
        return Normalizer.normalize(text, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT)
                .replace('đ', 'd');
    }
}
