package com.APP.demo.repository;

import com.APP.demo.entity.ObjetoCategoria;
import com.APP.demo.entity.ObjetoCategoriaId;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ObjetoCategoriaRepository extends JpaRepository<ObjetoCategoria, ObjetoCategoriaId> {

    List<ObjetoCategoria> findByObjetoId(Long idObjeto);

    List<ObjetoCategoria> findByCategoriaId(Long idCategoria);
}
