package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.usuarios.UsuarioDtos.EntePublicoDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.EnteRegistroRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * Servicio para registro y consulta de entes publicos patrimoniales (HU-06, RE-16).
 */
@Service
@Transactional(readOnly = true)
public class EntePublicoService {

    private final JdbcTemplate jdbcTemplate;

    public EntePublicoService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<EntePublicoDto> listarEntes(String nivelCompetencia, String q) {
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            """
                            SELECT e.rif_gubernamental, e.denominacion_oficial, e.nivel_competencia,
                                   e.funcionario_enlace, e.decreto_adscripcion,
                                   e.correo_contacto, e.telefono_contacto, e.telefono_emergencia, e.estado_cuenta
                              FROM ente_publico e
                             WHERE (?::varchar IS NULL OR LOWER(BTRIM(e.nivel_competencia)) = LOWER(BTRIM(?::varchar)))
                               AND (?::varchar IS NULL OR LOWER(e.rif_gubernamental || ' ' || e.denominacion_oficial) LIKE ('%' || LOWER(BTRIM(?::varchar)) || '%'))
                             ORDER BY e.denominacion_oficial
                            """
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, nivelCompetencia);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, nivelCompetencia);
                    JdbcArrayHelper.setNullableVarchar(ps, 3, q);
                    JdbcArrayHelper.setNullableVarchar(ps, 4, q);
                    return ps;
                },
                this::mapEnte
        );
    }

    public EntePublicoDto obtenerEnte(String rifGubernamental) {
        List<EntePublicoDto> rows = jdbcTemplate.query(
                """
                SELECT rif_gubernamental, denominacion_oficial, nivel_competencia,
                       funcionario_enlace, decreto_adscripcion,
                       correo_contacto, telefono_contacto, telefono_emergencia, estado_cuenta
                  FROM ente_publico
                 WHERE UPPER(BTRIM(rif_gubernamental)) = UPPER(BTRIM(?))
                """,
                this::mapEnte,
                rifGubernamental
        );
        if (rows.isEmpty()) {
            throw new ResourceNotFoundException("Ente publico '" + rifGubernamental + "' no encontrado.");
        }
        return rows.get(0);
    }

    @Transactional
    public EntePublicoDto registrarEnte(EnteRegistroRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_registrar_ente_publico(?::varchar, ?::text, ?::varchar, ?::varchar, ?::varchar, " +
                            "?::varchar, ?::varchar, ?::varchar, ?::varchar)"
            )) {
                ps.setString(1, req.rifGubernamental().trim());
                ps.setString(2, req.contrasena());
                ps.setString(3, req.denominacionOficial().trim());
                ps.setString(4, req.nivelCompetencia().trim().toLowerCase());
                ps.setString(5, req.funcionarioEnlace().trim());
                ps.setString(6, req.decretoAdscripcion().trim());
                JdbcArrayHelper.setNullableVarchar(ps, 7, req.correoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 8, req.telefonoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 9, req.telefonoEmergencia());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerEnte(req.rifGubernamental());
    }

    private EntePublicoDto mapEnte(ResultSet rs, int rowNum) throws SQLException {
        return new EntePublicoDto(
                rs.getString("rif_gubernamental"),
                rs.getString("denominacion_oficial"),
                rs.getString("nivel_competencia"),
                rs.getString("funcionario_enlace"),
                rs.getString("decreto_adscripcion"),
                rs.getString("correo_contacto"),
                rs.getString("telefono_contacto"),
                rs.getString("telefono_emergencia"),
                rs.getString("estado_cuenta")
        );
    }
}
