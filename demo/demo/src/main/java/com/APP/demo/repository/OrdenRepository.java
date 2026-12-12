package com.APP.demo.repository;

import com.APP.demo.entity.Orden;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface OrdenRepository extends JpaRepository<Orden, Long> {

    List<Orden> findBySubastaIdOrderByPrecioDescFechaAsc(Long idSubasta);
}
