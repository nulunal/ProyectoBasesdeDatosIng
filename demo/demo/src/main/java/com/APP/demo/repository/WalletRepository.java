package com.APP.demo.repository;

import com.APP.demo.entity.Wallet;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface WalletRepository extends JpaRepository<Wallet, Long> {

    List<Wallet> findByUsuarioId(Long idUsuario);

    Optional<Wallet> findByUsuarioIdAndDivisaIgnoreCase(Long idUsuario, String divisa);
}
