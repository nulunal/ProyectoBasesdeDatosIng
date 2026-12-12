package com.APP.demo.repository.projection;

import java.math.BigDecimal;

public interface ResumenWalletUsuarioProjection {
    Long getIdUsuario();
    String getNombres();
    String getApellidos();
    Long getNumeroWallets();
    BigDecimal getDineroTotal();
}
