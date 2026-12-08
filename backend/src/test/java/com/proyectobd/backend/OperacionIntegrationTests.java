package com.proyectobd.backend;

import com.proyectobd.backend.operacion.OperacionDtos.ModerarEvaluacionRequest;
import com.proyectobd.backend.operacion.OperacionDtos.ReportesGestionResponse;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.http.HttpStatus;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientResponseException;

import java.util.LinkedHashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class OperacionIntegrationTests {

    @LocalServerPort
    int port;

    private RestClient client() {
        return RestClient.builder()
                .baseUrl("http://localhost:" + port)
                .build();
    }

    private String login(String tipoActor, String identificador, String codLicencia, String contrasena) {
        Map<String, Object> body = new LinkedHashMap<>();
        body.put("tipoActor", tipoActor);
        body.put("identificador", identificador);
        body.put("contrasena", contrasena);
        if (codLicencia != null) {
            body.put("codLicencia", codLicencia);
        }
        @SuppressWarnings("unchecked")
        Map<String, Object> res = client().post()
                .uri("/api/auth/login")
                .body(body)
                .retrieve()
                .body(Map.class);
        assertNotNull(res);
        assertEquals(Boolean.TRUE, res.get("autenticado"));
        return (String) res.get("token");
    }

    @Test
    void permisosDeOperacionReportesYModeracionPorRol() {
        String tokenVisitante = login("VISITANTE", "V-30821466", null, "GabrielClave2026!");
        String tokenGuia = login("GUIA_TURISTICO", "RTN-CCS-1042", "LIC-MINTUR-881", "GuiaCaracas2026!");
        String tokenComercio = login("COMERCIO_ALIADO", "J-40123456-7", null, "ComercioSanJacinto26!");
        String tokenEnte = login("ENTE_PUBLICO", "G-20001234-5", null, "EnteIpc2026!");
        String tokenAdminPat = login("ADMIN_PATRIMONIAL", "ADM-PAT-01", null, "PatrimonioVzla2026!");
        String tokenAdminSys = login("ADMIN_SISTEMA", "ADM-SYS-01", null, "SistemaVzla2026!");

        // Reportes permitidos a ENTE_PUBLICO, ADMIN_PATRIMONIAL, ADMIN_SISTEMA y denegados a VISITANTE/GUIA/COMERCIO
        for (String tok : new String[]{tokenEnte, tokenAdminPat, tokenAdminSys}) {
            ReportesGestionResponse rep = client().get()
                    .uri("/api/operacion/reportes?soloCriticas=false")
                    .header("Authorization", "Bearer " + tok)
                    .retrieve()
                    .body(ReportesGestionResponse.class);
            assertNotNull(rep);
            assertFalse(rep.resumenIncidencias().isEmpty());
            assertFalse(rep.metricasExperiencias().isEmpty());
        }

        for (String tok : new String[]{tokenVisitante, tokenGuia, tokenComercio}) {
            RestClientResponseException ex = assertThrows(RestClientResponseException.class, () ->
                    client().get()
                            .uri("/api/operacion/reportes")
                            .header("Authorization", "Bearer " + tok)
                            .retrieve()
                            .toBodilessEntity()
            );
            assertEquals(HttpStatus.FORBIDDEN, ex.getStatusCode());
        }

        // Todos los roles autenticados pueden consultar evaluaciones y credenciales
        for (String tok : new String[]{tokenVisitante, tokenGuia, tokenComercio, tokenEnte, tokenAdminPat, tokenAdminSys}) {
            Map<?, ?> evals = client().get()
                    .uri("/api/operacion/evaluaciones")
                    .header("Authorization", "Bearer " + tok)
                    .retrieve()
                    .body(Map.class);
            assertNotNull(evals);

            Object[] creds = client().get()
                    .uri("/api/operacion/credenciales")
                    .header("Authorization", "Bearer " + tok)
                    .retrieve()
                    .body(Object[].class);
            assertNotNull(creds);
        }

        // Moderación de evaluación permitida a ADMIN_PATRIMONIAL (ocultar y luego restaurar) y denegada a GUIA
        RestClientResponseException forbiddenMod = assertThrows(RestClientResponseException.class, () ->
                client().patch()
                        .uri("/api/operacion/evaluaciones/RES-2026-0001/moderar")
                        .header("Authorization", "Bearer " + tokenGuia)
                        .body(new ModerarEvaluacionRequest("ocultar", "prueba"))
                        .retrieve()
                        .toBodilessEntity()
        );
        assertEquals(HttpStatus.FORBIDDEN, forbiddenMod.getStatusCode());

        client().patch()
                .uri("/api/operacion/evaluaciones/RES-2026-0001/moderar")
                .header("Authorization", "Bearer " + tokenAdminPat)
                .body(new ModerarEvaluacionRequest("ocultar", "Revisión temporal"))
                .retrieve()
                .toBodilessEntity();

        client().patch()
                .uri("/api/operacion/evaluaciones/RES-2026-0001/moderar")
                .header("Authorization", "Bearer " + tokenAdminPat)
                .body(new ModerarEvaluacionRequest("restaurar", null))
                .retrieve()
                .toBodilessEntity();
    }
}
