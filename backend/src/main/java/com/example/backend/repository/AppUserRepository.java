package com.example.backend.repository;

import com.example.backend.common.repository.BaseRepository;
import com.example.backend.entity.AppUser;
import java.util.Optional;

public interface AppUserRepository extends BaseRepository<AppUser> {

    Optional<AppUser> findByUsername(String username);
}
