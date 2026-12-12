package com.APP.demo.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.Setter;

import java.math.BigDecimal;

@Getter
@Setter
public class PublicarSubastaRequest {

    @NotBlank(message = "El título es obligatorio")
    @Size(max = 50, message = "El título no puede superar 50 caracteres")
    private String titulo;

    @NotBlank(message = "La descripción es obligatoria")
    @Size(max = 255, message = "La descripción no puede superar 255 caracteres")
    private String descripcion;

    @NotNull(message = "La categoría es obligatoria")
    private Long idCategoria;

    @NotBlank(message = "La URL de imagen es obligatoria")
    @Size(max = 2048)
    private String urlImagen;

    @NotNull(message = "El precio inicial es obligatorio")
    @Positive(message = "El precio inicial debe ser mayor a cero")
    private BigDecimal precioInicial;

    @NotNull(message = "Los días de duración son obligatorios")
    @Positive(message = "La duración debe ser mayor a cero")
    private Integer diasDuracion;
}
