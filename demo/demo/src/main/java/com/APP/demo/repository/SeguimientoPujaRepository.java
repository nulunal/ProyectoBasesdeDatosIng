package com.APP.demo.repository;

import com.APP.demo.entity.SeguimientoPuja;
import com.APP.demo.entity.SeguimientoPujaId;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface SeguimientoPujaRepository extends JpaRepository<SeguimientoPuja, SeguimientoPujaId> {

    List<SeguimientoPuja> findByUsuarioId(Long idUsuario);
}
