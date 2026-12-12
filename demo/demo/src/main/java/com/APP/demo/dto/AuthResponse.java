package com.APP.demo.dto;

import com.APP.demo.entity.enums.RolUsuario;
import lombok.AllArgsConstructor;
import lombok.Getter;

@Getter
@AllArgsConstructor
public class AuthResponse {
    private String token;
    private Long idUsuario;
    private String correo;
    private RolUsuario rol;
}
