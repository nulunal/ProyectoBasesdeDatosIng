package com.APP.demo.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "OBJETOS")
@Getter
@Setter
@NoArgsConstructor
public class Objeto {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_usuario", nullable = false)
    private Usuario usuario;

    @Column(name = "Titulo", nullable = false, length = 50)
    private String titulo;

    @Column(name = "Descripcion", nullable = false, length = 255)
    private String descripcion;

    @OneToMany(mappedBy = "objeto", fetch = FetchType.LAZY)
    private List<ImagenObjeto> imagenes = new ArrayList<>();

    @OneToMany(mappedBy = "objeto", fetch = FetchType.LAZY)
    private List<ObjetoCategoria> objetoCategorias = new ArrayList<>();

    @OneToMany(mappedBy = "objeto", fetch = FetchType.LAZY)
    private List<Subasta> subastas = new ArrayList<>();
}
