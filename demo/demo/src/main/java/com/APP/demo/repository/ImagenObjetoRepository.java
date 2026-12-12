package com.APP.demo.repository;

import com.APP.demo.entity.ImagenObjeto;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ImagenObjetoRepository extends JpaRepository<ImagenObjeto, Long> {

    List<ImagenObjeto> findByObjetoId(Long idObjeto);
}
