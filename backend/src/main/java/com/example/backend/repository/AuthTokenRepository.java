package com.example.backend.repository;

import com.example.backend.entity.AuthToken;
import java.time.LocalDateTime;
import java.util.Optional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface AuthTokenRepository extends JpaRepository<AuthToken, String> {

    /** Tên đăng nhập của token còn hạn. */
    @Query("select t.user.username from AuthToken t where t.tokenHash = :hash and t.expiresAt > :now")
    Optional<String> findUsername(String hash, LocalDateTime now);

    @Modifying
    @Query("delete from AuthToken t where t.expiresAt <= :now")
    void deleteExpired(LocalDateTime now);
}
