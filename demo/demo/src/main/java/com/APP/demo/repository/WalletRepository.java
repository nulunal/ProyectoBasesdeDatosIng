package com.APP.demo.repository;

import com.APP.demo.entity.Wallet;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

public interface WalletRepository extends JpaRepository<Wallet, Long> {

    List<Wallet> findByUsuarioId(Long idUsuario);

    Optional<Wallet> findByUsuarioIdAndDivisaIgnoreCase(Long idUsuario, String divisa);

    @Query(value = "SELECT fn_saldo_total_usuario(:idUsuario)", nativeQuery = true)
    BigDecimal obtenerSaldoTotalUsuario(@Param("idUsuario") Long idUsuario);

    @Query(value = "SELECT fn_verificar_saldo_suficiente(:idUsuario, :monto)", nativeQuery = true)
    Boolean verificarSaldoSuficiente(@Param("idUsuario") Long idUsuario, @Param("monto") BigDecimal monto);
}
