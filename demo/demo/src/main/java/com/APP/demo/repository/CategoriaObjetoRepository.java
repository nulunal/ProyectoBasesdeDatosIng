package com.APP.demo.repository;

import com.APP.demo.entity.CategoriaObjeto;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface CategoriaObjetoRepository extends JpaRepository<CategoriaObjeto, Long> {

    Optional<CategoriaObjeto> findByNombreIgnoreCase(String nombre);
}
