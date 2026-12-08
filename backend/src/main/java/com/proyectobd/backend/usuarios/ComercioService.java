package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.usuarios.UsuarioDtos.ComercioDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.ComercioRegistroRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * Servicio para registro y consulta de comercios aliados (HU-05, RE-15).
 */
@Service
@Transactional(readOnly = true)
public class ComercioService {

    private final JdbcTemplate jdbcTemplate;

    public ComercioService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<ComercioDto> listarComercios(String categoria, String q) {
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            """
                            SELECT c.rif, c.razon_social, c.categoria_comercial, c.aforo_max,
                                   c.permiso_sanitario, c.cuenta_bancaria, c.horario_comercial,
                                   c.correo_contacto, c.telefono_contacto, c.telefono_emergencia,
                                   c.estado_cuenta,
                                   (SELECT COUNT(*) FROM experiencia_promocional ep WHERE ep.rif_comercio = c.rif) AS cantidad_experiencias
                              FROM comercio_aliado c
                             WHERE (?::varchar IS NULL OR LOWER(c.categoria_comercial) LIKE ('%' || LOWER(BTRIM(?::varchar)) || '%'))
                               AND (?::varchar IS NULL OR LOWER(c.rif || ' ' || c.razon_social) LIKE ('%' || LOWER(BTRIM(?::varchar)) || '%'))
                             ORDER BY c.razon_social
                            """
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, categoria);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, categoria);
                    JdbcArrayHelper.setNullableVarchar(ps, 3, q);
                    JdbcArrayHelper.setNullableVarchar(ps, 4, q);
                    return ps;
                },
                this::mapComercio
        );
    }

    public ComercioDto obtenerComercio(String rif) {
        List<ComercioDto> rows = jdbcTemplate.query(
                """
                SELECT c.rif, c.razon_social, c.categoria_comercial, c.aforo_max,
                       c.permiso_sanitario, c.cuenta_bancaria, c.horario_comercial,
                       c.correo_contacto, c.telefono_contacto, c.telefono_emergencia,
                       c.estado_cuenta,
                       (SELECT COUNT(*) FROM experiencia_promocional ep WHERE ep.rif_comercio = c.rif) AS cantidad_experiencias
                  FROM comercio_aliado c
                 WHERE UPPER(BTRIM(c.rif)) = UPPER(BTRIM(?))
                """,
                this::mapComercio,
                rif
        );
        if (rows.isEmpty()) {
            throw new ResourceNotFoundException("Comercio aliado '" + rif + "' no encontrado.");
        }
        return rows.get(0);
    }

    @Transactional
    public ComercioDto registrarComercio(ComercioRegistroRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_registrar_comercio_aliado(?::varchar, ?::text, ?::varchar, ?::varchar, ?::integer, " +
                            "?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar)"
            )) {
                ps.setString(1, req.rif().trim());
                ps.setString(2, req.contrasena());
                ps.setString(3, req.razonSocial().trim());
                ps.setString(4, req.categoriaComercial().trim());
                ps.setInt(5, req.aforoMax());
                ps.setString(6, req.permisoSanitario().trim());
                ps.setString(7, req.cuentaBancaria().trim());
                ps.setString(8, req.horarioComercial().trim());
                JdbcArrayHelper.setNullableVarchar(ps, 9, req.correoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 10, req.telefonoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 11, req.telefonoEmergencia());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerComercio(req.rif());
    }

    private ComercioDto mapComercio(ResultSet rs, int rowNum) throws SQLException {
        return new ComercioDto(
                rs.getString("rif"),
                rs.getString("razon_social"),
                rs.getString("categoria_comercial"),
                rs.getInt("aforo_max"),
                rs.getString("permiso_sanitario"),
                rs.getString("cuenta_bancaria"),
                rs.getString("horario_comercial"),
                rs.getString("correo_contacto"),
                rs.getString("telefono_contacto"),
                rs.getString("telefono_emergencia"),
                rs.getString("estado_cuenta"),
                rs.getInt("cantidad_experiencias")
        );
    }
}
