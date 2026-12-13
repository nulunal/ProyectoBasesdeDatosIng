package com.APP.demo.controller;

import com.APP.demo.dto.RecargarWalletRequest;
import com.APP.demo.dto.WalletResponse;
import com.APP.demo.repository.projection.ResumenWalletUsuarioProjection;
import com.APP.demo.service.WalletService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/wallets")
@RequiredArgsConstructor
public class WalletController {

    private final WalletService walletService;

    @GetMapping("/mis-wallets")
    public ResponseEntity<List<WalletResponse>> misWallets(Authentication authentication) {
        return ResponseEntity.ok(walletService.listarWalletsPorCorreo(authentication.getName()));
    }

    @GetMapping("/resumen")
    public ResponseEntity<ResumenWalletUsuarioProjection> resumen(Authentication authentication) {
        return ResponseEntity.ok(walletService.obtenerResumenPorCorreo(authentication.getName()));
    }

    @GetMapping("/ingresos-netos")
    public ResponseEntity<Map<String, java.math.BigDecimal>> ingresosNetos(Authentication authentication) {
        return ResponseEntity.ok(Map.of("ingresosNetos", walletService.obtenerIngresosNetos(authentication.getName())));
    }

    @GetMapping("/saldo-total")
    public ResponseEntity<Map<String, java.math.BigDecimal>> saldoTotal(Authentication authentication) {
        return ResponseEntity.ok(Map.of("saldoTotal", walletService.obtenerSaldoTotal(authentication.getName())));
    }

    @GetMapping("/verificar-saldo")
    public ResponseEntity<Map<String, Boolean>> verificarSaldo(
            Authentication authentication,
            @RequestParam java.math.BigDecimal monto
    ) {
        return ResponseEntity.ok(Map.of("suficiente", walletService.verificarSaldoSuficiente(authentication.getName(), monto)));
    }

    @PostMapping("/recargar")
    public ResponseEntity<Map<String, String>> recargar(
            Authentication authentication,
            @Valid @RequestBody RecargarWalletRequest request
    ) {
        walletService.recargarWallet(authentication.getName(), request);
        return ResponseEntity.ok(Map.of("mensaje", "Wallet recargada correctamente"));
    }
}
