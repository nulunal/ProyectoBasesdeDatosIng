package com.APP.demo.repository.projection;

import java.time.LocalDate;

public interface PerfilPublicoProjection {
    Long getId();
    String getNombres();
    String getApellidos();
    LocalDate getFechaUltimoLogin();
}
