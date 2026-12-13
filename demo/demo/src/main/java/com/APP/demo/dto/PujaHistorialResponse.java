package com.APP.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Getter
@AllArgsConstructor
public class PujaHistorialResponse {
    private Long idOrden;
    private Long idSubasta;
    private String tituloObjeto;
    private String postor;
    private BigDecimal precio;
    private LocalDateTime fecha;
}
