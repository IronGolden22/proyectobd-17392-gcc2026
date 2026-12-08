package com.proyectobd.backend;

import com.proyectobd.backend.auth.AuthResponse;
import com.proyectobd.backend.auth.LoginRequest;
import com.proyectobd.backend.dashboard.DashboardController.ResumenPatrimonialDto;
import com.proyectobd.backend.dashboard.DashboardController.ResumenPlataformaDto;
import com.proyectobd.backend.hitos.HitoDtos.*;
import com.proyectobd.backend.territorio.TerritorioDtos.JerarquiaTerritorialDto;
import com.proyectobd.backend.territorio.TerritorioDtos.RegistrarJerarquiaRequest;
import com.proyectobd.backend.usuarios.UsuarioDtos.*;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.TestInstance;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.HttpHeaders;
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
    private static final String TEMP_AR_CODE = "AR-TEST-PAT-01";
    private static final String TEMP_PARROQUIA = "Parroquia Test Borrable";

    @LocalServerPort
    private int port;

    @Autowired
    private JdbcTemplate jdbcTemplate;

    private RestClient client() {
        return RestClient.create("http://localhost:" + port);
    }

    private String loginToken(String identificador, String contrasena, String codLicencia) {
        AuthResponse auth = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest(identificador, contrasena, codLicencia))
                .retrieve()
                .body(AuthResponse.class);
        assertThat(auth).isNotNull();
        assertThat(auth.autenticado()).isTrue();
        assertThat(auth.token()).isNotBlank();
        return auth.token();
    }

    @AfterAll
    void limpiarDatosTemporales() {
        jdbcTemplate.update(
                "DELETE FROM punto_anclaje_ra WHERE codigo_recurso_3d = ?",
                TEMP_AR_CODE
        );
        jdbcTemplate.update(
                "DELETE FROM hito WHERE nombre_estado = 'Distrito Capital' AND nombre_municipio = 'Libertador' AND nombre_parroquia = 'Catedral' AND nombre_hito = ?",
                TEMP_HITO
        );
        jdbcTemplate.update(
                "DELETE FROM parroquia WHERE nombre_estado = 'Distrito Capital' AND nombre_municipio = 'Libertador' AND nombre_parroquia = ?",
                TEMP_PARROQUIA
        );
        jdbcTemplate.update("DELETE FROM visitante WHERE cedula_pasaporte = ?", TEMP_VISITANTE);
    }

    @Test
    void bloqueoSinSesionYAutenticacionDeLos6Roles() {
        // Sin token, endpoints protegidos deben responder 401 Unauthorized
        int unauthResumen = client().get()
                .uri("/api/resumen")
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(unauthResumen).isEqualTo(HttpStatus.UNAUTHORIZED.value());

        int unauthHitos = client().get()
                .uri("/api/hitos")
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(unauthHitos).isEqualTo(HttpStatus.UNAUTHORIZED.value());

        int unauthGuiasPost = client().post()
                .uri("/api/guias")
                .contentType(MediaType.APPLICATION_JSON)
                .body("{}")
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(unauthGuiasPost).isEqualTo(HttpStatus.UNAUTHORIZED.value());

        // Autenticacion de todos los roles incluyendo los 2 administradores unicos
        String tokenAdminSys = loginToken("ADM-SYS-01", "SistemaVzla2026!", null);
        String tokenAdminPat = loginToken("ADM-PAT-01", "PatrimonioVzla2026!", null);
        String tokenVisitante = loginToken("V-30821466", "GabrielClave2026!", null);
        String tokenGuia = loginToken("RTN-CCS-1042", "GuiaCaracas2026!", "LIC-MINTUR-881");
        String tokenComercio = loginToken("J-40123456-7", "ComercioSanJacinto26!", null);
        String tokenEnte = loginToken("G-20001234-5", "EnteIpc2026!", null);

        assertThat(tokenAdminSys).isNotBlank();
        assertThat(tokenAdminPat).isNotBlank();
        assertThat(tokenVisitante).isNotBlank();
        assertThat(tokenGuia).isNotBlank();
        assertThat(tokenComercio).isNotBlank();
        assertThat(tokenEnte).isNotBlank();

        // Admin Sistema accede al resumen global
        ResumenPlataformaDto resumen = client().get()
                .uri("/api/resumen")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
                .retrieve()
                .body(ResumenPlataformaDto.class);
        assertThat(resumen).isNotNull();
        assertThat(resumen.totalHitos()).isGreaterThanOrEqualTo(11);
        assertThat(resumen.totalVisitantes()).isGreaterThanOrEqualTo(3);
        assertThat(resumen.gruposCoexistenciaVertical3d()).isGreaterThanOrEqualTo(2);

        // Admin Patrimonial accede al resumen patrimonial pero NO al global de usuarios
        ResumenPatrimonialDto resPat = client().get()
                .uri("/api/resumen/patrimonial")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .retrieve()
                .body(ResumenPatrimonialDto.class);
        assertThat(resPat).isNotNull();
        assertThat(resPat.totalAnclajesRa()).isGreaterThanOrEqualTo(3);

        int patResumenGlobal = client().get()
                .uri("/api/resumen")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(patResumenGlobal).isEqualTo(HttpStatus.FORBIDDEN.value());

        // Clave erronea -> 401
        int badPassStatus = client().post()
                .uri("/api/auth/login")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new LoginRequest("ADM-SYS-01", "ClaveEquivocada99", null))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(badPassStatus).isEqualTo(HttpStatus.UNAUTHORIZED.value());
    }

    @Test
    void flujoVisitantePublicoAccesibilidadModeracionExclusivaAdminSistemaYDisyuncionRm12() {
        limpiarDatosTemporales();

        // HU-01 + HU-02: Auto-registro publico exclusivo para visitantes (sin token)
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

        String tokenTempVisitante = loginToken(TEMP_VISITANTE, "ClavePrueba2026!", null);

        // HU-02: El propio visitante actualiza su accesibilidad
        VisitantePerfilDto accActualizada = client().put()
                .uri("/api/visitantes/{cedula}/accesibilidad", TEMP_VISITANTE)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenTempVisitante)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new AccesibilidadRequest(List.of("Audio guía descriptiva", "Rampas de acceso continuo")))
                .retrieve()
                .body(VisitantePerfilDto.class);
        assertThat(accActualizada).isNotNull();
        assertThat(accActualizada.requerimientosAcc())
                .containsExactly("Audio guía descriptiva", "Rampas de acceso continuo");

        // Aislamiento: visitante NO puede leer otro visitante ni listar todos ni moderar cuentas
        int otroVisitanteStatus = client().get()
                .uri("/api/visitantes/{cedula}", "V-30821466")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenTempVisitante)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(otroVisitanteStatus).isEqualTo(HttpStatus.FORBIDDEN.value());

        int listarTodosVisitantes = client().get()
                .uri("/api/visitantes")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenTempVisitante)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(listarTodosVisitantes).isEqualTo(HttpStatus.FORBIDDEN.value());

        int visitanteModerar = client().patch()
                .uri("/api/cuentas/estado")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenTempVisitante)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoCuentaRequest("VISITANTE", TEMP_VISITANTE, "bloqueada", null, "Intento no autorizado"))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(visitanteModerar).isEqualTo(HttpStatus.FORBIDDEN.value());

        // RM-12: Rechaza colision de clave natural con Comercio Aliado y con Administrador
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

        int rm12AdminStatus = client().post()
                .uri("/api/visitantes")
                .contentType(MediaType.APPLICATION_JSON)
                .body(new VisitanteRegistroRequest(
                        "ADM-SYS-01",
                        "ClavePrueba2026!",
                        "Choque",
                        "Admin",
                        "Venezuela",
                        "Español",
                        "+58-412-0001199",
                        "A+",
                        null,
                        null,
                        List.of()
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(rm12AdminStatus).isEqualTo(HttpStatus.BAD_REQUEST.value());

        // Admin Patrimonial NO puede moderar cuentas (HU-07 exclusivo de Admin Sistema)
        String tokenAdminPat = loginToken("ADM-PAT-01", "PatrimonioVzla2026!", null);
        int patModerar = client().patch()
                .uri("/api/cuentas/estado")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoCuentaRequest("VISITANTE", TEMP_VISITANTE, "bloqueada", null, "No autorizado"))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(patModerar).isEqualTo(HttpStatus.FORBIDDEN.value());

        // HU-07: Admin Sistema bloquea cuenta
        String tokenAdminSys = loginToken("ADM-SYS-01", "SistemaVzla2026!", null);
        CuentaResumenDto bloqueada = client().patch()
                .uri("/api/cuentas/estado")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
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

        // HU-08: Edicion sobre cuenta bloqueada -> 400 (regla PostgreSQL)
        int edicionBloqueada = client().put()
                .uri("/api/cuentas/contacto")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new ActualizarContactoRequest("VISITANTE", TEMP_VISITANTE, null, "nuevo@correo.ve", null, null, null))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(edicionBloqueada).isEqualTo(HttpStatus.BAD_REQUEST.value());

        // HU-07 + HU-08: Admin Sistema reactiva y el visitante actualiza su propio contacto
        client().patch()
                .uri("/api/cuentas/estado")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new CambiarEstadoCuentaRequest("VISITANTE", TEMP_VISITANTE, "activa", null, "Reactivacion prueba"))
                .retrieve()
                .body(CuentaResumenDto.class);

        CuentaResumenDto contactoOk = client().put()
                .uri("/api/cuentas/contacto")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenTempVisitante)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new ActualizarContactoRequest("VISITANTE", TEMP_VISITANTE, null, "ana.actualizada@correo.ve", "+58-424-9998877", null, null))
                .retrieve()
                .body(CuentaResumenDto.class);
        assertThat(contactoOk).isNotNull();
        assertThat(contactoOk.correoContacto()).isEqualTo("ana.actualizada@correo.ve");
    }

    @Test
    void separacionPorRolesEnGuiasComerciosEntesYTerritorio() {
        String tokenVisitante = loginToken("V-30821466", "GabrielClave2026!", null);
        String tokenGuia = loginToken("RTN-CCS-1042", "GuiaCaracas2026!", "LIC-MINTUR-881");
        String tokenComercio = loginToken("J-40123456-7", "ComercioSanJacinto26!", null);
        String tokenEnte = loginToken("G-20001234-5", "EnteIpc2026!", null);
        String tokenAdminSys = loginToken("ADM-SYS-01", "SistemaVzla2026!", null);

        // Visitante consulta guias (HU-04) y territorio (HU-09), pero sin telefono_emergencia ni escrituras
        List<GuiaDto> guiasFrances = client().get()
                .uri("/api/guias?idioma=Francés")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(guiasFrances).isNotEmpty();
        assertThat(guiasFrances.get(0).nroRtn()).isEqualTo("RTN-CCS-1042");
        assertThat(guiasFrances.get(0).telefonoEmergencia()).isNull();

        int visitanteRegistraTerr = client().post()
                .uri("/api/territorio/jerarquia")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new RegistrarJerarquiaRequest("Distrito Capital", "Libertador", "Ilegal"))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(visitanteRegistraTerr).isEqualTo(HttpStatus.FORBIDDEN.value());

        // Guia accede a su propio perfil y parametrizacion, no al de otro guia
        GuiaDto miGuia = client().get()
                .uri("/api/guias/RTN-CCS-1042/LIC-MINTUR-881")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenGuia)
                .retrieve()
                .body(GuiaDto.class);
        assertThat(miGuia).isNotNull();
        assertThat(miGuia.nroRtn()).isEqualTo("RTN-CCS-1042");

        int otroGuiaStatus = client().get()
                .uri("/api/guias/RTN-MIR-2075/LIC-MINTUR-914")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenGuia)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(otroGuiaStatus).isEqualTo(HttpStatus.FORBIDDEN.value());

        // Comercio accede a su propio comercio (HU-05), no a la lista global
        ComercioDto miComercio = client().get()
                .uri("/api/comercios/J-40123456-7")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenComercio)
                .retrieve()
                .body(ComercioDto.class);
        assertThat(miComercio).isNotNull();

        int comercioListaGlobal = client().get()
                .uri("/api/comercios")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenComercio)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(comercioListaGlobal).isEqualTo(HttpStatus.FORBIDDEN.value());

        // Ente Publico accede a su propio ente (HU-06) y a territorio (HU-09), pero no a AR
        EntePublicoDto miEnte = client().get()
                .uri("/api/entes/G-20001234-5")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenEnte)
                .retrieve()
                .body(EntePublicoDto.class);
        assertThat(miEnte).isNotNull();

        int enteCreaAr = client().post()
                .uri("/api/hitos/ar")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenEnte)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new AnclajeRaRequest(
                        "Distrito Capital", "Libertador", "Catedral", "Plaza Bolívar de Caracas",
                        TEMP_AR_CODE, new BigDecimal("10.506180"), new BigDecimal("-66.914630"),
                        new BigDecimal("1.50"), new BigDecimal("180.00"), new BigDecimal("0.00"),
                        new BigDecimal("0.00"), new BigDecimal("25.00"), new BigDecimal("1.000")
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(enteCreaAr).isEqualTo(HttpStatus.FORBIDDEN.value());

        // Admin Sistema tiene supervision completa de listados y validacion de constraints
        List<ComercioDto> comercios = client().get()
                .uri("/api/comercios")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(comercios).hasSizeGreaterThanOrEqualTo(2);

        List<EntePublicoDto> entes = client().get()
                .uri("/api/entes")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(entes).hasSizeGreaterThanOrEqualTo(2);

        int rifInvalido = client().post()
                .uri("/api/comercios")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminSys)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new ComercioRegistroRequest(
                        "RIF-MALO", "ClaveComercio26!", "Razon Test", "Gastronomia", 10,
                        "PS-1", "01020304", "08:00-18:00", null, null, null
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(rifInvalido).isEqualTo(HttpStatus.BAD_REQUEST.value());

        List<JerarquiaTerritorialDto> jerarquia = client().get()
                .uri("/api/territorio/jerarquia?estado=Distrito Capital")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(jerarquia).hasSizeGreaterThanOrEqualTo(3);
    }

    @Test
    void controlTotalAdminPatrimonialTerritorioHitos3dYArHu09aHu14() {
        limpiarDatosTemporales();

        String tokenAdminPat = loginToken("ADM-PAT-01", "PatrimonioVzla2026!", null);
        String tokenVisitante = loginToken("V-30821466", "GabrielClave2026!", null);

        // Consultas HU-10..HU-14 disponibles para visitante
        List<HitoCatalogoDto> hitos = client().get()
                .uri("/api/hitos?estado=Distrito Capital")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(hitos).hasSizeGreaterThanOrEqualTo(4);

        HitoFichaIntegralDto ficha = client().get()
                .uri("/api/hitos/ficha?estado=Distrito Capital&municipio=Libertador&parroquia=Catedral&nombreHito=Casa Natal del Libertador")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(HitoFichaIntegralDto.class);
        assertThat(ficha).isNotNull();
        assertThat(ficha.cantidadAnclajesRa()).isGreaterThanOrEqualTo(1);
        assertThat(ficha.paradasCercanas()).isNotEmpty();

        Distancia3dDto dist = client().get()
                .uri("/api/hitos/distancia-3d?lat1=10.506180&lon1=-66.914630&alt1=910&lat2=10.506180&lon2=-66.914630&alt2=914.50")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(Distancia3dDto.class);
        assertThat(dist).isNotNull();
        assertThat(dist.desnivelVerticalM()).isEqualByComparingTo("4.50");
        assertThat(dist.distancia3dM()).isEqualByComparingTo("4.50");

        List<HitoCercano3dDto> cercanos = client().get()
                .uri("/api/hitos/cercanos-3d?latitud=10.506180&longitud=-66.914630&altitudMsnm=910&radioMaxM=500")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(cercanos).hasSizeGreaterThanOrEqualTo(3);

        List<CoexistenciaVerticalGrupoDto> grupos = client().get()
                .uri("/api/hitos/coexistencia-vertical")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenVisitante)
                .retrieve()
                .body(new ParameterizedTypeReference<>() {});
        assertThat(grupos).hasSizeGreaterThanOrEqualTo(2);

        // Admin Patrimonial registra y elimina territorio temporal (HU-09)
        JerarquiaTerritorialDto terrCreado = client().post()
                .uri("/api/territorio/jerarquia")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new RegistrarJerarquiaRequest("Distrito Capital", "Libertador", TEMP_PARROQUIA))
                .retrieve()
                .body(JerarquiaTerritorialDto.class);
        assertThat(terrCreado).isNotNull();
        assertThat(terrCreado.nombreParroquia()).isEqualTo(TEMP_PARROQUIA);

        int delTerrStatus = client().delete()
                .uri("/api/territorio/jerarquia?estado=Distrito Capital&municipio=Libertador&parroquia=" + TEMP_PARROQUIA)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(delTerrStatus).isEqualTo(HttpStatus.NO_CONTENT.value());

        // HU-12: Nombre duplicado en misma parroquia debe fallar
        int dupNombre = client().post()
                .uri("/api/hitos")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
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
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new RegistrarHitoRequest(
                        "Distrito Capital", "Libertador", "Catedral", TEMP_HITO,
                        new BigDecimal("10.506555"), new BigDecimal("-66.914555"), new BigDecimal("928.00"),
                        "disponible", false, "Historia de prueba", List.of("historico"), List.of(), List.of()
                ))
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(sinHorarios).isEqualTo(HttpStatus.BAD_REQUEST.value());

        // Admin Patrimonial crea, actualiza y elimina un anclaje AR sobre Plaza Bolivar de Caracas
        AnclajeRaAdminDto arCreado = client().post()
                .uri("/api/hitos/ar")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new AnclajeRaRequest(
                        "Distrito Capital", "Libertador", "Catedral", "Plaza Bolívar de Caracas",
                        TEMP_AR_CODE, new BigDecimal("10.506180"), new BigDecimal("-66.914630"),
                        new BigDecimal("2.00"), new BigDecimal("90.00"), new BigDecimal("5.00"),
                        new BigDecimal("0.00"), new BigDecimal("30.00"), new BigDecimal("1.100")
                ))
                .retrieve()
                .body(AnclajeRaAdminDto.class);
        assertThat(arCreado).isNotNull();
        assertThat(arCreado.codigoRecurso3d()).isEqualTo(TEMP_AR_CODE);

        AnclajeRaAdminDto arEditado = client().put()
                .uri("/api/hitos/ar")
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .contentType(MediaType.APPLICATION_JSON)
                .body(new AnclajeRaRequest(
                        "Distrito Capital", "Libertador", "Catedral", "Plaza Bolívar de Caracas",
                        TEMP_AR_CODE, new BigDecimal("10.506180"), new BigDecimal("-66.914630"),
                        new BigDecimal("2.50"), new BigDecimal("180.00"), new BigDecimal("10.00"),
                        new BigDecimal("0.00"), new BigDecimal("40.00"), new BigDecimal("1.250")
                ))
                .retrieve()
                .body(AnclajeRaAdminDto.class);
        assertThat(arEditado).isNotNull();
        assertThat(arEditado.radioActivacionM()).isEqualByComparingTo("40.00");

        int delArStatus = client().delete()
                .uri("/api/hitos/ar?estado=Distrito Capital&municipio=Libertador&parroquia=Catedral&nombreHito=Plaza Bolívar de Caracas&codigoRecurso3d=" + TEMP_AR_CODE)
                .header(HttpHeaders.AUTHORIZATION, "Bearer " + tokenAdminPat)
                .exchange((req, res) -> res.getStatusCode().value());
        assertThat(delArStatus).isEqualTo(HttpStatus.NO_CONTENT.value());
    }
}
