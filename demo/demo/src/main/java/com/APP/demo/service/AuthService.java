package com.APP.demo.service;

import com.APP.demo.dto.AuthResponse;
import com.APP.demo.dto.LoginRequest;
import com.APP.demo.dto.RegisterRequest;
import com.APP.demo.entity.Usuario;
import com.APP.demo.entity.enums.RolUsuario;
import com.APP.demo.repository.UsuarioRepository;
import com.APP.demo.security.CustomUserDetailsService;
import com.APP.demo.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UsuarioRepository usuarioRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final AuthenticationManager authenticationManager;
    private final CustomUserDetailsService userDetailsService;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        if (usuarioRepository.existsByCorreo(request.getCorreo())) {
            throw new IllegalArgumentException("Ya existe un usuario registrado con ese correo.");
        }

        RolUsuario rolAsignado = request.getRol() != null ? request.getRol() : RolUsuario.COMPRADOR;
        if (rolAsignado == RolUsuario.ADMIN) {
            throw new IllegalArgumentException("No está permitido registrarse directamente como ADMIN.");
        }

        Usuario usuario = new Usuario();
        usuario.setNombres(request.getNombres());
        usuario.setApellidos(request.getApellidos());
        usuario.setSexo(request.getSexo());
        usuario.setCorreo(request.getCorreo());
        usuario.setPassword(passwordEncoder.encode(request.getPassword()));
        usuario.setRol(rolAsignado);
        usuario.setFechaRegistro(LocalDate.now());
        usuario.setFechaUltimoLogin(LocalDate.now());

        Usuario guardado = usuarioRepository.save(usuario);
        UserDetails userDetails = userDetailsService.loadUserByUsername(guardado.getCorreo());
        String token = jwtService.generateToken(userDetails);

        return new AuthResponse(token, guardado.getId(), guardado.getCorreo(), guardado.getRol());
    }

    @Transactional
    public AuthResponse login(LoginRequest request) {
        authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getCorreo(), request.getPassword())
        );

        Usuario usuario = usuarioRepository.findByCorreo(request.getCorreo())
                .orElseThrow(() -> new IllegalArgumentException("Usuario no encontrado."));

        usuario.setFechaUltimoLogin(LocalDate.now());
        usuarioRepository.save(usuario);

        UserDetails userDetails = userDetailsService.loadUserByUsername(usuario.getCorreo());
        String token = jwtService.generateToken(userDetails);

        return new AuthResponse(token, usuario.getId(), usuario.getCorreo(), usuario.getRol());
    }
}
