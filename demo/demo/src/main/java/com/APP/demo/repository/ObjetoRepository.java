package com.APP.demo.repository;

import com.APP.demo.entity.Objeto;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ObjetoRepository extends JpaRepository<Objeto, Long> {

    List<Objeto> findByUsuarioId(Long idUsuario);
}
