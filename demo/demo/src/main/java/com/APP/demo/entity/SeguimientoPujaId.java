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
public class SeguimientoPujaId implements Serializable {

    @Column(name = "id_usuario", nullable = false)
    private Long idUsuario;

    @Column(name = "id_Ordenes", nullable = false)
    private Long idOrdenes;
}
