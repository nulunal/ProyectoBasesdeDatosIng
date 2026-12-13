package com.APP.demo.repository.projection;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public interface CatalogoSubastaProjection {
    Long getIdSubasta();
    String getNombreObjeto();
    String getDescripcionObjeto();
    String getCategoria();
    BigDecimal getPrecioActual();
    String getEstadoSubasta();
    LocalDateTime getFechaFin();
    String getImagenUrl();
}
