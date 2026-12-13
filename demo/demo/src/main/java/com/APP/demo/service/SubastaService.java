package com.APP.demo.service;

import com.APP.demo.dto.PublicarSubastaRequest;
import com.APP.demo.dto.PujaHistorialResponse;
import com.APP.demo.dto.PujaRequest;
import com.APP.demo.dto.SubastaResponse;
import com.APP.demo.entity.ImagenObjeto;
import com.APP.demo.entity.Orden;
import com.APP.demo.entity.Subasta;
import com.APP.demo.entity.Usuario;
import com.APP.demo.entity.enums.EstadoSubasta;
import com.APP.demo.repository.OrdenRepository;
import com.APP.demo.repository.SeguimientoPujaRepository;
import com.APP.demo.repository.SubastaRepository;
import com.APP.demo.repository.UsuarioRepository;
import com.APP.demo.repository.projection.CatalogoSubastaProjection;
import jakarta.persistence.EntityNotFoundException;
import lombok.RequiredArgsConstructor;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.Semaphore;
import java.util.concurrent.TimeUnit;

@Service
@RequiredArgsConstructor
public class SubastaService {

    private final SubastaRepository subastaRepository;
    private final OrdenRepository ordenRepository;
    private final SeguimientoPujaRepository seguimientoPujaRepository;
    private final UsuarioRepository usuarioRepository;
    private final JdbcTemplate jdbcTemplate;

    // Un semáforo justo (FIFO) por cada subasta para serializar pujas concurrentes
    private final ConcurrentHashMap<Long, Semaphore> semaforosPorSubasta = new ConcurrentHashMap<>();

    @Transactional(readOnly = true)
    public List<SubastaResponse> listarSubastas(
            String texto,
            String categoria,
            EstadoSubasta estado,
            BigDecimal precioMin,
            BigDecimal precioMax,
            String orden
    ) {
        String textoNorm = (texto == null || texto.isBlank()) ? null : texto.trim();
        String categoriaNorm = (categoria == null || categoria.isBlank()) ? null : categoria.trim();
        String estadoNorm = (estado == null) ? null : estado.name();
        String ordenNorm = (orden == null || orden.isBlank()) ? "recientes" : orden.trim();

        return subastaRepository.filtrarSubastasSql(
                        textoNorm,
                        categoriaNorm,
                        estadoNorm,
                        precioMin,
                        precioMax,
                        ordenNorm
                ).stream()
                .map(this::toResponse)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<CatalogoSubastaProjection> obtenerCatalogoDesdeVista() {
        return subastaRepository.obtenerCatalogoDesdeVista();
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

        Semaphore semaphore = semaforosPorSubasta.computeIfAbsent(idSubasta, k -> new Semaphore(1, true));
        boolean adquirido = false;
        try {
            adquirido = semaphore.tryAcquire(5, TimeUnit.SECONDS);
            if (!adquirido) {
                throw new IllegalStateException("Otra puja está en proceso para esta subasta. Intenta de nuevo.");
            }
            jdbcTemplate.update(
                    "CALL sp_realizar_puja(?, ?, ?, ?)",
                    usuario.getId(),
                    idSubasta,
                    request.getMonto(),
                    divisa
            );
        } catch (InterruptedException ex) {
            Thread.currentThread().interrupt();
            throw new IllegalStateException("La puja fue interrumpida mientras esperaba turno.");
        } finally {
            if (adquirido) {
                semaphore.release();
            }
        }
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

    @Transactional(readOnly = true)
    public List<PujaHistorialResponse> listarPujasSubasta(Long idSubasta) {
        return ordenRepository.findBySubastaIdOrderByPrecioDescFechaAsc(idSubasta).stream()
                .map(this::toPujaHistorial)
                .toList();
    }

    @Transactional(readOnly = true)
    public List<PujaHistorialResponse> listarMisPujas(String correo) {
        Usuario usuario = buscarUsuarioPorCorreo(correo);
        return seguimientoPujaRepository.findByUsuarioId(usuario.getId()).stream()
                .map(sp -> toPujaHistorial(sp.getOrden()))
                .sorted((a, b) -> b.getFecha().compareTo(a.getFecha()))
                .toList();
    }

    private PujaHistorialResponse toPujaHistorial(Orden orden) {
        String postor = orden.getSeguimientos().stream()
                .findFirst()
                .map(sp -> sp.getUsuario().getNombres() + " " + sp.getUsuario().getApellidos())
                .orElse("Desconocido");
        return new PujaHistorialResponse(
                orden.getId(),
                orden.getSubasta().getId(),
                orden.getSubasta().getObjeto().getTitulo(),
                postor,
                orden.getPrecio(),
                orden.getFecha()
        );
    }

    private SubastaResponse toResponse(Subasta s) {
        List<String> imagenes = s.getObjeto().getImagenes().stream()
                .map(ImagenObjeto::getUrl)
                .toList();
        List<String> categorias = s.getObjeto().getObjetoCategorias().stream()
                .map(oc -> oc.getCategoria().getNombre())
                .toList();

        return new SubastaResponse(
                s.getId(),
                s.getObjeto().getId(),
                s.getObjeto().getTitulo(),
                s.getObjeto().getDescripcion(),
                imagenes,
                categorias,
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
