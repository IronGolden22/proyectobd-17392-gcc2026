package com.proyectobd.backend;

import com.proyectobd.backend.auth.AuthResponse;
import com.proyectobd.backend.auth.LoginRequest;
import com.proyectobd.backend.promocionesincidencias.IncidenciaController.AltaIncidencia;
import com.proyectobd.backend.promocionesincidencias.IncidenciaController.CambiarEstadoIncidencia;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.client.RestClient;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class IncidenciasAdminIntegrationTests {

    @LocalServerPort
    private int port;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private final List<Integer> foliosCreados = new ArrayList<>();

    private RestClient client() {
        return RestClient.create("http://localhost:" + port);
    }

    private String loginToken(String identificador, String contrasena) {
        AuthResponse auth = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest(identificador, contrasena, null))
                .retrieve()
                .body(AuthResponse.class);
        assertThat(auth).isNotNull();
        assertThat(auth.autenticado()).isTrue();
        return auth.token();
    }

    @AfterEach
    void limpiarReportesTemporales() {
        for (Integer folio : foliosCreados) {
            jdbcTemplate.update("DELETE FROM reporte_incidencia WHERE nro_reporte = ?", folio);
        }
        foliosCreados.clear();
    }

    @Test
    @SuppressWarnings("unchecked")
    void visitanteReportaYAdminSistemaLoVeYValida() {
        String tokenVisitante = loginToken("V-28451902", "ClaveVisitante2026!");
        String tokenAdmin = loginToken("ADM-SYS-01", "SistemaVzla2026!");

        String descripcion = "Luminaria apagada en bulevar prueba integracion";
        AltaIncidencia creada = client().post()
                .uri("/api/v1/incidencias")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .header("X-RVZ-Write", "1")
                .contentType(MediaType.APPLICATION_JSON)
                .body(Map.of(
                        "descripcion", descripcion,
                        "severidad", "medio",
                        "deteccion", "2026-12-07T14:00:00Z",
                        "resolucionEstimada", "2026-12-09T18:00:00Z",
                        "codigoVia", "VIA-CCS-01"
                ))
                .retrieve()
                .body(AltaIncidencia.class);

        assertThat(creada).isNotNull();
        assertThat(creada.estado()).isEqualTo("preliminar");
        foliosCreados.add(creada.nroReporte());

        Map<String, Object> listadoAdmin = client().get()
                .uri("/api/v1/incidencias?page=0&size=20&q=" + creada.nroReporte())
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdmin)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});

        assertThat(listadoAdmin).isNotNull();
        List<Map<String, Object>> items = (List<Map<String, Object>>) listadoAdmin.get("items");
        assertThat(items).anySatisfy(item -> {
            assertThat(((Number) item.get("nroReporte")).intValue()).isEqualTo(creada.nroReporte());
            assertThat(item.get("reportante")).isEqualTo("V-28451902");
            assertThat(item.get("estado")).isEqualTo("preliminar");
        });

        Map<String, Object> activada = client().patch()
                .uri("/api/v1/incidencias/" + creada.nroReporte() + "/estado")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdmin)
                .header("X-RVZ-Write", "1")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoIncidencia("activar", "medio", null))
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});

        assertThat(activada).isNotNull();
        assertThat(activada.get("estado")).isEqualTo("activo");
        assertThat(activada.get("validador")).isNotNull();

        Map<String, Object> cerrada = client().patch()
                .uri("/api/v1/incidencias/" + creada.nroReporte() + "/estado")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdmin)
                .header("X-RVZ-Write", "1")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoIncidencia("cerrar", null, null))
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});

        assertThat(cerrada).isNotNull();
        assertThat(cerrada.get("estado")).isEqualTo("resuelto");
    }
}
