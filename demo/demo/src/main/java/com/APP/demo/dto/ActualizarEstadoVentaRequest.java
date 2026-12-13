package com.APP.demo.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class ActualizarEstadoVentaRequest {

    @NotBlank(message = "El nuevo estado es obligatorio (ej: EN_CAMINO, COMPLETADA)")
    private String nuevoEstado;
}
