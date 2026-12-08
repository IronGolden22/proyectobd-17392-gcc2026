package com.proyectobd.backend.hitos;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.hitos.HitoDtos.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Servicio para hitos turisticos en coordenadas 3D, ficha integral y geodesia (HU-10 a HU-14).
 */
@Service
@Transactional(readOnly = true)
public class HitoService {

    private final JdbcTemplate jdbcTemplate;

    public HitoService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<HitoCatalogoDto> listarCatalogo(
            String estado,
            String municipio,
            String parroquia,
            String categoria,
            String estadoOperativo
    ) {
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            "SELECT * FROM ga_fn_catalogo_hitos(?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar)"
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, estado);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, municipio);
                    JdbcArrayHelper.setNullableVarchar(ps, 3, parroquia);
                    JdbcArrayHelper.setNullableVarchar(ps, 4, categoria);
                    JdbcArrayHelper.setNullableVarchar(ps, 5, estadoOperativo);
                    return ps;
                },
                (rs, rowNum) -> new HitoCatalogoDto(
                        rs.getString("nombre_estado"),
                        rs.getString("nombre_municipio"),
                        rs.getString("nombre_parroquia"),
                        rs.getString("nombre_hito"),
                        rs.getBigDecimal("latitud"),
                        rs.getBigDecimal("longitud"),
                        rs.getBigDecimal("altitud_msnm"),
                        rs.getString("estado_operativo"),
                        rs.getBoolean("libre_acceso"),
                        JdbcArrayHelper.toStringList(rs.getArray("categorias"))
                )
        );
    }

    public HitoFichaIntegralDto consultarFichaIntegral(
            String estado,
            String municipio,
            String parroquia,
            String nombreHito
    ) {
        List<HitoFichaIntegralDto> fichas = jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            "SELECT * FROM ga_fn_consultar_ficha_integral_hito(?::varchar, ?::varchar, ?::varchar, ?::varchar)"
                    );
                    ps.setString(1, estado.trim());
                    ps.setString(2, municipio.trim());
                    ps.setString(3, parroquia.trim());
                    ps.setString(4, nombreHito.trim());
                    return ps;
                },
                (rs, rowNum) -> {
                    String est = rs.getString("nombre_estado");
                    String mun = rs.getString("nombre_municipio");
                    String par = rs.getString("nombre_parroquia");
                    String hit = rs.getString("nombre_hito");

                    List<AnclajeRaDto> anclajes = jdbcTemplate.query(
                            """
                            SELECT codigo_recurso_3d, latitud_ra, longitud_ra, altitud_suelo,
                                   azimut, inclinacion, rotacion, radio_activacion_m, escala_visual
                              FROM punto_anclaje_ra
                             WHERE nombre_estado = ? AND nombre_municipio = ?
                               AND nombre_parroquia = ? AND nombre_hito = ?
                             ORDER BY codigo_recurso_3d
                            """,
                            (r, idx) -> new AnclajeRaDto(
                                    r.getString("codigo_recurso_3d"),
                                    r.getBigDecimal("latitud_ra"),
                                    r.getBigDecimal("longitud_ra"),
                                    r.getBigDecimal("altitud_suelo"),
                                    r.getBigDecimal("azimut"),
                                    r.getBigDecimal("inclinacion"),
                                    r.getBigDecimal("rotacion"),
                                    r.getBigDecimal("radio_activacion_m"),
                                    r.getBigDecimal("escala_visual")
                            ),
                            est, mun, par, hit
                    );

                    List<ParadaCercanaDto> paradas = jdbcTemplate.query(
                            """
                            SELECT pch.codigo_terminal, pt.nombre_descriptivo, pt.modalidad_transp,
                                   pch.distancia_metros, pt.estado_disponib
                              FROM parada_cercana_hito pch
                              JOIN parada_transporte pt ON pt.codigo_terminal = pch.codigo_terminal
                             WHERE pch.nombre_estado = ? AND pch.nombre_municipio = ?
                               AND pch.nombre_parroquia = ? AND pch.nombre_hito = ?
                             ORDER BY pch.distancia_metros ASC
                            """,
                            (r, idx) -> new ParadaCercanaDto(
                                    r.getString("codigo_terminal"),
                                    r.getString("nombre_descriptivo"),
                                    r.getString("modalidad_transp"),
                                    r.getBigDecimal("distancia_metros"),
                                    r.getString("estado_disponib")
                            ),
                            est, mun, par, hit
                    );

                    return new HitoFichaIntegralDto(
                            est,
                            mun,
                            par,
                            hit,
                            rs.getBigDecimal("latitud"),
                            rs.getBigDecimal("longitud"),
                            rs.getBigDecimal("altitud_msnm"),
                            rs.getString("estado_operativo"),
                            rs.getBoolean("libre_acceso"),
                            rs.getString("historia"),
                            JdbcArrayHelper.toStringList(rs.getArray("categorias")),
                            JdbcArrayHelper.toStringList(rs.getArray("horarios_visita")),
                            JdbcArrayHelper.toStringList(rs.getArray("cronograma_eventos")),
                            rs.getLong("cantidad_anclajes_ra"),
                            JdbcArrayHelper.toStringList(rs.getArray("rutas_asociadas")),
                            anclajes,
                            paradas
                    );
                }
        );

        if (fichas.isEmpty()) {
            throw new ResourceNotFoundException(
                    "Hito '" + nombreHito + "' en " + parroquia + ", " + municipio + ", " + estado + " no encontrado."
            );
        }
        return fichas.get(0);
    }

    @Transactional
    public HitoFichaIntegralDto registrarHito(RegistrarHitoRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_registrar_hito_completo(?::varchar, ?::varchar, ?::varchar, ?::varchar, " +
                            "?::numeric, ?::numeric, ?::numeric, ?::varchar, ?::boolean, ?::text, " +
                            "?::text[], ?::text[], ?::text[])"
            )) {
                ps.setString(1, req.nombreEstado().trim());
                ps.setString(2, req.nombreMunicipio().trim());
                ps.setString(3, req.nombreParroquia().trim());
                ps.setString(4, req.nombreHito().trim());
                ps.setBigDecimal(5, req.latitud());
                ps.setBigDecimal(6, req.longitud());
                ps.setBigDecimal(7, req.altitudMsnm());
                ps.setString(8, req.estadoOperativo().trim().toLowerCase());
                ps.setBoolean(9, req.libreAcceso());
                ps.setString(10, req.historia().trim());
                JdbcArrayHelper.setTextArray(ps, 11, con, req.categorias());
                JdbcArrayHelper.setTextArray(ps, 12, con, req.horarios() != null ? req.horarios() : List.of());
                JdbcArrayHelper.setTextArray(ps, 13, con,
                        req.cronogramaEventos() != null ? req.cronogramaEventos() : List.of());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return consultarFichaIntegral(
                req.nombreEstado(), req.nombreMunicipio(), req.nombreParroquia(), req.nombreHito()
        );
    }

    @Transactional
    public HitoFichaIntegralDto actualizarEstadoOperativo(ActualizarEstadoHitoRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_actualizar_estado_operativo_hito(?::varchar, ?::varchar, ?::varchar, ?::varchar, " +
                            "?::varchar, ?::text, ?::text[])"
            )) {
                ps.setString(1, req.nombreEstado().trim());
                ps.setString(2, req.nombreMunicipio().trim());
                ps.setString(3, req.nombreParroquia().trim());
                ps.setString(4, req.nombreHito().trim());
                ps.setString(5, req.nuevoEstado().trim().toLowerCase());
                JdbcArrayHelper.setNullableVarchar(ps, 6, req.nuevoEvento());
                JdbcArrayHelper.setTextArray(ps, 7, con, req.nuevosHorarios());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return consultarFichaIntegral(
                req.nombreEstado(), req.nombreMunicipio(), req.nombreParroquia(), req.nombreHito()
        );
    }

    public Distancia3dDto calcularDistancia3d(
            BigDecimal lat1, BigDecimal lon1, BigDecimal alt1,
            BigDecimal lat2, BigDecimal lon2, BigDecimal alt2
    ) {
        BigDecimal distancia3d = jdbcTemplate.queryForObject(
                "SELECT ga_fn_calcular_distancia_3d_m(?::numeric, ?::numeric, ?::numeric, ?::numeric, ?::numeric, ?::numeric)",
                BigDecimal.class,
                lat1, lon1, alt1, lat2, lon2, alt2
        );
        BigDecimal distancia2d = jdbcTemplate.queryForObject(
                "SELECT ga_fn_calcular_distancia_3d_m(?::numeric, ?::numeric, 0::numeric, ?::numeric, ?::numeric, 0::numeric)",
                BigDecimal.class,
                lat1, lon1, lat2, lon2
        );
        BigDecimal desnivel = alt2.subtract(alt1).abs().setScale(2, RoundingMode.HALF_UP);
        return new Distancia3dDto(
                lat1, lon1, alt1, lat2, lon2, alt2,
                distancia2d != null ? distancia2d : BigDecimal.ZERO,
                desnivel,
                distancia3d != null ? distancia3d : BigDecimal.ZERO
        );
    }

    public List<HitoCercano3dDto> buscarCercanos3d(
            BigDecimal latitud,
            BigDecimal longitud,
            BigDecimal altitudMsnm,
            BigDecimal radioMaxM
    ) {
        BigDecimal radio = radioMaxM != null ? radioMaxM : new BigDecimal("1000.0");
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            "SELECT * FROM ga_fn_buscar_hitos_cercanos_3d(?::numeric, ?::numeric, ?::numeric, ?::numeric)"
                    );
                    ps.setBigDecimal(1, latitud);
                    ps.setBigDecimal(2, longitud);
                    ps.setBigDecimal(3, altitudMsnm);
                    ps.setBigDecimal(4, radio);
                    return ps;
                },
                (rs, rowNum) -> new HitoCercano3dDto(
                        rs.getString("nombre_estado"),
                        rs.getString("nombre_municipio"),
                        rs.getString("nombre_parroquia"),
                        rs.getString("nombre_hito"),
                        rs.getBigDecimal("latitud"),
                        rs.getBigDecimal("longitud"),
                        rs.getBigDecimal("altitud_msnm"),
                        rs.getString("estado_operativo"),
                        rs.getBigDecimal("diferencia_alt_m"),
                        rs.getBigDecimal("distancia_3d_m")
                )
        );
    }

    public List<CoexistenciaVerticalGrupoDto> listarCoexistenciaVertical() {
        List<Map<String, Object>> rows = jdbcTemplate.queryForList(
                """
                SELECT h.latitud, h.longitud, h.nombre_estado, h.nombre_municipio, h.nombre_parroquia,
                       h.nombre_hito, h.altitud_msnm, h.estado_operativo, h.libre_acceso
                  FROM hito h
                  JOIN (
                      SELECT latitud, longitud
                        FROM hito
                       GROUP BY latitud, longitud
                      HAVING COUNT(*) > 1
                  ) grp ON grp.latitud = h.latitud AND grp.longitud = h.longitud
                 ORDER BY h.latitud, h.longitud, h.altitud_msnm ASC
                """
        );

        Map<String, List<HitoVerticalItemDto>> grouped = new LinkedHashMap<>();
        Map<String, BigDecimal[]> coords = new LinkedHashMap<>();
        for (Map<String, Object> row : rows) {
            BigDecimal lat = (BigDecimal) row.get("latitud");
            BigDecimal lon = (BigDecimal) row.get("longitud");
            String key = lat.toPlainString() + "|" + lon.toPlainString();
            coords.putIfAbsent(key, new BigDecimal[]{lat, lon});
            grouped.computeIfAbsent(key, k -> new ArrayList<>()).add(new HitoVerticalItemDto(
                    (String) row.get("nombre_estado"),
                    (String) row.get("nombre_municipio"),
                    (String) row.get("nombre_parroquia"),
                    (String) row.get("nombre_hito"),
                    (BigDecimal) row.get("altitud_msnm"),
                    (String) row.get("estado_operativo"),
                    (Boolean) row.get("libre_acceso")
            ));
        }

        List<CoexistenciaVerticalGrupoDto> result = new ArrayList<>();
        for (Map.Entry<String, List<HitoVerticalItemDto>> entry : grouped.entrySet()) {
            BigDecimal[] c = coords.get(entry.getKey());
            List<HitoVerticalItemDto> items = entry.getValue();
            BigDecimal minAlt = items.get(0).altitudMsnm();
            BigDecimal maxAlt = items.get(items.size() - 1).altitudMsnm();
            result.add(new CoexistenciaVerticalGrupoDto(
                    c[0], c[1], minAlt, maxAlt, maxAlt.subtract(minAlt), items
            ));
        }
        return result;
    }

    public ValidacionUnicidadHitoDto validarUnicidad(
            String estado,
            String municipio,
            String parroquia,
            String nombreHito,
            BigDecimal latitud,
            BigDecimal longitud,
            BigDecimal altitudMsnm
    ) {
        boolean nombreDuplicado = false;
        if (estado != null && !estado.isBlank()
                && municipio != null && !municipio.isBlank()
                && parroquia != null && !parroquia.isBlank()
                && nombreHito != null && !nombreHito.isBlank()) {
            Integer cnt = jdbcTemplate.queryForObject(
                    """
                    SELECT COUNT(*) FROM hito
                     WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                       AND LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?))
                       AND LOWER(BTRIM(nombre_parroquia)) = LOWER(BTRIM(?))
                       AND LOWER(BTRIM(nombre_hito)) = LOWER(BTRIM(?))
                    """,
                    Integer.class,
                    estado, municipio, parroquia, nombreHito
            );
            nombreDuplicado = cnt != null && cnt > 0;
        }

        boolean coord3dExacta = false;
        List<String> mismosPlanos = List.of();
        if (latitud != null && longitud != null) {
            mismosPlanos = jdbcTemplate.query(
                    """
                    SELECT nombre_hito || ' (' || altitud_msnm || ' msnm)' AS desc_hito
                      FROM hito
                     WHERE latitud = ? AND longitud = ?
                     ORDER BY altitud_msnm ASC
                    """,
                    (rs, rowNum) -> rs.getString("desc_hito"),
                    latitud, longitud
            );
            if (altitudMsnm != null) {
                Integer exact = jdbcTemplate.queryForObject(
                        "SELECT COUNT(*) FROM hito WHERE latitud = ? AND longitud = ? AND altitud_msnm = ?",
                        Integer.class,
                        latitud, longitud, altitudMsnm
                );
                coord3dExacta = exact != null && exact > 0;
            }
        }

        boolean comparteHorizontal = !mismosPlanos.isEmpty() && !coord3dExacta;
        String mensaje;
        if (nombreDuplicado) {
            mensaje = "HU-12: Ya existe un hito con ese nombre normalizado en la parroquia seleccionada.";
        } else if (coord3dExacta) {
            mensaje = "HU-13: Ya existe un hito exactamente en esa misma coordenada 3D (latitud, longitud y altitud).";
        } else if (comparteHorizontal) {
            mensaje = "HU-13 valida: Comparte latitud/longitud con otro(s) hito(s), pero difiere en altitud (coexistencia vertical permitida).";
        } else {
            mensaje = "Nombre disponible en la parroquia y coordenada 3D libre.";
        }

        return new ValidacionUnicidadHitoDto(
                nombreDuplicado,
                coord3dExacta,
                comparteHorizontal,
                mismosPlanos,
                mensaje
        );
    }

    @Transactional
    public void eliminarHito(String estado, String municipio, String parroquia, String nombreHito) {
        int affected = jdbcTemplate.update(
                """
                DELETE FROM hito
                 WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_parroquia)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_hito)) = LOWER(BTRIM(?))
                """,
                estado, municipio, parroquia, nombreHito
        );
        if (affected == 0) {
            throw new ResourceNotFoundException("Hito no encontrado.");
        }
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
    }

    public List<AnclajeRaAdminDto> listarAnclajesRa(
            String estado,
            String municipio,
            String parroquia,
            String nombreHito
    ) {
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            """
                            SELECT nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito,
                                   codigo_recurso_3d, latitud_ra, longitud_ra, altitud_suelo,
                                   azimut, inclinacion, rotacion, radio_activacion_m, escala_visual
                              FROM punto_anclaje_ra
                             WHERE (?::varchar IS NULL OR LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?::varchar)))
                               AND (?::varchar IS NULL OR LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?::varchar)))
                               AND (?::varchar IS NULL OR LOWER(BTRIM(nombre_parroquia)) = LOWER(BTRIM(?::varchar)))
                               AND (?::varchar IS NULL OR LOWER(BTRIM(nombre_hito)) = LOWER(BTRIM(?::varchar)))
                             ORDER BY nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito, codigo_recurso_3d
                            """
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, estado);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, estado);
                    JdbcArrayHelper.setNullableVarchar(ps, 3, municipio);
                    JdbcArrayHelper.setNullableVarchar(ps, 4, municipio);
                    JdbcArrayHelper.setNullableVarchar(ps, 5, parroquia);
                    JdbcArrayHelper.setNullableVarchar(ps, 6, parroquia);
                    JdbcArrayHelper.setNullableVarchar(ps, 7, nombreHito);
                    JdbcArrayHelper.setNullableVarchar(ps, 8, nombreHito);
                    return ps;
                },
                (rs, rowNum) -> new AnclajeRaAdminDto(
                        rs.getString("nombre_estado"),
                        rs.getString("nombre_municipio"),
                        rs.getString("nombre_parroquia"),
                        rs.getString("nombre_hito"),
                        rs.getString("codigo_recurso_3d"),
                        rs.getBigDecimal("latitud_ra"),
                        rs.getBigDecimal("longitud_ra"),
                        rs.getBigDecimal("altitud_suelo"),
                        rs.getBigDecimal("azimut"),
                        rs.getBigDecimal("inclinacion"),
                        rs.getBigDecimal("rotacion"),
                        rs.getBigDecimal("radio_activacion_m"),
                        rs.getBigDecimal("escala_visual")
                )
        );
    }

    @Transactional
    public AnclajeRaAdminDto crearAnclajeRa(AnclajeRaRequest req) {
        String codigo = req.codigoRecurso3d().trim().toUpperCase(Locale.ROOT);
        String slug = codigo.toLowerCase(Locale.ROOT).replaceAll("[^a-z0-9]+", "-").replaceAll("^-|-$", "");
        String defaultUrl = "/ra/" + (slug.isEmpty() ? "recurso-ra" : slug) + ".obj";
        jdbcTemplate.update(
                """
                INSERT INTO recurso_3d_ra (codigo_recurso_3d, nombre, tipo_medio, url)
                VALUES (?, ?, 'model/obj', ?)
                ON CONFLICT (codigo_recurso_3d) DO NOTHING
                """,
                codigo, codigo, defaultUrl
        );
        jdbcTemplate.update(
                """
                INSERT INTO punto_anclaje_ra (
                    nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito,
                    codigo_recurso_3d, latitud_ra, longitud_ra, altitud_suelo,
                    azimut, inclinacion, rotacion, radio_activacion_m, escala_visual
                ) VALUES (BTRIM(?), BTRIM(?), BTRIM(?), BTRIM(?), UPPER(BTRIM(?)), ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                req.nombreEstado(), req.nombreMunicipio(), req.nombreParroquia(), req.nombreHito(),
                codigo, req.latitudRa(), req.longitudRa(), req.altitudSuelo(),
                req.azimut(), req.inclinacion(), req.rotacion(), req.radioActivacionM(), req.escalaVisual()
        );
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerAnclajeRa(
                req.nombreEstado().trim(), req.nombreMunicipio().trim(),
                req.nombreParroquia().trim(), req.nombreHito().trim(),
                req.codigoRecurso3d().trim().toUpperCase()
        );
    }

    @Transactional
    public AnclajeRaAdminDto actualizarAnclajeRa(AnclajeRaRequest req) {
        int affected = jdbcTemplate.update(
                """
                UPDATE punto_anclaje_ra
                   SET latitud_ra = ?,
                       longitud_ra = ?,
                       altitud_suelo = ?,
                       azimut = ?,
                       inclinacion = ?,
                       rotacion = ?,
                       radio_activacion_m = ?,
                       escala_visual = ?
                 WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_parroquia)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_hito)) = LOWER(BTRIM(?))
                   AND UPPER(BTRIM(codigo_recurso_3d)) = UPPER(BTRIM(?))
                """,
                req.latitudRa(), req.longitudRa(), req.altitudSuelo(),
                req.azimut(), req.inclinacion(), req.rotacion(), req.radioActivacionM(), req.escalaVisual(),
                req.nombreEstado(), req.nombreMunicipio(), req.nombreParroquia(), req.nombreHito(),
                req.codigoRecurso3d()
        );
        if (affected == 0) {
            throw new ResourceNotFoundException("Punto de anclaje RA no encontrado.");
        }
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerAnclajeRa(
                req.nombreEstado().trim(), req.nombreMunicipio().trim(),
                req.nombreParroquia().trim(), req.nombreHito().trim(),
                req.codigoRecurso3d().trim().toUpperCase()
        );
    }

    @Transactional
    public void eliminarAnclajeRa(
            String estado, String municipio, String parroquia, String nombreHito, String codigoRecurso3d
    ) {
        int affected = jdbcTemplate.update(
                """
                DELETE FROM punto_anclaje_ra
                 WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_parroquia)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_hito)) = LOWER(BTRIM(?))
                   AND UPPER(BTRIM(codigo_recurso_3d)) = UPPER(BTRIM(?))
                """,
                estado, municipio, parroquia, nombreHito, codigoRecurso3d
        );
        if (affected == 0) {
            throw new ResourceNotFoundException("Punto de anclaje RA no encontrado.");
        }
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
    }

    private AnclajeRaAdminDto obtenerAnclajeRa(
            String estado, String municipio, String parroquia, String nombreHito, String codigoRecurso3d
    ) {
        return listarAnclajesRa(estado, municipio, parroquia, nombreHito).stream()
                .filter(a -> a.codigoRecurso3d().equalsIgnoreCase(codigoRecurso3d))
                .findFirst()
                .orElseThrow(() -> new ResourceNotFoundException("Punto de anclaje RA no encontrado."));
    }
}
