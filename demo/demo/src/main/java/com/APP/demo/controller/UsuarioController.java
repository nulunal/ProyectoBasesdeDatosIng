package com.APP.demo.controller;

import com.APP.demo.repository.UsuarioRepository;
import com.APP.demo.repository.projection.PerfilPublicoProjection;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/usuarios")
@RequiredArgsConstructor
public class UsuarioController {

    private final UsuarioRepository usuarioRepository;

    @GetMapping("/perfiles")
    public ResponseEntity<List<PerfilPublicoProjection>> listarPerfilesPublicos() {
        return ResponseEntity.ok(usuarioRepository.obtenerPerfilesPublicos());
    }
}
