package com.APP.demo.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import lombok.AllArgsConstructor;
import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.io.Serializable;

@Embeddable
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@EqualsAndHashCode
public class ObjetoCategoriaId implements Serializable {

    @Column(name = "id_objeto", nullable = false)
    private Long idObjeto;

    @Column(name = "id_categoria", nullable = false)
    private Long idCategoria;
}
