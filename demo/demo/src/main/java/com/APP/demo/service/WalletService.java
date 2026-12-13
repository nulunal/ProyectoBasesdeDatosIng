package com.APP.demo.service;

import com.APP.demo.dto.RecargarWalletRequest;
import com.APP.demo.dto.WalletResponse;
import com.APP.demo.entity.Usuario;
import com.APP.demo.repository.SubastaRepository;
import com.APP.demo.repository.UsuarioRepository;
import com.APP.demo.repository.WalletRepository;
import com.APP.demo.repository.projection.ResumenWalletUsuarioProjection;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class WalletService {

    private final WalletRepository walletRepository;
    private final UsuarioRepository usuarioRepository;
    private final SubastaRepository subastaRepository;
    private final JdbcTemplate jdbcTemplate;

    public List<WalletResponse> listarWalletsPorCorreo(String correo) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        return walletRepository.findByUsuarioId(usuario.getId()).stream()
                .map(w -> new WalletResponse(w.getId(), w.getDivisa(), w.getSaldo()))
                .toList();
    }

    public ResumenWalletUsuarioProjection obtenerResumenPorCorreo(String correo) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        return usuarioRepository.obtenerResumenWalletsPorUsuario(usuario.getId())
                .orElseThrow(() -> new EntityNotFoundException("Resumen de wallets no encontrado."));
    }

    public BigDecimal obtenerIngresosNetos(String correo) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        BigDecimal ingresos = subastaRepository.obtenerIngresosNetosVendedor(usuario.getId());
        return ingresos != null ? ingresos : BigDecimal.ZERO;
    }

    public BigDecimal obtenerSaldoTotal(String correo) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        BigDecimal total = walletRepository.obtenerSaldoTotalUsuario(usuario.getId());
        return total != null ? total : BigDecimal.ZERO;
    }

    public boolean verificarSaldoSuficiente(String correo, BigDecimal monto) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        Boolean suficiente = walletRepository.verificarSaldoSuficiente(usuario.getId(), monto);
        return Boolean.TRUE.equals(suficiente);
    }

    public void recargarWallet(String correo, RecargarWalletRequest request) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        jdbcTemplate.update(
                "CALL sp_recargar_wallet(?, ?, ?)",
                usuario.getId(),
                request.getDivisa().toUpperCase(),
                request.getMonto()
        );
    }

    private Usuario buscarUsuarioPorCorreo(String correo) {
        return usuarioRepository.findByCorreo(correo)
                .orElseThrow(() -> new EntityNotFoundException("Usuario no encontrado: " + correo));
    }
}
