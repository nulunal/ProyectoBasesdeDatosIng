package com.APP.demo.dto;

import com.APP.demo.entity.enums.EstadoTransaccionVenta;
import lombok.AllArgsConstructor;
import lombok.Getter;

import java.math.BigDecimal;
import java.time.LocalDate;

@Getter
@AllArgsConstructor
public class VentaResponse {
    private Long id;
    private Long idOrden;
    private Long idSubasta;
    private String tituloObjeto;
    private BigDecimal precio;
    private String rolEnVenta;
    private EstadoTransaccionVenta estadoTransaccion;
    private LocalDate fechaEntrega;
}
