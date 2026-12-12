package com.APP.demo.service;

import com.APP.demo.dto.PublicarSubastaRequest;
import com.APP.demo.dto.PujaRequest;
import com.APP.demo.dto.SubastaResponse;
import com.APP.demo.entity.Subasta;
import com.APP.demo.entity.Usuario;
import com.APP.demo.entity.enums.EstadoSubasta;
import com.APP.demo.repository.SubastaRepository;
import com.APP.demo.repository.UsuarioRepository;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;

@Service
@RequiredArgsConstructor
public class SubastaService {

    private final SubastaRepository subastaRepository;
    private final UsuarioRepository usuarioRepository;
    private final JdbcTemplate jdbcTemplate;

    @Transactional(readOnly = true)
    public List<SubastaResponse> listarSubastas(EstadoSubasta estado) {
        List<Subasta> subastas = (estado != null)
                ? subastaRepository.findByEstado(estado)
                : subastaRepository.findAll();
        return subastas.stream().map(this::toResponse).toList();
    }

    @Transactional(readOnly = true)
    public SubastaResponse obtenerPorId(Long id) {
        Subasta subasta = subastaRepository.findById(id)
                .orElseThrow(() -> new EntityNotFoundException("Subasta no encontrada con id: " + id));
        return toResponse(subasta);
    }

    public void publicarSubasta(String correo, PublicarSubastaRequest request) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        jdbcTemplate.update(
                "CALL sp_publicar_articulo_subasta(?, ?, ?, ?, ?, ?, ?)",
                usuario.getId(),
                request.getTitulo(),
                request.getDescripcion(),
                request.getIdCategoria(),
                request.getUrlImagen(),
                request.getPrecioInicial(),
                request.getDiasDuracion()
        );
    }

    public void realizarPuja(String correo, Long idSubasta, PujaRequest request) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        String divisa = (request.getDivisa() == null || request.getDivisa().isBlank())
                ? "COP"
                : request.getDivisa().trim().toUpperCase();
        jdbcTemplate.update(
                "CALL sp_realizar_puja(?, ?, ?, ?)",
                usuario.getId(),
                idSubasta,
                request.getMonto(),
                divisa
        );
    }

    public void cerrarYLiquidar(Long idSubasta, String divisa) {
        String divisaFinal = (divisa == null || divisa.isBlank())
                ? "COP"
                : divisa.trim().toUpperCase();
        jdbcTemplate.update("CALL sp_cerrar_y_liquidar_subasta(?, ?)", idSubasta, divisaFinal);
    }

    public BigDecimal obtenerSiguientePujaMinima(Long idSubasta) {
        return subastaRepository.obtenerSiguientePujaMinima(idSubasta);
    }

    public String obtenerLiderSubasta(Long idSubasta) {
        return subastaRepository.obtenerLiderSubasta(idSubasta);
    }

    private SubastaResponse toResponse(Subasta s) {
        return new SubastaResponse(
                s.getId(),
                s.getObjeto().getId(),
                s.getObjeto().getTitulo(),
                s.getObjeto().getDescripcion(),
                s.getPrecioInicial(),
                s.getPrecioActual(),
                s.getEstado(),
                s.getFechaInicio(),
                s.getFechaFin()
        );
    }

    private Usuario buscarUsuarioPorCorreo(String correo) {
        return usuarioRepository.findByCorreo(correo)
                .orElseThrow(() -> new EntityNotFoundException("Usuario no encontrado: " + correo));
    }
}
