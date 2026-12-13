package com.APP.demo.controller;

import com.APP.demo.dto.ActualizarEstadoVentaRequest;
import com.APP.demo.dto.VentaResponse;
import com.APP.demo.service.VentaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/ventas")
@RequiredArgsConstructor
public class VentaController {

    private final VentaService ventaService;

    @GetMapping("/mis-ventas")
    public ResponseEntity<List<VentaResponse>> misVentas(Authentication authentication) {
        return ResponseEntity.ok(ventaService.listarMisVentas(authentication.getName()));
    }

    @PostMapping("/{id}/estado")
    public ResponseEntity<Map<String, String>> actualizarEstado(
            @PathVariable Long id,
            @Valid @RequestBody ActualizarEstadoVentaRequest request
    ) {
        ventaService.actualizarEstadoEntrega(id, request.getNuevoEstado());
        return ResponseEntity.ok(Map.of("mensaje", "Estado de entrega actualizado correctamente"));
    }
}
