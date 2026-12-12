package com.APP.demo.entity;

import com.APP.demo.entity.enums.RolUsuario;
import com.APP.demo.entity.enums.Sexo;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "USUARIOS")
@Getter
@Setter
@NoArgsConstructor
public class Usuario {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "Nombres", nullable = false, length = 255)
    private String nombres;

    @Enumerated(EnumType.STRING)
    @Column(name = "Sexo", nullable = false, length = 1)
    private Sexo sexo;

    @Column(name = "Apellidos", nullable = false, length = 255)
    private String apellidos;

    @Column(name = "Correo", nullable = false, unique = true, length = 255)
    private String correo;

    @Column(name = "Password", nullable = false, length = 255)
    private String password;

    @Enumerated(EnumType.STRING)
    @Column(name = "Rol", nullable = false, length = 20)
    private RolUsuario rol = RolUsuario.USER;

    @Column(name = "Fecha_registro", nullable = false)
    private LocalDate fechaRegistro;

    @Column(name = "Fecha_ultimo_login", nullable = false)
    private LocalDate fechaUltimoLogin;

    @OneToMany(mappedBy = "usuario", fetch = FetchType.LAZY)
    private List<Wallet> wallets = new ArrayList<>();

    @OneToMany(mappedBy = "usuario", fetch = FetchType.LAZY)
    private List<Objeto> objetos = new ArrayList<>();

    @OneToMany(mappedBy = "usuario", fetch = FetchType.LAZY)
    private List<SeguimientoPuja> pujas = new ArrayList<>();
}
