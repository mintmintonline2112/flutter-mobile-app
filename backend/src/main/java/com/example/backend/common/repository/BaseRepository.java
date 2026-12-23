package com.example.backend.common.repository;

import com.example.backend.common.exception.NotFoundException;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.repository.NoRepositoryBean;

/** Hàm dùng chung cho mọi repository. Thêm bảng mới chỉ cần kế thừa interface này. */
@NoRepositoryBean
public interface BaseRepository<T> extends JpaRepository<T, Integer> {

    /** Lấy theo id, không có thì báo lỗi 404. */
    default T getOrThrow(Integer id, String label) {
        return findById(id).orElseThrow(() -> NotFoundException.of(label, id));
    }
}
