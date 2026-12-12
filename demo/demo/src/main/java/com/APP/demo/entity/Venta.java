package com.APP.demo.entity;

import com.APP.demo.entity.enums.EstadoTransaccionVenta;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;

@Entity
@Table(name = "VENTAS")
@Getter
@Setter
@NoArgsConstructor
public class Venta {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_orden", nullable = false, unique = true)
    private Orden orden;

    @Enumerated(EnumType.STRING)
    @Column(name = "Estado_transaccion", nullable = false, length = 64)
    private EstadoTransaccionVenta estadoTransaccion;

    @Column(name = "fecha_entrega")
    private LocalDate fechaEntrega;
}
