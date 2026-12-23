package com.example.backend.common.util;

import java.math.BigDecimal;
import java.util.Collection;
import java.util.List;
import java.util.function.Function;
import java.util.function.Predicate;

/** Các thao tác Stream dùng chung. */
public final class StreamUtils {

    private StreamUtils() {
    }

    public static <T, R> List<R> mapToList(Collection<T> items, Function<? super T, ? extends R> mapper) {
        return items.stream().<R>map(mapper).toList();
    }

    public static <T> BigDecimal sum(Collection<T> items, Function<? super T, BigDecimal> getter) {
        return items.stream().map(getter).reduce(BigDecimal.ZERO, BigDecimal::add);
    }

    /** Điều kiện tìm kiếm không bắt buộc: giá trị null thì luôn đúng. */
    public static <T, V> Predicate<T> optionalFilter(V value, Function<V, Predicate<T>> filter) {
        return value == null ? item -> true : filter.apply(value);
    }
}
