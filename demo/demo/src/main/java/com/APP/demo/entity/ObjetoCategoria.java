package com.APP.demo.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "categorias")
@Getter
@Setter
@NoArgsConstructor
public class ObjetoCategoria {

    @EmbeddedId
    private ObjetoCategoriaId id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("idObjeto")
    @JoinColumn(name = "id_objeto", nullable = false)
    private Objeto objeto;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("idCategoria")
    @JoinColumn(name = "id_categoria", nullable = false)
    private CategoriaObjeto categoria;
}
