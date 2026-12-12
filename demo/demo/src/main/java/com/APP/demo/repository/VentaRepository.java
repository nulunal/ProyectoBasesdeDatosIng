package com.APP.demo.repository;

import com.APP.demo.entity.Venta;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface VentaRepository extends JpaRepository<Venta, Long> {

    Optional<Venta> findByOrdenId(Long idOrden);
}
