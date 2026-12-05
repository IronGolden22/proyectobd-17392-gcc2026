package com.proyectobd.backend;

import com.proyectobd.backend.auth.AuthResponse;
import com.proyectobd.backend.auth.LoginRequest;
import com.proyectobd.backend.dashboard.DashboardController.ResumenPlataformaDto;
import com.proyectobd.backend.hitos.HitoDtos.*;
import com.proyectobd.backend.territorio.TerritorioDtos.JerarquiaTerritorialDto;
import com.proyectobd.backend.usuarios.UsuarioDtos.*;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.client.RestClient;

import java.math.BigDecimal;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@TestInstance(TestInstance.Lifecycle.PER_CLASS)
class Hu01ToHu14IntegrationTests {

    private static final String TEMP_VISITANTE = "V-99001122";
    private static final String TEMP_HITO = "Monumento Test Integracion";

    @LocalServerPort
    private int port;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private RestClient client() {
        return RestClient.create("http://localhost:" + port);
    }

    @AfterAll
    void limpiarDatosTemporales() {
        jdbcTemplate.update("DELETE FROM visitante WHERE cedula_pasaporte = ?", TEMP_VISITANTE);
        jdbcTemplate.update(
                "DELETE FROM hito WHERE nombre_estado = 'Distrito Capital' AND nombre_municipio = 'Libertador' AND nombre_parroquia = 'Catedral' AND nombre_hito = ?",
                TEMP_HITO
        );
    }

    @Test
    void resumenYAutenticacionMultiActor() {
        ResumenPlataformaDto resumen = client().get()
                .uri("/api/resumen")
                .retrieve()
                .body(ResumenPlataformaDto.class);

        assertThat(resumen).isNotNull();
        assertThat(resumen.totalHitos()).isGreaterThanOrEqualTo(11);
        assertThat(resumen.totalVisitantes()).isGreaterThanOrEqualTo(3);
        assertThat(resumen.gruposCoexistenciaVertical3d()).isGreaterThanOrEqualTo(2);

        AuthResponse authVisitante = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest("V-30821466", "GabrielClave2026!", null))
                .retrieve()
                .body(AuthResponse.class);
        assertThat(authVisitante).isNotNull();
        assertThat(authVisitante.autenticado()).isTrue();
        assertThat(authVisitante.tipoActor()).isEqualTo("VISITANTE");

        AuthResponse authGuia = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest("RTN-CCS-1042", "GuiaCaracas2026!", "LIC-MINTUR-881"))
                .retrieve()
                .body(AuthResponse.class);
        assertThat(authGuia).isNotNull();
        assertThat(authGuia.autenticado()).isTrue();
        assertThat(authGuia.tipoActor()).isEqualTo("GUIA_TURISTICO");

        int badPassStatus = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest("V-30821466", "ClaveEquivocada99", null))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(badPassStatus).isEqualTo(HttpStatus.UNAUTHORIZED.value());
    }

    @Test
    void flujoVisitanteAccesibilidadModeracionContactoYDisyuncionRm12() {
        limpiarDatosTemporales();

        // HU-01 + HU-02: Registro con accesibilidades
        VisitantePerfilDto creado = client().post()
                .uri("/api/visitantes")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new VisitanteRegistroRequest(
                        TEMP_VISITANTE,
                        "ClavePrueba2026!",
                        "Ana",
                        "Prueba",
                        "Venezuela",
                        "Español",
                        "+58-412-0001122",
                        "O+",
                        "ana.prueba.temp@correo.ve",
                        "+58-414-0001122",
                        List.of("Silla de ruedas")
                ))
                .retrieve()
                .body(VisitantePerfilDto.class);
        assertThat(creado).isNotNull();
        assertThat(creado.requerimientosAcc()).containsExactly("Silla de ruedas");

        // HU-02: Actualizacion de accesibilidad
        VisitantePerfilDto accActualizada = client().put()
                .uri("/api/visitantes/{cedula}/accesibilidad", TEMP_VISITANTE)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new AccesibilidadRequest(List.of("Audio guía descriptiva", "Rampas de acceso continuo")))
                .retrieve()
                .body(VisitantePerfilDto.class);
        assertThat(accActualizada).isNotNull();
        assertThat(accActualizada.requerimientosAcc())
                .containsExactly("Audio guía descriptiva", "Rampas de acceso continuo");

        // RM-12: Rechaza colision de clave natural con Comercio Aliado existente
        int rm12Status = client().post()
                .uri("/api/visitantes")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new VisitanteRegistroRequest(
                        "J-40123456-7",
                        "ClavePrueba2026!",
                        "Choque",
                        "RM12",
                        "Venezuela",
                        "Español",
                        "+58-412-0001199",
                        "A+",
                        null,
                        null,
                        List.of()
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(rm12Status).isEqualTo(HttpStatus.BAD_REQUEST.value());

        // HU-07: Bloquear cuenta
        CuentaResumenDto bloqueada = client().patch()
                .uri("/api/cuentas/estado")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoCuentaRequest("VISITANTE", TEMP_VISITANTE, "bloqueada", null, "Prueba integracion"))
                .retrieve()
                .body(CuentaResumenDto.class);
        assertThat(bloqueada).isNotNull();
        assertThat(bloqueada.estadoCuenta()).isEqualTo("bloqueada");

        // Login bloqueado -> 403
        int loginBloqueado = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest(TEMP_VISITANTE, "ClavePrueba2026!", null))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(loginBloqueado).isEqualTo(HttpStatus.FORBIDDEN.value());

        // HU-08: Edicion sobre cuenta bloqueada -> 400
        int edicionBloqueada = client().put()
                .uri("/api/cuentas/contacto")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new ActualizarContactoRequest("VISITANTE", TEMP_VISITANTE, null, "nuevo@correo.ve", null, null, null))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(edicionBloqueada).isEqualTo(HttpStatus.BAD_REQUEST.value());

        // HU-07 + HU-08: Reactivar y actualizar contacto
        client().patch()
                .uri("/api/cuentas/estado")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoCuentaRequest("VISITANTE", TEMP_VISITANTE, "activa", null, "Reactivacion prueba"))
                .retrieve()
                .body(CuentaResumenDto.class);

        CuentaResumenDto contactoOk = client().put()
                .uri("/api/cuentas/contacto")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new ActualizarContactoRequest("VISITANTE", TEMP_VISITANTE, null, "ana.actualizada@correo.ve", "+58-424-9998877", null, null))
                .retrieve()
                .body(CuentaResumenDto.class);
        assertThat(contactoOk).isNotNull();
        assertThat(contactoOk.correoContacto()).isEqualTo("ana.actualizada@correo.ve");
    }

    @Test
    void guiasComerciosEntesYTerritorioHu04aHu09() {
        List<GuiaDto> guiasFrances = client().get()
                .uri("/api/guias?idioma=Francés")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(guiasFrances).isNotEmpty();
        assertThat(guiasFrances.get(0).nroRtn()).isEqualTo("RTN-CCS-1042");

        List<ComercioDto> comercios = client().get()
                .uri("/api/comercios")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(comercios).hasSizeGreaterThanOrEqualTo(2);

        List<EntePublicoDto> entes = client().get()
                .uri("/api/entes")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(entes).hasSizeGreaterThanOrEqualTo(2);

        int rifInvalido = client().post()
                .uri("/api/comercios")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new ComercioRegistroRequest(
                        "RIF-MALO", "ClaveComercio26!", "Razon Test", "Gastronomia", 10,
                        "PS-1", "01020304", "08:00-18:00", null, null, null
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(rifInvalido).isEqualTo(HttpStatus.BAD_REQUEST.value());

        List<JerarquiaTerritorialDto> jerarquia = client().get()
                .uri("/api/territorio/jerarquia?estado=Distrito Capital")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(jerarquia).hasSizeGreaterThanOrEqualTo(3);
    }

    @Test
    void hitos3dGeodesiaUnicidadCoexistenciaYFichaHu10aHu14() {
        List<HitoCatalogoDto> hitos = client().get()
                .uri("/api/hitos?estado=Distrito Capital")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(hitos).hasSizeGreaterThanOrEqualTo(4);

        HitoFichaIntegralDto ficha = client().get()
                .uri("/api/hitos/ficha?estado=Distrito Capital&municipio=Libertador&parroquia=Catedral&nombreHito=Casa Natal del Libertador")
                .retrieve()
                .body(HitoFichaIntegralDto.class);
        assertThat(ficha).isNotNull();
        assertThat(ficha.cantidadAnclajesRa()).isGreaterThanOrEqualTo(1);
        assertThat(ficha.paradasCercanas()).isNotEmpty();

        Distancia3dDto dist = client().get()
                .uri("/api/hitos/distancia-3d?lat1=10.506180&lon1=-66.914630&alt1=910&lat2=10.506180&lon2=-66.914630&alt2=914.50")
                .retrieve()
                .body(Distancia3dDto.class);
        assertThat(dist).isNotNull();
        assertThat(dist.desnivelVerticalM()).isEqualByComparingTo("4.50");
        assertThat(dist.distancia3dM()).isEqualByComparingTo("4.50");

        List<HitoCercano3dDto> cercanos = client().get()
                .uri("/api/hitos/cercanos-3d?latitud=10.506180&longitud=-66.914630&altitudMsnm=910&radioMaxM=500")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(cercanos).hasSizeGreaterThanOrEqualTo(3);

        List<CoexistenciaVerticalGrupoDto> grupos = client().get()
                .uri("/api/hitos/coexistencia-vertical")
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(grupos).hasSizeGreaterThanOrEqualTo(2);

        // HU-12: Nombre duplicado en misma parroquia debe fallar
        int dupNombre = client().post()
                .uri("/api/hitos")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new RegistrarHitoRequest(
                        "Distrito Capital", "Libertador", "Catedral", "plaza bolívar de caracas",
                        new BigDecimal("10.506999"), new BigDecimal("-66.914999"), new BigDecimal("925.00"),
                        "disponible", true, "Historia de prueba", List.of("historico"), List.of(), List.of()
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(dupNombre).isEqualTo(HttpStatus.BAD_REQUEST.value());

        // HU-14: libre_acceso = false y disponible sin horarios debe fallar
        int sinHorarios = client().post()
                .uri("/api/hitos")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new RegistrarHitoRequest(
                        "Distrito Capital", "Libertador", "Catedral", TEMP_HITO,
                        new BigDecimal("10.506555"), new BigDecimal("-66.914555"), new BigDecimal("928.00"),
                        "disponible", false, "Historia de prueba", List.of("historico"), List.of(), List.of()
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(sinHorarios).isEqualTo(HttpStatus.BAD_REQUEST.value());
    }
}
