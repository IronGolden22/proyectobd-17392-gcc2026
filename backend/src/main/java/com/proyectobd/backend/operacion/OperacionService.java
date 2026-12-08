package com.proyectobd.backend.operacion;

import com.proyectobd.backend.operacion.OperacionDtos.*;
import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthPrincipal;
import com.proyectobd.backend.security.AuthorizationService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.CallableStatement;
import java.sql.Date;
import java.sql.Timestamp;
import java.sql.Types;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;

@Service
public class OperacionService {

    private static final DateTimeFormatter TS_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");

    private final JdbcTemplate jdbc;
    private final AuthorizationService auth;

    public OperacionService(JdbcTemplate jdbc, AuthorizationService auth) {
        this.jdbc = jdbc;
        this.auth = auth;
    }

    // ================= CREDENCIALES (HU-32 .. HU-34) =================

    @Transactional(readOnly = true)
    public List<CredencialResumen> listarCredenciales() {
        AuthPrincipal principal = auth.currentPrincipal();
        String selectBase = """
                SELECT c.codigo_verificacion,
                       to_char(c.fecha_hora_programada, 'YYYY-MM-DD HH24:MI') AS fecha_hora_programada,
                       c.monto_abonado,
                       c.cantidad_beneficiarios,
                       c.estado_pase,
                       c.cedula_pasaporte,
                       c.titulo_experiencia,
                       c.fecha_activacion::text AS fecha_activacion
                FROM public.credencial_acceso c
                """;

        return switch (principal.role()) {
            case VISITANTE -> jdbc.query(
                    selectBase + "WHERE c.cedula_pasaporte = ? ORDER BY c.fecha_hora_programada DESC",
                    (rs, rowNum) -> mapCredencial(rs),
                    principal.identificador()
            );
            case GUIA_TURISTICO -> jdbc.query(
                    selectBase + """
                            JOIN public.experiencia_promocional ep
                              ON ep.titulo_experiencia = c.titulo_experiencia
                             AND ep.fecha_activacion = c.fecha_activacion
                            WHERE ep.nro_rtn_guia = ? AND ep.cod_licencia_guia = ?
                            ORDER BY c.fecha_hora_programada DESC
                            """,
                    (rs, rowNum) -> mapCredencial(rs),
                    principal.identificador(),
                    principal.codLicencia() != null ? principal.codLicencia() : ""
            );
            case COMERCIO_ALIADO -> jdbc.query(
                    selectBase + """
                            JOIN public.experiencia_promocional ep
                              ON ep.titulo_experiencia = c.titulo_experiencia
                             AND ep.fecha_activacion = c.fecha_activacion
                            WHERE ep.rif_comercio = ?
                            ORDER BY c.fecha_hora_programada DESC
                            """,
                    (rs, rowNum) -> mapCredencial(rs),
                    principal.identificador()
            );
            case ENTE_PUBLICO, ADMIN_PATRIMONIAL, ADMIN_SISTEMA -> jdbc.query(
                    selectBase + "ORDER BY c.fecha_hora_programada DESC",
                    (rs, rowNum) -> mapCredencial(rs)
            );
            case ANONIMO -> List.of();
        };
    }

    @Transactional(readOnly = true)
    public List<ExperienciaOfertaItem> listarExperienciasDisponibles() {
        auth.currentPrincipal();
        return jdbc.query("""
                SELECT titulo_experiencia,
                       fecha_activacion::text,
                       fecha_vencimiento::text,
                       precio_total,
                       porcentaje_descuento,
                       cupo_max_grupo,
                       rif_comercio,
                       nombre_ruta
                FROM public.experiencia_promocional
                ORDER BY fecha_activacion DESC, titulo_experiencia ASC
                """, (rs, rowNum) -> new ExperienciaOfertaItem(
                rs.getString("titulo_experiencia"),
                rs.getString("fecha_activacion"),
                rs.getString("fecha_vencimiento"),
                rs.getBigDecimal("precio_total"),
                rs.getBigDecimal("porcentaje_descuento"),
                rs.getInt("cupo_max_grupo"),
                rs.getString("rif_comercio"),
                rs.getString("nombre_ruta")
        ));
    }

    @Transactional
    public AdquirirCredencialResponse adquirirCredencial(AdquirirCredencialRequest req) {
        AuthPrincipal principal = auth.requireRoles(ActorRole.VISITANTE, ActorRole.ADMIN_SISTEMA);
        String cedula = principal.isAdminSistema()
                ? req.cedulaPasaporte()
                : principal.identificador();
        if (cedula == null || cedula.isBlank()) {
            throw new IllegalArgumentException("Debes indicar la cédula o pasaporte del visitante.");
        }

        Timestamp fechaProg = parseTimestamp(req.fechaHoraProgramada());
        Date fechaAct = (req.fechaActivacion() != null && !req.fechaActivacion().isBlank())
                ? Date.valueOf(LocalDate.parse(req.fechaActivacion().strip()))
                : null;
        String titulo = (req.tituloExperiencia() != null && !req.tituloExperiencia().isBlank())
                ? req.tituloExperiencia().strip()
                : null;
        String promo = (req.codigoPromocional() != null && !req.codigoPromocional().isBlank())
                ? req.codigoPromocional().strip()
                : null;

        return jdbc.execute(
                connection -> {
                    CallableStatement cs = connection.prepareCall(
                            "CALL public.sp_adquirir_credencial_acceso(?, ?, ?, ?, ?, ?, ?, ?, ?)"
                    );
                    cs.setString(1, cedula.strip());
                    cs.setTimestamp(2, fechaProg);
                    cs.setInt(3, req.cantidadBeneficiarios());
                    cs.setBigDecimal(4, req.montoBaseUnitario());
                    if (titulo != null) cs.setString(5, titulo); else cs.setNull(5, Types.VARCHAR);
                    if (fechaAct != null) cs.setDate(6, fechaAct); else cs.setNull(6, Types.DATE);
                    if (promo != null) cs.setString(7, promo); else cs.setNull(7, Types.VARCHAR);
                    cs.setNull(8, Types.VARCHAR);
                    cs.setNull(9, Types.NUMERIC);
                    cs.registerOutParameter(8, Types.VARCHAR);
                    cs.registerOutParameter(9, Types.NUMERIC);
                    return cs;
                },
                (CallableStatement cs) -> {
                    cs.execute();
                    String codigo = cs.getString(8);
                    BigDecimal abonado = cs.getBigDecimal(9);
                    return new AdquirirCredencialResponse(
                            codigo,
                            abonado != null ? abonado : BigDecimal.ZERO,
                            "Credencial " + codigo + " emitida correctamente."
                    );
                }
        );
    }

    @Transactional
    public CredencialResumen canjearCredencial(String codigoVerificacion) {
        auth.requireRoles(
                ActorRole.GUIA_TURISTICO,
                ActorRole.COMERCIO_ALIADO,
                ActorRole.ENTE_PUBLICO,
                ActorRole.ADMIN_SISTEMA
        );
        String codigo = codigoVerificacion.strip().toUpperCase(Locale.ROOT);
        jdbc.update("CALL public.sp_validar_y_canjear_credencial(?, CURRENT_TIMESTAMP)", codigo);
        List<CredencialResumen> encontradas = jdbc.query("""
                SELECT codigo_verificacion,
                       to_char(fecha_hora_programada, 'YYYY-MM-DD HH24:MI') AS fecha_hora_programada,
                       monto_abonado,
                       cantidad_beneficiarios,
                       estado_pase,
                       cedula_pasaporte,
                       titulo_experiencia,
                       fecha_activacion::text AS fecha_activacion
                FROM public.credencial_acceso
                WHERE codigo_verificacion = ?
                """, (rs, rowNum) -> mapCredencial(rs), codigo);
        if (encontradas.isEmpty()) {
            throw new IllegalArgumentException("No se encontró la credencial después del canje.");
        }
        return encontradas.get(0);
    }

    @Transactional
    public ExpirarCredencialesResponse marcarCredencialesVencidas() {
        auth.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        Integer total = jdbc.execute(
                connection -> {
                    CallableStatement cs = connection.prepareCall(
                            "CALL public.sp_marcar_credenciales_vencidas(CURRENT_TIMESTAMP, ?)"
                    );
                    cs.setInt(1, 0);
                    cs.registerOutParameter(1, Types.INTEGER);
                    return cs;
                },
                (CallableStatement cs) -> {
                    cs.execute();
                    return cs.getInt(1);
                }
        );
        int count = total != null ? total : 0;
        return new ExpirarCredencialesResponse(
                count,
                count == 0
                        ? "No había credenciales emitidas vencidas por actualizar."
                        : "Se marcaron " + count + " credencial(es) como vencidas."
        );
    }

    // ================= EVALUACIONES Y MODERACION (HU-35 .. HU-38) =================

    @Transactional(readOnly = true)
    public EvaluacionesConsultaResponse listarEvaluaciones() {
        auth.currentPrincipal();
        List<EvaluacionResumen> lista = jdbc.query("""
                SELECT codigo_resena,
                       calif_estrellas,
                       indice_seguridad,
                       to_char(fecha_emision, 'YYYY-MM-DD HH24:MI') AS fecha_emision,
                       opinion_detallada,
                       cedula_pasaporte,
                       to_char(fecha_hora_inicio_rec, 'YYYY-MM-DD HH24:MI') AS fecha_hora_inicio_rec,
                       nombre_estado_hito,
                       nombre_municipio_hito,
                       nombre_parroquia_hito,
                       nombre_hito
                FROM public.evaluacion_experiencia
                ORDER BY fecha_emision DESC, codigo_resena DESC
                """, (rs, rowNum) -> {
            String opinion = rs.getString("opinion_detallada");
            boolean oculta = opinion != null && opinion.startsWith("[OCULTO POR MODERACIÓN");
            return new EvaluacionResumen(
                    rs.getString("codigo_resena"),
                    rs.getInt("calif_estrellas"),
                    rs.getInt("indice_seguridad"),
                    rs.getString("fecha_emision"),
                    opinion,
                    rs.getString("cedula_pasaporte"),
                    rs.getString("fecha_hora_inicio_rec"),
                    rs.getString("nombre_estado_hito"),
                    rs.getString("nombre_municipio_hito"),
                    rs.getString("nombre_parroquia_hito"),
                    rs.getString("nombre_hito"),
                    oculta
            );
        });

        BigDecimal promEstrellas = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        BigDecimal promSeguridad = BigDecimal.ZERO.setScale(2, RoundingMode.HALF_UP);
        if (!lista.isEmpty()) {
            double avgE = lista.stream().mapToInt(EvaluacionResumen::califEstrellas).average().orElse(0.0);
            double avgS = lista.stream().mapToInt(EvaluacionResumen::indiceSeguridad).average().orElse(0.0);
            promEstrellas = BigDecimal.valueOf(avgE).setScale(2, RoundingMode.HALF_UP);
            promSeguridad = BigDecimal.valueOf(avgS).setScale(2, RoundingMode.HALF_UP);
        }
        return new EvaluacionesConsultaResponse(lista, promEstrellas, promSeguridad, lista.size());
    }

    @Transactional(readOnly = true)
    public OpcionesEvaluacionResponse listarOpcionesEvaluacion() {
        AuthPrincipal principal = auth.requireRoles(ActorRole.VISITANTE, ActorRole.ADMIN_SISTEMA);
        List<RecorridoOpcion> recorridos = principal.isAdminSistema()
                ? jdbc.query("""
                        SELECT to_char(fecha_hora_inicio, 'YYYY-MM-DD HH24:MI:SS') AS fecha_hora_inicio,
                               nombre_ruta, nombre_estado_origen, nombre_municipio_origen, completado
                        FROM public.recorrido_realizado
                        ORDER BY fecha_hora_inicio DESC
                        LIMIT 30
                        """, (rs, r) -> new RecorridoOpcion(
                        rs.getString("fecha_hora_inicio"),
                        rs.getString("nombre_ruta"),
                        rs.getString("nombre_estado_origen"),
                        rs.getString("nombre_municipio_origen"),
                        rs.getBoolean("completado")
                ))
                : jdbc.query("""
                        SELECT to_char(fecha_hora_inicio, 'YYYY-MM-DD HH24:MI:SS') AS fecha_hora_inicio,
                               nombre_ruta, nombre_estado_origen, nombre_municipio_origen, completado
                        FROM public.recorrido_realizado
                        WHERE cedula_pasaporte = ?
                        ORDER BY fecha_hora_inicio DESC
                        """, (rs, r) -> new RecorridoOpcion(
                        rs.getString("fecha_hora_inicio"),
                        rs.getString("nombre_ruta"),
                        rs.getString("nombre_estado_origen"),
                        rs.getString("nombre_municipio_origen"),
                        rs.getBoolean("completado")
                ), principal.identificador());

        List<HitoOpcion> hitos = jdbc.query("""
                SELECT nombre_estado, nombre_municipio, nombre_parroquia, nombre_hito
                FROM public.hito
                ORDER BY nombre_hito ASC
                """, (rs, r) -> new HitoOpcion(
                rs.getString("nombre_estado"),
                rs.getString("nombre_municipio"),
                rs.getString("nombre_parroquia"),
                rs.getString("nombre_hito")
        ));
        return new OpcionesEvaluacionResponse(recorridos, hitos);
    }

    @Transactional
    public RegistrarEvaluacionResponse registrarEvaluacion(RegistrarEvaluacionRequest req) {
        AuthPrincipal principal = auth.requireRoles(ActorRole.VISITANTE, ActorRole.ADMIN_SISTEMA);
        String cedula = principal.isAdminSistema()
                ? req.cedulaPasaporte()
                : principal.identificador();
        if (cedula == null || cedula.isBlank()) {
            throw new IllegalArgumentException("Debes indicar la cédula o pasaporte del visitante.");
        }
        Timestamp fechaRec = (req.fechaHoraInicioRec() != null && !req.fechaHoraInicioRec().isBlank())
                ? parseTimestamp(req.fechaHoraInicioRec())
                : null;
        boolean tieneHito = req.nombreHito() != null && !req.nombreHito().isBlank();

        return jdbc.execute(
                connection -> {
                    CallableStatement cs = connection.prepareCall(
                            "CALL public.sp_registrar_evaluacion_verificada(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
                    );
                    cs.setString(1, cedula.strip());
                    cs.setInt(2, req.califEstrellas());
                    cs.setInt(3, req.indiceSeguridad());
                    cs.setString(4, req.opinionDetallada().strip());
                    if (fechaRec != null) cs.setTimestamp(5, fechaRec); else cs.setNull(5, Types.TIMESTAMP);
                    if (tieneHito) {
                        cs.setString(6, req.nombreEstadoHito().strip());
                        cs.setString(7, req.nombreMunicipioHito().strip());
                        cs.setString(8, req.nombreParroquiaHito().strip());
                        cs.setString(9, req.nombreHito().strip());
                    } else {
                        cs.setNull(6, Types.VARCHAR);
                        cs.setNull(7, Types.VARCHAR);
                        cs.setNull(8, Types.VARCHAR);
                        cs.setNull(9, Types.VARCHAR);
                    }
                    cs.setNull(10, Types.VARCHAR);
                    cs.registerOutParameter(10, Types.VARCHAR);
                    return cs;
                },
                (CallableStatement cs) -> {
                    cs.execute();
                    String codigo = cs.getString(10);
                    return new RegistrarEvaluacionResponse(
                            codigo,
                            "Evaluación verificada " + codigo + " registrada correctamente."
                    );
                }
        );
    }

    @Transactional
    public void moderarEvaluacion(String codigoResena, ModerarEvaluacionRequest req) {
        auth.requireRoles(ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);
        String motivo = (req.motivo() != null && !req.motivo().isBlank()) ? req.motivo().strip() : null;
        jdbc.update(
                "CALL public.sp_moderar_evaluacion(?, ?, ?)",
                codigoResena.strip().toUpperCase(Locale.ROOT),
                req.accion().strip().toLowerCase(Locale.ROOT),
                motivo
        );
    }

    // ================= REPORTES DE GESTION (HU-39 .. HU-42) =================

    @Transactional(readOnly = true)
    public ReportesGestionResponse obtenerReportesGestion(boolean soloCriticas) {
        auth.requireRoles(ActorRole.ENTE_PUBLICO, ActorRole.ADMIN_PATRIMONIAL, ActorRole.ADMIN_SISTEMA);

        List<ResumenIncidenciaEstado> resInc = jdbc.query(
                "SELECT estado_reporte, total_reportes, reportes_con_validador, reportes_prorrogados " +
                        "FROM public.fn_resumen_incidencias_por_estado()",
                (rs, rowNum) -> new ResumenIncidenciaEstado(
                        rs.getString("estado_reporte"),
                        rs.getLong("total_reportes"),
                        rs.getLong("reportes_con_validador"),
                        rs.getLong("reportes_prorrogados")
                )
        );

        List<ResumenCredencialEstado> resCred = jdbc.query(
                "SELECT estado_pase, total_credenciales, total_beneficiarios, monto_total_recaudado " +
                        "FROM public.fn_resumen_credenciales_por_estado()",
                (rs, rowNum) -> new ResumenCredencialEstado(
                        rs.getString("estado_pase"),
                        rs.getLong("total_credenciales"),
                        rs.getLong("total_beneficiarios"),
                        rs.getBigDecimal("monto_total_recaudado")
                )
        );

        List<IncidenciaCriticaItem> criticas = jdbc.query(
                "SELECT nro_reporte, estado_reporte, nivel_severidad, codigo_via_afectada, nombre_hito_afectado, " +
                        "to_char(fecha_hora_deteccion, 'YYYY-MM-DD HH24:MI') AS fecha_hora_deteccion, " +
                        "to_char(fecha_est_resolucion, 'YYYY-MM-DD HH24:MI') AS fecha_est_resolucion, " +
                        "rif_gub_validador, tiene_prorroga " +
                        "FROM public.fn_incidencias_activas_criticas(?)",
                (rs, rowNum) -> new IncidenciaCriticaItem(
                        rs.getInt("nro_reporte"),
                        rs.getString("estado_reporte"),
                        rs.getString("nivel_severidad"),
                        rs.getString("codigo_via_afectada"),
                        rs.getString("nombre_hito_afectado"),
                        rs.getString("fecha_hora_deteccion"),
                        rs.getString("fecha_est_resolucion"),
                        rs.getString("rif_gub_validador"),
                        rs.getBoolean("tiene_prorroga")
                ),
                soloCriticas
        );

        List<MetricaExperienciaItem> metricas = jdbc.query(
                "SELECT titulo_experiencia, fecha_activacion::text AS fecha_activacion, cupo_max_grupo, " +
                        "pases_emitidos, pases_canjeados, beneficiarios_totales, ingresos_totales, promedio_evaluacion " +
                        "FROM public.fn_metricas_experiencias_credenciales()",
                (rs, rowNum) -> new MetricaExperienciaItem(
                        rs.getString("titulo_experiencia"),
                        rs.getString("fecha_activacion"),
                        rs.getInt("cupo_max_grupo"),
                        rs.getLong("pases_emitidos"),
                        rs.getLong("pases_canjeados"),
                        rs.getLong("beneficiarios_totales"),
                        rs.getBigDecimal("ingresos_totales"),
                        rs.getBigDecimal("promedio_evaluacion")
                )
        );

        return new ReportesGestionResponse(resInc, resCred, criticas, metricas);
    }

    private static CredencialResumen mapCredencial(java.sql.ResultSet rs) throws java.sql.SQLException {
        return new CredencialResumen(
                rs.getString("codigo_verificacion"),
                rs.getString("fecha_hora_programada"),
                rs.getBigDecimal("monto_abonado"),
                rs.getInt("cantidad_beneficiarios"),
                rs.getString("estado_pase"),
                rs.getString("cedula_pasaporte"),
                rs.getString("titulo_experiencia"),
                rs.getString("fecha_activacion")
        );
    }

    private static Timestamp parseTimestamp(String raw) {
        String norm = raw.strip().replace(' ', 'T');
        if (norm.endsWith("Z")) {
            norm = norm.substring(0, norm.length() - 1);
        }
        if (norm.length() == 16) {
            norm = norm + ":00";
        }
        return Timestamp.valueOf(LocalDateTime.parse(norm));
    }
}
