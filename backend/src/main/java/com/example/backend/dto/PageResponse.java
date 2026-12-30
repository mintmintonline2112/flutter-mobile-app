package com.example.backend.dto;

import java.util.List;
import java.util.function.Function;

/** Một trang dữ liệu; page tính từ 0, total là số dòng của mọi trang. */
public record PageResponse<T>(List<T> items, int page, int size, long total) {

    private static final int MAX_SIZE = 100;

    public static int limitSize(int size) {
        return Math.clamp(size, 1, MAX_SIZE);
    }

    /** Trang vượt quá cuối (vd vừa xóa dòng cuối cùng) thì lùi về trang cuối. */
    public static int limitPage(int page, int size, long total) {
        long last = total == 0 ? 0 : (total - 1) / size;
        return (int) Math.clamp((long) page, 0L, last);
    }

    /** Cắt một trang từ danh sách đã lọc. */
    public static <E, T> PageResponse<T> slice(List<E> all, int page, int size, Function<E, T> mapper) {
        int limit = limitSize(size);
        int current = limitPage(page, limit, all.size());
        List<T> items = all.stream().skip((long) current * limit).limit(limit).map(mapper).toList();
        return new PageResponse<>(items, current, limit, all.size());
    }
}
