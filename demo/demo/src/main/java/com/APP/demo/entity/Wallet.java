package com.APP.demo.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "WALLETS")
@Getter
@Setter
@NoArgsConstructor
public class Wallet {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "id_usuario", nullable = false)
    private Usuario usuario;

    @Column(name = "Divisa", nullable = false, length = 255)
    private String divisa;

    @Column(name = "Saldo", nullable = false)
    private BigDecimal saldo;

    @OneToMany(mappedBy = "wallet", fetch = FetchType.LAZY)
    private List<Transaccion> transacciones = new ArrayList<>();
}
