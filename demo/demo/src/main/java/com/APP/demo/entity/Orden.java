package com.APP.demo.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "ORDENES")
@Getter
@Setter
@NoArgsConstructor
public class Orden {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_subasta", nullable = false)
    private Subasta subasta;

    @Column(name = "Precio", nullable = false)
    private BigDecimal precio;

    @Column(name = "fecha", nullable = false)
    private LocalDateTime fecha;

    @OneToMany(mappedBy = "orden", fetch = FetchType.LAZY)
    private List<SeguimientoPuja> seguimientos = new ArrayList<>();

    @OneToOne(mappedBy = "orden", fetch = FetchType.LAZY)
    private Venta venta;
}
