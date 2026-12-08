package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.usuarios.UsuarioDtos.ActualizarContactoRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.CambiarEstadoCuentaRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.CuentaResumenDto;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;

/**
 * Servicio consolidado para moderacion de estado de cuentas (HU-07)
 * y actualizacion de contacto/emergencia/contraseña multi-actor (HU-08).
 */
@Service
@Transactional(readOnly = true)
public class ModeracionCuentaService {

    private final JdbcTemplate jdbcTemplate;

    public ModeracionCuentaService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<CuentaResumenDto> listarCuentas(String tipoActor, String estadoCuenta, String q) {
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            """
                            SELECT tipo_actor, identificador, cod_licencia, nombre_mostrar, detalle_secundario,
                                   correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                              FROM (
                                  SELECT 'VISITANTE'::varchar AS tipo_actor,
                                         cedula_pasaporte AS identificador,
                                         NULL::varchar AS cod_licencia,
                                         (nombres || ' ' || apellidos)::varchar AS nombre_mostrar,
                                         (pais_origen || ' · ' || grupo_sanguineo)::varchar AS detalle_secundario,
                                         correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                                    FROM visitante
                                  UNION ALL
                                  SELECT 'GUIA_TURISTICO'::varchar,
                                         nro_rtn,
                                         cod_licencia,
                                         (nombres || ' ' || apellidos)::varchar,
                                         (nombre_municipio_zona || ', ' || nombre_estado_zona)::varchar,
                                         correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                                    FROM guia_turistico
                                  UNION ALL
                                  SELECT 'COMERCIO_ALIADO'::varchar,
                                         rif,
                                         NULL::varchar,
                                         razon_social,
                                         categoria_comercial,
                                         correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                                    FROM comercio_aliado
                                  UNION ALL
                                  SELECT 'ENTE_PUBLICO'::varchar,
                                         rif_gubernamental,
                                         NULL::varchar,
                                         denominacion_oficial,
                                         ('Competencia ' || nivel_competencia)::varchar,
                                         correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                                    FROM ente_publico
                              ) cuentas
                             WHERE (?::varchar IS NULL OR tipo_actor = UPPER(BTRIM(?::varchar)))
                               AND (?::varchar IS NULL OR estado_cuenta = LOWER(BTRIM(?::varchar)))
                               AND (?::varchar IS NULL OR LOWER(identificador || ' ' || COALESCE(cod_licencia, '') || ' ' || nombre_mostrar)
                                    LIKE ('%' || LOWER(BTRIM(?::varchar)) || '%'))
                             ORDER BY tipo_actor, nombre_mostrar
                            """
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, tipoActor);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, tipoActor);
                    JdbcArrayHelper.setNullableVarchar(ps, 3, estadoCuenta);
                    JdbcArrayHelper.setNullableVarchar(ps, 4, estadoCuenta);
                    JdbcArrayHelper.setNullableVarchar(ps, 5, q);
                    JdbcArrayHelper.setNullableVarchar(ps, 6, q);
                    return ps;
                },
                (rs, rowNum) -> new CuentaResumenDto(
                        rs.getString("tipo_actor"),
                        rs.getString("identificador"),
                        rs.getString("cod_licencia"),
                        rs.getString("nombre_mostrar"),
                        rs.getString("detalle_secundario"),
                        rs.getString("correo_contacto"),
                        rs.getString("telefono_contacto"),
                        rs.getString("telefono_emergencia"),
                        rs.getString("estado_cuenta")
                )
        );
    }

    @Transactional
    public CuentaResumenDto cambiarEstadoCuenta(CambiarEstadoCuentaRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_cambiar_estado_cuenta_usuario(?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::text)"
            )) {
                ps.setString(1, req.tipoActor().trim().toUpperCase());
                ps.setString(2, req.identificador().trim());
                ps.setString(3, req.nuevoEstado().trim().toLowerCase());
                JdbcArrayHelper.setNullableVarchar(ps, 4, req.codLicencia());
                JdbcArrayHelper.setNullableVarchar(ps, 5, req.motivo());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return buscarCuentaExacta(req.tipoActor(), req.identificador(), req.codLicencia());
    }

    @Transactional
    public CuentaResumenDto actualizarContactoActor(ActualizarContactoRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_actualizar_contacto_actor(?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::text)"
            )) {
                ps.setString(1, req.tipoActor().trim().toUpperCase());
                ps.setString(2, req.identificador().trim());
                JdbcArrayHelper.setNullableVarchar(ps, 3, req.codLicencia());
                JdbcArrayHelper.setNullableVarchar(ps, 4, req.correoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 5, req.telefonoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 6, req.telefonoEmergencia());
                JdbcArrayHelper.setNullableVarchar(ps, 7, req.nuevaContrasena());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return buscarCuentaExacta(req.tipoActor(), req.identificador(), req.codLicencia());
    }

    private CuentaResumenDto buscarCuentaExacta(String tipoActor, String identificador, String codLicencia) {
        String tipoNorm = tipoActor.trim().toUpperCase();
        String idNorm = identificador.trim().toUpperCase();
        String licNorm = codLicencia != null && !codLicencia.isBlank() ? codLicencia.trim().toUpperCase() : null;
        String sql = switch (tipoNorm) {
            case "VISITANTE" -> """
                    SELECT 'VISITANTE'::varchar AS tipo_actor,
                           cedula_pasaporte AS identificador,
                           NULL::varchar AS cod_licencia,
                           (nombres || ' ' || apellidos)::varchar AS nombre_mostrar,
                           (pais_origen || ' · ' || grupo_sanguineo)::varchar AS detalle_secundario,
                           correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                      FROM visitante
                     WHERE UPPER(BTRIM(cedula_pasaporte)) = ?
                    """;
            case "GUIA_TURISTICO" -> """
                    SELECT 'GUIA_TURISTICO'::varchar AS tipo_actor,
                           nro_rtn AS identificador,
                           cod_licencia,
                           (nombres || ' ' || apellidos)::varchar AS nombre_mostrar,
                           (nombre_municipio_zona || ', ' || nombre_estado_zona)::varchar AS detalle_secundario,
                           correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                      FROM guia_turistico
                     WHERE UPPER(BTRIM(nro_rtn)) = ?
                       AND UPPER(BTRIM(cod_licencia)) = ?
                    """;
            case "COMERCIO_ALIADO" -> """
                    SELECT 'COMERCIO_ALIADO'::varchar AS tipo_actor,
                           rif AS identificador,
                           NULL::varchar AS cod_licencia,
                           razon_social AS nombre_mostrar,
                           categoria_comercial AS detalle_secundario,
                           correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                      FROM comercio_aliado
                     WHERE UPPER(BTRIM(rif)) = ?
                    """;
            case "ENTE_PUBLICO" -> """
                    SELECT 'ENTE_PUBLICO'::varchar AS tipo_actor,
                           rif_gubernamental AS identificador,
                           NULL::varchar AS cod_licencia,
                           denominacion_oficial AS nombre_mostrar,
                           ('Competencia ' || nivel_competencia)::varchar AS detalle_secundario,
                           correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                      FROM ente_publico
                     WHERE UPPER(BTRIM(rif_gubernamental)) = ?
                    """;
            default -> throw new IllegalArgumentException("Tipo de actor invalido: " + tipoActor);
        };

        List<CuentaResumenDto> rows = "GUIA_TURISTICO".equals(tipoNorm)
                ? jdbcTemplate.query(sql, (rs, rowNum) -> new CuentaResumenDto(
                        rs.getString("tipo_actor"),
                        rs.getString("identificador"),
                        rs.getString("cod_licencia"),
                        rs.getString("nombre_mostrar"),
                        rs.getString("detalle_secundario"),
                        rs.getString("correo_contacto"),
                        rs.getString("telefono_contacto"),
                        rs.getString("telefono_emergencia"),
                        rs.getString("estado_cuenta")
                ), idNorm, licNorm)
                : jdbcTemplate.query(sql, (rs, rowNum) -> new CuentaResumenDto(
                        rs.getString("tipo_actor"),
                        rs.getString("identificador"),
                        rs.getString("cod_licencia"),
                        rs.getString("nombre_mostrar"),
                        rs.getString("detalle_secundario"),
                        rs.getString("correo_contacto"),
                        rs.getString("telefono_contacto"),
                        rs.getString("telefono_emergencia"),
                        rs.getString("estado_cuenta")
                ), idNorm);

        return rows.stream()
                .findFirst()
                .orElseThrow(() -> new ResourceNotFoundException("Cuenta no encontrada."));
    }
}
