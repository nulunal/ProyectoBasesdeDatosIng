package com.APP.demo.entity;

import com.APP.demo.entity.enums.EstadoSubasta;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "SUBASTA")
@Getter
@Setter
@NoArgsConstructor
public class Subasta {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_objeto", nullable = false)
    private Objeto objeto;

    @Column(name = "Precio_Inicial", nullable = false)
    private BigDecimal precioInicial;

    @Column(name = "Precio_Actual", nullable = false)
    private BigDecimal precioActual;

    @Enumerated(EnumType.STRING)
    @Column(name = "Estado", nullable = false, length = 255)
    private EstadoSubasta estado;

    @Column(name = "Fecha_inicio", nullable = false)
    private LocalDate fechaInicio;

    @Column(name = "Fecha_fin", nullable = false)
    private LocalDateTime fechaFin;

    @OneToMany(mappedBy = "subasta", fetch = FetchType.LAZY)
    private List<Orden> ordenes = new ArrayList<>();
}
