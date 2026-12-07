package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.usuarios.UsuarioDtos.*;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * Servicio para registro, busqueda, parametrizacion y rutas de guias turisticos (HU-03, HU-04, RM-13).
 */
@Service
public class GuiaService {

    private final JdbcTemplate jdbcTemplate;

    public GuiaService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<GuiaDto> buscarGuias(
            String idioma,
            String estadoZona,
            String municipioZona,
            String especialidad,
            boolean incluirInactivos
    ) {
        if (incluirInactivos) {
            return jdbcTemplate.query(
                    con -> {
                        PreparedStatement ps = con.prepareStatement(
                                """
                                SELECT g.nro_rtn, g.cod_licencia, g.nombres, g.apellidos, g.acreditacion_oficial,
                                       g.anos_trayectoria, g.tarifa_horaria, g.nombre_estado_zona, g.nombre_municipio_zona,
                                       g.correo_contacto, g.telefono_contacto, g.telefono_emergencia, g.estado_cuenta,
                                       COALESCE((SELECT ARRAY_AGG(DISTINCT ig.idiomas_dominados ORDER BY ig.idiomas_dominados)
                                                   FROM idioma_guia ig
                                                  WHERE ig.nro_rtn = g.nro_rtn AND ig.cod_licencia = g.cod_licencia), ARRAY[]::TEXT[]) AS idiomas_dominados,
                                       COALESCE((SELECT ARRAY_AGG(DISTINCT eg.especialidades ORDER BY eg.especialidades)
                                                   FROM especialidad_guia eg
                                                  WHERE eg.nro_rtn = g.nro_rtn AND eg.cod_licencia = g.cod_licencia), ARRAY[]::TEXT[]) AS especialidades,
                                       (SELECT COUNT(*) FROM acompana_ruta ar
                                         WHERE ar.nro_rtn = g.nro_rtn AND ar.cod_licencia = g.cod_licencia) AS cantidad_rutas
                                  FROM guia_turistico g
                                 WHERE (?::varchar IS NULL OR LOWER(BTRIM(g.nombre_estado_zona)) = LOWER(BTRIM(?::varchar)))
                                   AND (?::varchar IS NULL OR LOWER(BTRIM(g.nombre_municipio_zona)) = LOWER(BTRIM(?::varchar)))
                                   AND (?::varchar IS NULL OR EXISTS (
                                         SELECT 1 FROM idioma_guia ig
                                          WHERE ig.nro_rtn = g.nro_rtn AND ig.cod_licencia = g.cod_licencia
                                            AND LOWER(BTRIM(ig.idiomas_dominados)) = LOWER(BTRIM(?::varchar))
                                   ))
                                   AND (?::varchar IS NULL OR EXISTS (
                                         SELECT 1 FROM especialidad_guia eg
                                          WHERE eg.nro_rtn = g.nro_rtn AND eg.cod_licencia = g.cod_licencia
                                            AND LOWER(eg.especialidades) LIKE ('%' || LOWER(BTRIM(?::varchar)) || '%')
                                   ))
                                 ORDER BY g.anos_trayectoria DESC, g.tarifa_horaria ASC, g.apellidos ASC
                                """
                        );
                        JdbcArrayHelper.setNullableVarchar(ps, 1, estadoZona);
                        JdbcArrayHelper.setNullableVarchar(ps, 2, estadoZona);
                        JdbcArrayHelper.setNullableVarchar(ps, 3, municipioZona);
                        JdbcArrayHelper.setNullableVarchar(ps, 4, municipioZona);
                        JdbcArrayHelper.setNullableVarchar(ps, 5, idioma);
                        JdbcArrayHelper.setNullableVarchar(ps, 6, idioma);
                        JdbcArrayHelper.setNullableVarchar(ps, 7, especialidad);
                        JdbcArrayHelper.setNullableVarchar(ps, 8, especialidad);
                        return ps;
                    },
                    (rs, rowNum) -> mapGuia(rs, true)
            );
        }

        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            "SELECT * FROM ga_fn_buscar_guias_disponibles(?::varchar, ?::varchar, ?::varchar, ?::varchar)"
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, idioma);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, estadoZona);
                    JdbcArrayHelper.setNullableVarchar(ps, 3, municipioZona);
                    JdbcArrayHelper.setNullableVarchar(ps, 4, especialidad);
                    return ps;
                },
                (rs, rowNum) -> mapGuia(rs, false)
        );
    }

    public GuiaDto obtenerGuia(String nroRtn, String codLicencia) {
        List<GuiaDto> rows = jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            """
                            SELECT g.nro_rtn, g.cod_licencia, g.nombres, g.apellidos, g.acreditacion_oficial,
                                   g.anos_trayectoria, g.tarifa_horaria, g.nombre_estado_zona, g.nombre_municipio_zona,
                                   g.correo_contacto, g.telefono_contacto, g.telefono_emergencia, g.estado_cuenta,
                                   COALESCE((SELECT ARRAY_AGG(DISTINCT ig.idiomas_dominados ORDER BY ig.idiomas_dominados)
                                               FROM idioma_guia ig
                                              WHERE ig.nro_rtn = g.nro_rtn AND ig.cod_licencia = g.cod_licencia), ARRAY[]::TEXT[]) AS idiomas_dominados,
                                   COALESCE((SELECT ARRAY_AGG(DISTINCT eg.especialidades ORDER BY eg.especialidades)
                                               FROM especialidad_guia eg
                                              WHERE eg.nro_rtn = g.nro_rtn AND eg.cod_licencia = g.cod_licencia), ARRAY[]::TEXT[]) AS especialidades,
                                   (SELECT COUNT(*) FROM acompana_ruta ar
                                     WHERE ar.nro_rtn = g.nro_rtn AND ar.cod_licencia = g.cod_licencia) AS cantidad_rutas
                              FROM guia_turistico g
                             WHERE UPPER(BTRIM(g.nro_rtn)) = UPPER(BTRIM(?::varchar))
                               AND UPPER(BTRIM(g.cod_licencia)) = UPPER(BTRIM(?::varchar))
                            """
                    );
                    ps.setString(1, nroRtn);
                    ps.setString(2, codLicencia);
                    return ps;
                },
                (rs, rowNum) -> mapGuia(rs, true)
        );
        if (rows.isEmpty()) {
            throw new ResourceNotFoundException("Guia turistico '" + nroRtn + " / " + codLicencia + "' no encontrado.");
        }
        return rows.get(0);
    }

    private GuiaDto mapGuia(ResultSet rs, boolean incluyeContactoYEstado) throws SQLException {
        String rtn = rs.getString("nro_rtn");
        String lic = rs.getString("cod_licencia");
        String telEmergencia;
        String estadoCuenta;
        if (incluyeContactoYEstado) {
            telEmergencia = rs.getString("telefono_emergencia");
            estadoCuenta = rs.getString("estado_cuenta");
        } else {
            telEmergencia = jdbcTemplate.query(
                    "SELECT telefono_emergencia FROM guia_turistico WHERE nro_rtn = ? AND cod_licencia = ?",
                    r -> r.next() ? r.getString(1) : null,
                    rtn, lic
            );
            estadoCuenta = "activa";
        }

        List<RutaAsignadaDto> rutas = jdbcTemplate.query(
                """
                SELECT nombre_estado_origen, nombre_municipio_origen, nombre_ruta
                  FROM acompana_ruta
                 WHERE nro_rtn = ? AND cod_licencia = ?
                 ORDER BY nombre_estado_origen, nombre_municipio_origen, nombre_ruta
                """,
                (r, idx) -> new RutaAsignadaDto(
                        r.getString("nombre_estado_origen"),
                        r.getString("nombre_municipio_origen"),
                        r.getString("nombre_ruta")
                ),
                rtn, lic
        );

        return new GuiaDto(
                rtn,
                lic,
                rs.getString("nombres"),
                rs.getString("apellidos"),
                rs.getString("acreditacion_oficial"),
                rs.getInt("anos_trayectoria"),
                rs.getBigDecimal("tarifa_horaria"),
                rs.getString("nombre_estado_zona"),
                rs.getString("nombre_municipio_zona"),
                rs.getString("correo_contacto"),
                rs.getString("telefono_contacto"),
                telEmergencia,
                estadoCuenta,
                JdbcArrayHelper.toStringList(rs.getArray("idiomas_dominados")),
                JdbcArrayHelper.toStringList(rs.getArray("especialidades")),
                rs.getLong("cantidad_rutas"),
                rutas
        );
    }

    public List<RutaCatalogoDto> listarRutasCatalogo() {
        return jdbcTemplate.query(
                """
                SELECT nombre_estado_origen, nombre_municipio_origen, nombre_ruta,
                       duracion_estimada, TO_CHAR(mejor_hora_inicio, 'HH24:MI') AS mejor_hora_inicio,
                       nivel_dificultad, categoria_tematica
                  FROM ruta_turistica
                 ORDER BY nombre_estado_origen, nombre_municipio_origen, nombre_ruta
                """,
                (rs, rowNum) -> new RutaCatalogoDto(
                        rs.getString("nombre_estado_origen"),
                        rs.getString("nombre_municipio_origen"),
                        rs.getString("nombre_ruta"),
                        rs.getBigDecimal("duracion_estimada"),
                        rs.getString("mejor_hora_inicio"),
                        rs.getString("nivel_dificultad"),
                        rs.getString("categoria_tematica")
                )
        );
    }

    @Transactional
    public GuiaDto registrarGuia(GuiaRegistroRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_registrar_guia_turistico(?::varchar, ?::varchar, ?::text, ?::varchar, ?::varchar, " +
                            "?::varchar, ?::integer, ?::numeric, ?::varchar, ?::varchar, ?::text[], ?::text[], " +
                            "?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar)"
            )) {
                ps.setString(1, req.nroRtn().trim());
                ps.setString(2, req.codLicencia().trim());
                ps.setString(3, req.contrasena());
                ps.setString(4, req.nombres().trim());
                ps.setString(5, req.apellidos().trim());
                ps.setString(6, req.acreditacionOficial().trim());
                ps.setInt(7, req.anosTrayectoria());
                ps.setBigDecimal(8, req.tarifaHoraria());
                ps.setString(9, req.nombreEstadoZona().trim());
                ps.setString(10, req.nombreMunicipioZona().trim());
                JdbcArrayHelper.setTextArray(ps, 11, con, req.especialidades());
                JdbcArrayHelper.setTextArray(ps, 12, con, req.idiomas());
                ps.setString(13, req.estadoRutaInicial().trim());
                ps.setString(14, req.municipioRutaInicial().trim());
                ps.setString(15, req.nombreRutaInicial().trim());
                JdbcArrayHelper.setNullableVarchar(ps, 16, req.correoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 17, req.telefonoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 18, req.telefonoEmergencia());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerGuia(req.nroRtn(), req.codLicencia());
    }

    @Transactional
    public GuiaDto parametrizarGuia(String nroRtn, String codLicencia, GuiaParametrizacionRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_parametrizar_idiomas_zona_guia(?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::text[], ?::text[])"
            )) {
                ps.setString(1, nroRtn.trim());
                ps.setString(2, codLicencia.trim());
                ps.setString(3, req.nombreEstadoZona().trim());
                ps.setString(4, req.nombreMunicipioZona().trim());
                JdbcArrayHelper.setTextArray(ps, 5, con, req.idiomas());
                JdbcArrayHelper.setTextArray(ps, 6, con, req.especialidades());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerGuia(nroRtn, codLicencia);
    }

    @Transactional
    public GuiaDto asignarRutaGuia(String nroRtn, String codLicencia, GuiaRutaRequest req) {
        obtenerGuia(nroRtn, codLicencia);
        jdbcTemplate.update(
                """
                INSERT INTO acompana_ruta (nro_rtn, cod_licencia, nombre_estado_origen, nombre_municipio_origen, nombre_ruta)
                VALUES (UPPER(BTRIM(?)), UPPER(BTRIM(?)), BTRIM(?), BTRIM(?), BTRIM(?))
                ON CONFLICT DO NOTHING
                """,
                nroRtn, codLicencia, req.estadoOrigen(), req.municipioOrigen(), req.nombreRuta()
        );
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerGuia(nroRtn, codLicencia);
    }

    @Transactional
    public GuiaDto removerRutaGuia(String nroRtn, String codLicencia, String estadoOrigen, String municipioOrigen, String nombreRuta) {
        obtenerGuia(nroRtn, codLicencia);
        int affected = jdbcTemplate.update(
                """
                DELETE FROM acompana_ruta
                 WHERE UPPER(BTRIM(nro_rtn)) = UPPER(BTRIM(?))
                   AND UPPER(BTRIM(cod_licencia)) = UPPER(BTRIM(?))
                   AND nombre_estado_origen = BTRIM(?)
                   AND nombre_municipio_origen = BTRIM(?)
                   AND nombre_ruta = BTRIM(?)
                """,
                nroRtn, codLicencia, estadoOrigen, municipioOrigen, nombreRuta
        );
        if (affected == 0) {
            throw new ResourceNotFoundException("La asignacion de ruta indicada no existe para el guia.");
        }
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerGuia(nroRtn, codLicencia);
    }
}
