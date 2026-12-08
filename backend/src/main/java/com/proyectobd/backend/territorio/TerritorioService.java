package com.proyectobd.backend.territorio;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.common.ResourceNotFoundException;
import com.proyectobd.backend.territorio.TerritorioDtos.JerarquiaTerritorialDto;
import com.proyectobd.backend.territorio.TerritorioDtos.RegistrarJerarquiaRequest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.List;

/**
 * Servicio para consulta y registro atomico Estado -> Municipio -> Parroquia (HU-09).
 */
@Service
@Transactional(readOnly = true)
public class TerritorioService {

    private final JdbcTemplate jdbcTemplate;

    public TerritorioService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public List<JerarquiaTerritorialDto> listarJerarquia(String estado, String municipio) {
        return jdbcTemplate.query(
                con -> {
                    PreparedStatement ps = con.prepareStatement(
                            "SELECT * FROM ga_fn_listar_jerarquia_territorial(?::varchar, ?::varchar)"
                    );
                    JdbcArrayHelper.setNullableVarchar(ps, 1, estado);
                    JdbcArrayHelper.setNullableVarchar(ps, 2, municipio);
                    return ps;
                },
                (rs, rowNum) -> new JerarquiaTerritorialDto(
                        rs.getString("nombre_estado"),
                        rs.getString("nombre_municipio"),
                        rs.getString("nombre_parroquia"),
                        rs.getLong("total_hitos"),
                        rs.getLong("hitos_disponibles")
                )
        );
    }

    public List<String> listarEstados() {
        return jdbcTemplate.queryForList(
                "SELECT nombre_estado FROM estado ORDER BY nombre_estado",
                String.class
        );
    }

    public List<String> listarMunicipios(String estado) {
        if (estado == null || estado.isBlank()) {
            return jdbcTemplate.queryForList(
                    "SELECT DISTINCT nombre_municipio FROM municipio ORDER BY nombre_municipio",
                    String.class
            );
        }
        return jdbcTemplate.queryForList(
                """
                SELECT nombre_municipio
                  FROM municipio
                 WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                 ORDER BY nombre_municipio
                """,
                String.class,
                estado
        );
    }

    public List<String> listarParroquias(String estado, String municipio) {
        if (estado == null || estado.isBlank() || municipio == null || municipio.isBlank()) {
            return List.of();
        }
        return jdbcTemplate.queryForList(
                """
                SELECT nombre_parroquia
                  FROM parroquia
                 WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?))
                 ORDER BY nombre_parroquia
                """,
                String.class,
                estado, municipio
        );
    }

    @Transactional
    public JerarquiaTerritorialDto registrarJerarquia(RegistrarJerarquiaRequest req) {
        jdbcTemplate.execute((Connection con) -> {
            try (PreparedStatement ps = con.prepareStatement(
                    "CALL ga_sp_registrar_jerarquia_territorial(?::varchar, ?::varchar, ?::varchar)"
            )) {
                ps.setString(1, req.nombreEstado().trim());
                ps.setString(2, req.nombreMunicipio().trim());
                ps.setString(3, req.nombreParroquia().trim());
                ps.execute();
            }
            return null;
        });
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");

        String parNorm = req.nombreParroquia().trim();
        return listarJerarquia(req.nombreEstado().trim(), req.nombreMunicipio().trim()).stream()
                .filter(item -> item.nombreParroquia().equalsIgnoreCase(parNorm))
                .findFirst()
                .orElseGet(() -> new JerarquiaTerritorialDto(
                        req.nombreEstado().trim(),
                        req.nombreMunicipio().trim(),
                        parNorm,
                        0L,
                        0L
                ));
    }

    @Transactional
    public void eliminarParroquia(String estado, String municipio, String parroquia) {
        int affected = jdbcTemplate.update(
                """
                DELETE FROM parroquia
                 WHERE LOWER(BTRIM(nombre_estado)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_municipio)) = LOWER(BTRIM(?))
                   AND LOWER(BTRIM(nombre_parroquia)) = LOWER(BTRIM(?))
                """,
                estado, municipio, parroquia
        );
        if (affected == 0) {
            throw new ResourceNotFoundException("Parroquia no encontrada en la jerarquia territorial.");
        }
        jdbcTemplate.execute("SET CONSTRAINTS ALL IMMEDIATE");
    }
}
