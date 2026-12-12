package com.APP.demo.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "CATEGORIA_OBJETO")
@Getter
@Setter
@NoArgsConstructor
public class CategoriaObjeto {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "Nombre", nullable = false, length = 64)
    private String nombre;

    @Column(name = "Descripcion", nullable = false, length = 255)
    private String descripcion;

    @OneToMany(mappedBy = "categoria", fetch = FetchType.LAZY)
    private List<ObjetoCategoria> objetoCategorias = new ArrayList<>();
}
