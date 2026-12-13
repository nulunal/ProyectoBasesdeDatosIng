package com.APP.demo.repository;

import com.APP.demo.entity.Usuario;
import com.APP.demo.repository.projection.PerfilPublicoProjection;
import com.APP.demo.repository.projection.ResumenWalletUsuarioProjection;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface UsuarioRepository extends JpaRepository<Usuario, Long> {

    Optional<Usuario> findByCorreo(String correo);

    boolean existsByCorreo(String correo);

    @Query(value = """
            SELECT
                id_usuario AS idUsuario,
                Nombres AS nombres,
                Apellidos AS apellidos,
                numero_wallets AS numeroWallets,
                dinero_total AS dineroTotal
            FROM vista_resumen_wallets_usuario
            """, nativeQuery = true)
    List<ResumenWalletUsuarioProjection> obtenerResumenWalletsTodos();

    @Query(value = """
            SELECT
                id_usuario AS idUsuario,
                Nombres AS nombres,
                Apellidos AS apellidos,
                numero_wallets AS numeroWallets,
                dinero_total AS dineroTotal
            FROM vista_resumen_wallets_usuario
            WHERE id_usuario = :idUsuario
            """, nativeQuery = true)
    Optional<ResumenWalletUsuarioProjection> obtenerResumenWalletsPorUsuario(@Param("idUsuario") Long idUsuario);

    @Query(value = """
            SELECT
                id AS id,
                Nombres AS nombres,
                Apellidos AS apellidos,
                Fecha_ultimo_login AS fechaUltimoLogin
            FROM vista_perfiles_publicos
            """, nativeQuery = true)
    List<PerfilPublicoProjection> obtenerPerfilesPublicos();
}
