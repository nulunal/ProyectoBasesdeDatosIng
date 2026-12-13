package com.APP.demo.service;

import com.APP.demo.dto.VentaResponse;
import com.APP.demo.entity.Orden;
import com.APP.demo.entity.Usuario;
import com.APP.demo.entity.Venta;
import com.APP.demo.repository.UsuarioRepository;
import com.APP.demo.repository.VentaRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class VentaService {

    private final VentaRepository ventaRepository;
    private final UsuarioRepository usuarioRepository;
    private final JdbcTemplate jdbcTemplate;

    @Transactional(readOnly = true)
    public List<VentaResponse> listarMisVentas(String correo) {
        Usuario usuario = usuarioRepository.findByCorreo(correo)
                .orElseThrow(() -> new EntityNotFoundException("Usuario no encontrado: " + correo));
        Long idUsuario = usuario.getId();

        return ventaRepository.findAll().stream()
                .filter(v -> esParticipante(v, idUsuario))
                .map(v -> toResponse(v, idUsuario))
                .toList();
    }

    public void actualizarEstadoEntrega(Long idVenta, String nuevoEstado) {
        jdbcTemplate.update("CALL sp_actualizar_estado_entrega(?, ?)", idVenta, nuevoEstado);
    }

    private boolean esParticipante(Venta v, Long idUsuario) {
        Orden orden = v.getOrden();
        boolean esVendedor = orden.getSubasta().getObjeto().getUsuario().getId().equals(idUsuario);
        boolean esComprador = orden.getSeguimientos().stream()
                .anyMatch(sp -> sp.getUsuario().getId().equals(idUsuario));
        return esVendedor || esComprador;
    }

    private VentaResponse toResponse(Venta v, Long idUsuario) {
        Orden orden = v.getOrden();
        boolean esVendedor = orden.getSubasta().getObjeto().getUsuario().getId().equals(idUsuario);
        return new VentaResponse(
                v.getId(),
                orden.getId(),
                orden.getSubasta().getId(),
                orden.getSubasta().getObjeto().getTitulo(),
                orden.getPrecio(),
                esVendedor ? "VENDEDOR" : "COMPRADOR",
                v.getEstadoTransaccion(),
                v.getFechaEntrega()
        );
    }
}
