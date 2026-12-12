package com.APP.demo.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "SEGUIMIENTO_PUJAS")
@Getter
@Setter
@NoArgsConstructor
public class SeguimientoPuja {

    @EmbeddedId
    private SeguimientoPujaId id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("idUsuario")
    @JoinColumn(name = "id_usuario", nullable = false)
    private Usuario usuario;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @MapsId("idOrdenes")
    @JoinColumn(name = "id_Ordenes", nullable = false)
    private Orden orden;
}
