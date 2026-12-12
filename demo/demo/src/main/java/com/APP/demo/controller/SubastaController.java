package com.APP.demo.controller;

import com.APP.demo.dto.PublicarSubastaRequest;
import com.APP.demo.dto.PujaRequest;
import com.APP.demo.dto.SubastaResponse;
import com.APP.demo.entity.enums.EstadoSubasta;
import com.APP.demo.service.SubastaService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/subastas")
@RequiredArgsConstructor
public class SubastaController {

    private final SubastaService subastaService;

    @GetMapping
    public ResponseEntity<List<SubastaResponse>> listar(@RequestParam(required = false) EstadoSubasta estado) {
        return ResponseEntity.ok(subastaService.listarSubastas(estado));
    }

    @GetMapping("/{id}")
    public ResponseEntity<SubastaResponse> obtenerPorId(@PathVariable Long id) {
        return ResponseEntity.ok(subastaService.obtenerPorId(id));
    }

    @GetMapping("/{id}/siguiente-puja")
    public ResponseEntity<Map<String, BigDecimal>> siguientePujaMinima(@PathVariable Long id) {
        BigDecimal siguiente = subastaService.obtenerSiguientePujaMinima(id);
        return ResponseEntity.ok(Map.of("siguientePujaMinima", siguiente != null ? siguiente : BigDecimal.ZERO));
    }

    @GetMapping("/{id}/lider")
    public ResponseEntity<Map<String, String>> lider(@PathVariable Long id) {
        String lider = subastaService.obtenerLiderSubasta(id);
        return ResponseEntity.ok(Map.of("lider", lider != null ? lider : "Sin pujas"));
    }

    @PostMapping
    public ResponseEntity<Map<String, String>> publicar(
            Authentication authentication,
            @Valid @RequestBody PublicarSubastaRequest request
    ) {
        subastaService.publicarSubasta(authentication.getName(), request);
        return ResponseEntity.status(HttpStatus.CREATED).body(Map.of("mensaje", "Subasta publicada correctamente"));
    }

    @PostMapping("/{id}/puja")
    public ResponseEntity<Map<String, String>> pujar(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody PujaRequest request
    ) {
        subastaService.realizarPuja(authentication.getName(), id, request);
        return ResponseEntity.ok(Map.of("mensaje", "Puja registrada correctamente"));
    }

    @PostMapping("/{id}/cerrar")
    public ResponseEntity<Map<String, String>> cerrar(
            @PathVariable Long id,
            @RequestParam(defaultValue = "COP") String divisa
    ) {
        subastaService.cerrarYLiquidar(id, divisa);
        return ResponseEntity.ok(Map.of("mensaje", "Subasta cerrada y liquidada correctamente"));
    }
}
