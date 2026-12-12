package com.APP.demo.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

import java.math.BigDecimal;

@Getter
@AllArgsConstructor
public class WalletResponse {
    private Long id;
    private String divisa;
    private BigDecimal saldo;
}
