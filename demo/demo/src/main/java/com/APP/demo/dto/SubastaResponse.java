package com.APP.demo.dto;

import com.APP.demo.entity.enums.EstadoSubasta;
import lombok.AllArgsConstructor;
import lombok.Getter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;

@Getter
@AllArgsConstructor
public class SubastaResponse {
    private Long id;
    private Long idObjeto;
    private String tituloObjeto;
    private String descripcionObjeto;
    private List<String> imagenes;
    private List<String> categorias;
    private BigDecimal precioInicial;
    private BigDecimal precioActual;
    private EstadoSubasta estado;
    private LocalDate fechaInicio;
    private LocalDateTime fechaFin;
}
