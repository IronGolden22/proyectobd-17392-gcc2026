package com.proyectobd.backend.dashboard;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthorizationService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * Controlador de resumen en vivo de las entidades de HU-01 a HU-14.
 */
@RestController
@RequestMapping("/api/resumen")
@Transactional(readOnly = true)
public class DashboardController {

    private final JdbcTemplate jdbcTemplate;
    private final AuthorizationService authorizationService;

    public DashboardController(JdbcTemplate jdbcTemplate, AuthorizationService authorizationService) {
        this.jdbcTemplate = jdbcTemplate;
        this.authorizationService = authorizationService;
    }

    @GetMapping
    public ResumenPlataformaDto obtenerResumen() {
        authorizationService.requireAdminSistema();

        Integer visitantes = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM visitante", Integer.class);
        Integer guiasTotal = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM guia_turistico", Integer.class);
        Integer guiasActivos = jdbcTemplate.queryForObject(
                "SELECT COUNT(*) FROM guia_turistico WHERE estado_cuenta = 'activa'", Integer.class);
        Integer comercios = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM comercio_aliado", Integer.class);
        Integer entes = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM ente_publico", Integer.class);

        Map<String, Integer> estadosCuenta = jdbcTemplate.query(
                """
                SELECT estado_cuenta, COUNT(*) AS total
                  FROM (
                      SELECT estado_cuenta FROM visitante
                      UNION ALL
                      SELECT estado_cuenta FROM guia_turistico
                      UNION ALL
                      SELECT estado_cuenta FROM comercio_aliado
                      UNION ALL
                      SELECT estado_cuenta FROM ente_publico
                  ) t
                 GROUP BY estado_cuenta
                """,
                rs -> {
                    Map<String, Integer> map = new java.util.LinkedHashMap<>();
                    map.put("activa", 0);
                    map.put("suspendida", 0);
                    map.put("bloqueada", 0);
                    while (rs.next()) {
                        map.put(rs.getString("estado_cuenta"), rs.getInt("total"));
                    }
                    return map;
                }
        );

        Integer estadosTerr = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM estado", Integer.class);
        Integer municipios = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM municipio", Integer.class);
        Integer parroquias = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM parroquia", Integer.class);
        Integer hitosTotal = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM hito", Integer.class);

        Map<String, Integer> estadosHito = jdbcTemplate.query(
                "SELECT estado_operativo, COUNT(*) AS total FROM hito GROUP BY estado_operativo",
                rs -> {
                    Map<String, Integer> map = new java.util.LinkedHashMap<>();
                    map.put("disponible", 0);
                    map.put("en restauracion", 0);
                    map.put("clausurado temporalmente", 0);
                    map.put("cerrado permanentemente", 0);
                    while (rs.next()) {
                        map.put(rs.getString("estado_operativo"), rs.getInt("total"));
                    }
                    return map;
                }
        );

        Integer grupos3d = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*) FROM (
                    SELECT latitud, longitud
                      FROM hito
                     GROUP BY latitud, longitud
                    HAVING COUNT(*) > 1
                ) sub
                """,
                Integer.class
        );

        return new ResumenPlataformaDto(
                visitantes != null ? visitantes : 0,
                guiasTotal != null ? guiasTotal : 0,
                guiasActivos != null ? guiasActivos : 0,
                comercios != null ? comercios : 0,
                entes != null ? entes : 0,
                estadosCuenta != null ? estadosCuenta : Map.of(),
                estadosTerr != null ? estadosTerr : 0,
                municipios != null ? municipios : 0,
                parroquias != null ? parroquias : 0,
                hitosTotal != null ? hitosTotal : 0,
                estadosHito != null ? estadosHito : Map.of(),
                grupos3d != null ? grupos3d : 0
        );
    }

    @GetMapping("/patrimonial")
    public ResumenPatrimonialDto obtenerResumenPatrimonial() {
        authorizationService.requireRoles(
                ActorRole.ADMIN_PATRIMONIAL,
                ActorRole.ADMIN_SISTEMA,
                ActorRole.ENTE_PUBLICO
        );

        Integer estadosTerr = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM estado", Integer.class);
        Integer municipios = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM municipio", Integer.class);
        Integer parroquias = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM parroquia", Integer.class);
        Integer hitosTotal = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM hito", Integer.class);
        Integer anclajesRa = jdbcTemplate.queryForObject("SELECT COUNT(*) FROM punto_anclaje_ra", Integer.class);
        Integer grupos3d = jdbcTemplate.queryForObject(
                """
                SELECT COUNT(*) FROM (
                    SELECT latitud, longitud
                      FROM hito
                     GROUP BY latitud, longitud
                    HAVING COUNT(*) > 1
                ) sub
                """,
                Integer.class
        );

        return new ResumenPatrimonialDto(
                estadosTerr != null ? estadosTerr : 0,
                municipios != null ? municipios : 0,
                parroquias != null ? parroquias : 0,
                hitosTotal != null ? hitosTotal : 0,
                anclajesRa != null ? anclajesRa : 0,
                grupos3d != null ? grupos3d : 0
        );
    }

    public record ResumenPlataformaDto(
            int totalVisitantes,
            int totalGuias,
            int guiasActivos,
            int totalComercios,
            int totalEntes,
            Map<String, Integer> cuentasPorEstado,
            int totalEstados,
            int totalMunicipios,
            int totalParroquias,
            int totalHitos,
            Map<String, Integer> hitosPorEstadoOperativo,
            int gruposCoexistenciaVertical3d
    ) {
    }

    public record ResumenPatrimonialDto(
            int totalEstados,
            int totalMunicipios,
            int totalParroquias,
            int totalHitos,
            int totalAnclajesRa,
            int gruposCoexistenciaVertical3d
    ) {
    }
}
