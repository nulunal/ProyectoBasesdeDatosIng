package com.APP.demo.repository;

import com.APP.demo.entity.Subasta;
import com.APP.demo.entity.enums.EstadoSubasta;
import com.APP.demo.repository.projection.CatalogoSubastaProjection;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.util.List;

public interface SubastaRepository extends JpaRepository<Subasta, Long> {

    List<Subasta> findByEstado(EstadoSubasta estado);

    @Query(value = """
            SELECT DISTINCT s.*
            FROM SUBASTA s
            INNER JOIN OBJETOS o ON o.id = s.id_objeto
            LEFT JOIN categorias oc ON oc.id_objeto = o.id
            LEFT JOIN CATEGORIA_OBJETO c ON c.id = oc.id_categoria
            WHERE (:texto IS NULL OR LOWER(o.Titulo) LIKE LOWER(CONCAT('%', :texto, '%'))
                   OR LOWER(o.Descripcion) LIKE LOWER(CONCAT('%', :texto, '%')))
              AND (:categoria IS NULL OR c.Nombre = :categoria)
              AND (:estado IS NULL OR s.Estado = :estado)
              AND (:precioMin IS NULL OR s.Precio_Actual >= :precioMin)
              AND (:precioMax IS NULL OR s.Precio_Actual <= :precioMax)
            ORDER BY
              CASE WHEN :orden = 'precio-asc' THEN s.Precio_Actual END ASC,
              CASE WHEN :orden = 'precio-desc' THEN s.Precio_Actual END DESC,
              CASE WHEN :orden = 'cierre-asc' THEN s.Fecha_fin END ASC,
              CASE WHEN :orden IS NULL OR :orden = 'recientes' THEN s.id END DESC
            """, nativeQuery = true)
    List<Subasta> filtrarSubastasSql(
            @Param("texto") String texto,
            @Param("categoria") String categoria,
            @Param("estado") String estado,
            @Param("precioMin") BigDecimal precioMin,
            @Param("precioMax") BigDecimal precioMax,
            @Param("orden") String orden
    );

    boolean existsByObjetoIdAndEstadoIn(Long idObjeto, List<EstadoSubasta> estados);

    @Query(value = "SELECT fn_siguiente_puja_minima(:idSubasta)", nativeQuery = true)
    BigDecimal obtenerSiguientePujaMinima(@Param("idSubasta") Long idSubasta);

    @Query(value = "SELECT fn_obtener_lider_subasta(:idSubasta)", nativeQuery = true)
    String obtenerLiderSubasta(@Param("idSubasta") Long idSubasta);

    @Query(value = "SELECT fn_ingresos_netos_vendedor(:idUsuario)", nativeQuery = true)
    BigDecimal obtenerIngresosNetosVendedor(@Param("idUsuario") Long idUsuario);

    @Query(value = """
            SELECT
                id_subasta AS idSubasta,
                nombre_objeto AS nombreObjeto,
                descripcion_objeto AS descripcionObjeto,
                categoria AS categoria,
                Precio_Actual AS precioActual,
                estado_subasta AS estadoSubasta,
                Fecha_fin AS fechaFin,
                imagen_url AS imagenUrl
            FROM vista_catalogo_subastas
            """, nativeQuery = true)
    List<CatalogoSubastaProjection> obtenerCatalogoDesdeVista();
}
