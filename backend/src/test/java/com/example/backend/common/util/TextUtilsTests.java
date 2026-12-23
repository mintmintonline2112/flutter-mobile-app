package com.example.backend.common.util;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

import org.junit.jupiter.api.Test;

class TextUtilsTests {

    @Test
    void searchIgnoresCaseAndVietnameseAccents() {
        assertTrue(TextUtils.containsIgnoreAccent("Tiền mặt", "TIEN"));
        assertTrue(TextUtils.containsIgnoreAccent("Ví điện tử", "dien"));
        assertFalse(TextUtils.containsIgnoreAccent("Thẻ", "tien"));
    }

    @Test
    void blankBecomesNull() {
        assertNull(TextUtils.trimToNull("  "));
    }
}
