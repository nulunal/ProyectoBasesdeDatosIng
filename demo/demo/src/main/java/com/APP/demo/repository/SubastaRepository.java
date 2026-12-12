package com.APP.demo.repository;

import com.APP.demo.entity.Subasta;
import com.APP.demo.entity.enums.EstadoSubasta;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.List;

public interface SubastaRepository extends JpaRepository<Subasta, Long> {

    List<Subasta> findByEstado(EstadoSubasta estado);

    boolean existsByObjetoIdAndEstadoIn(Long idObjeto, List<EstadoSubasta> estados);

    @Query(value = "SELECT fn_siguiente_puja_minima(:idSubasta)", nativeQuery = true)
    BigDecimal obtenerSiguientePujaMinima(@Param("idSubasta") Long idSubasta);

    @Query(value = "SELECT fn_obtener_lider_subasta(:idSubasta)", nativeQuery = true)
    String obtenerLiderSubasta(@Param("idSubasta") Long idSubasta);

    @Query(value = "SELECT fn_ingresos_netos_vendedor(:idUsuario)", nativeQuery = true)
    BigDecimal obtenerIngresosNetosVendedor(@Param("idUsuario") Long idUsuario);
}
