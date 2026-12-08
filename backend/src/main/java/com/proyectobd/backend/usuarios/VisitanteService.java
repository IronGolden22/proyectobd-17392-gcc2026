package com.proyectobd.backend.usuarios;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitanteActualizacionRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitantePerfilDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.VisitanteRegistroRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.List;

/**
 * Servicio para registro, consulta de perfil y accesibilidad de visitantes (HU-01, HU-02, HU-08).
 */
@Service
@Transactional(readOnly = true)
public class VisitanteService {

    private final JdbcTemplate jdbcTemplate;

    public VisitanteService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<VisitantePerfilDto> listarVisitantes() {
        return jdbcTemplate.query(
                """
                SELECT v.cedula_pasaporte, v.nombres, v.apellidos, v.pais_origen,
                       v.idioma_nativo, v.telefono_emergencia, v.grupo_sanguineo,
                       v.correo_contacto, v.telefono_contacto, v.estado_cuenta,
                       COALESCE(
                           ARRAY_AGG(av.req_accesibilidad ORDER BY av.req_accesibilidad)
                           FILTER (WHERE av.req_accesibilidad IS NOT NULL),
                           ARRAY[]::TEXT[]
                       ) AS requerimientos_acc
                  FROM visitante v
                  LEFT JOIN accesibilidad_visitante av ON av.cedula_pasaporte = v.cedula_pasaporte
                 GROUP BY v.cedula_pasaporte, v.nombres, v.apellidos, v.pais_origen,
                          v.idioma_nativo, v.telefono_emergencia, v.grupo_sanguineo,
                          v.correo_contacto, v.telefono_contacto, v.estado_cuenta
                 ORDER BY v.apellidos, v.nombres
                """,
                this::mapVisitantePerfil
        );
    }

    public VisitantePerfilDto obtenerPerfilVisitante(String cedulaPasaporte) {
        List<VisitantePerfilDto> rows = jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            "SELECT * FROM ga_fn_obtener_perfil_visitante(?::varchar)"
                    );
                    ps.setString(1, cedulaPasaporte.trim());
                    return ps;
                },
                this::mapVisitantePerfil
        );
        if (rows.isEmpty()) {
            throw new ResourceNotFoundException("Visitante '" + cedulaPasaporte + "' no encontrado.");
        }
        return rows.get(0);
    }

    @Transactional
    public VisitantePerfilDto registrarVisitante(VisitanteRegistroRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_registrar_visitante(?::varchar, ?::text, ?::varchar, ?::varchar, ?::varchar, " +
                            "?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::varchar, ?::text[])"
            )) {
                ps.setString(1, req.cedulaPasaporte().trim());
                ps.setString(2, req.contrasena());
                ps.setString(3, req.nombres().trim());
                ps.setString(4, req.apellidos().trim());
                ps.setString(5, req.paisOrigen().trim());
                ps.setString(6, req.idiomaNativo().trim());
                ps.setString(7, req.telefonoEmergencia().trim());
                ps.setString(8, req.grupoSanguineo().trim());
                JdbcArrayHelper.setNullableVarchar(ps, 9, req.correoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 10, req.telefonoContacto());
                JdbcArrayHelper.setTextArray(ps, 11, con,
                        req.accesibilidades() != null ? req.accesibilidades() : List.of());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        List<String> acc = req.accesibilidades() != null
                ? req.accesibilidades().stream()
                        .map(String::trim)
                        .filter(s -> !s.isEmpty())
                        .distinct()
                        .sorted()
                        .toList()
                : List.of();
        String correo = req.correoContacto() != null && !req.correoContacto().isBlank()
                ? req.correoContacto().trim().toLowerCase()
                : null;
        String telContacto = req.telefonoContacto() != null && !req.telefonoContacto().isBlank()
                ? req.telefonoContacto().trim()
                : null;
        return new VisitantePerfilDto(
                req.cedulaPasaporte().trim().toUpperCase(),
                req.nombres().trim(),
                req.apellidos().trim(),
                req.paisOrigen().trim(),
                req.idiomaNativo().trim(),
                req.telefonoEmergencia().trim(),
                req.grupoSanguineo().trim().toUpperCase(),
                correo,
                telContacto,
                "activa",
                acc
        );
    }

    @Transactional
    public VisitantePerfilDto actualizarPerfilVisitante(String cedula, VisitanteActualizacionRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_actualizar_perfil_visitante(?::varchar, ?::varchar, ?::varchar, ?::varchar, " +
                            "?::varchar, ?::varchar, ?::text, ?::text[])"
            )) {
                ps.setString(1, cedula.trim());
                JdbcArrayHelper.setNullableVarchar(ps, 2, req.correoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 3, req.telefonoContacto());
                JdbcArrayHelper.setNullableVarchar(ps, 4, req.telefonoEmergencia());
                JdbcArrayHelper.setNullableVarchar(ps, 5, req.idiomaNativo());
                JdbcArrayHelper.setNullableVarchar(ps, 6, req.grupoSanguineo());
                JdbcArrayHelper.setNullableVarchar(ps, 7, req.nuevaContrasena());
                JdbcArrayHelper.setTextArray(ps, 8, con, req.accesibilidades());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerPerfilVisitante(cedula);
    }

    @Transactional
    public VisitantePerfilDto actualizarAccesibilidadVisitante(String cedula, List<String> accesibilidades) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_actualizar_perfil_visitante(?::varchar, NULL::varchar, NULL::varchar, NULL::varchar, " +
                            "NULL::varchar, NULL::varchar, NULL::text, ?::text[])"
            )) {
                ps.setString(1, cedula.trim());
                JdbcArrayHelper.setTextArray(ps, 2, con, accesibilidades != null ? accesibilidades : List.of());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
        return obtenerPerfilVisitante(cedula);
    }

    private VisitantePerfilDto mapVisitantePerfil(ResultSet rs, int rowNum) throws SQLException {
        return new VisitantePerfilDto(
                rs.getString("cedula_pasaporte"),
                rs.getString("nombres"),
                rs.getString("apellidos"),
                rs.getString("pais_origen"),
                rs.getString("idioma_nativo"),
                rs.getString("telefono_emergencia"),
                rs.getString("grupo_sanguineo"),
                rs.getString("correo_contacto"),
                rs.getString("telefono_contacto"),
                rs.getString("estado_cuenta"),
                JdbcArrayHelper.toStringList(rs.getArray("requerimientos_acc"))
        );
    }
}
