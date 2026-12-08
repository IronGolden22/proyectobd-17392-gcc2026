package com.proyectobd.backend.operacion;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;
import java.util.List;

public final class OperacionDtos {

    private OperacionDtos() {}

    // ================= CREDENCIALES (HU-32 .. HU-34) =================
    public record CredencialResumen(
            String codigoVerificacion,
            String fechaHoraProgramada,
            BigDecimal montoAbonado,
            int cantidadBeneficiarios,
            String estadoPase,
            String cedulaPasaporte,
            String tituloExperiencia,
            String fechaActivacion
    ) {}

    public record ExperienciaOfertaItem(
            String tituloExperiencia,
            String fechaActivacion,
            String fechaVencimiento,
            BigDecimal precioTotal,
            BigDecimal porcentajeDescuento,
            int cupoMaxGrupo,
            String rifComercio,
            String nombreRuta
    ) {}

    public record AdquirirCredencialRequest(
            String cedulaPasaporte,
            @NotBlank String fechaHoraProgramada,
            @NotNull @Min(1) Integer cantidadBeneficiarios,
            @NotNull @Min(0) BigDecimal montoBaseUnitario,
            String tituloExperiencia,
            String fechaActivacion,
            String codigoPromocional
    ) {}

    public record AdquirirCredencialResponse(
            String codigoVerificacion,
            BigDecimal montoAbonado,
            String mensaje
    ) {}

    public record ExpirarCredencialesResponse(
            int totalVencidas,
            String mensaje
    ) {}

    // ================= EVALUACIONES Y MODERACION (HU-35 .. HU-38) =================
    public record EvaluacionResumen(
            String codigoResena,
            int califEstrellas,
            int indiceSeguridad,
            String fechaEmision,
            String opinionDetallada,
            String cedulaPasaporte,
            String fechaHoraInicioRec,
            String nombreEstadoHito,
            String nombreMunicipioHito,
            String nombreParroquiaHito,
            String nombreHito,
            boolean ocultaPorModeracion
    ) {}

    public record RecorridoOpcion(
            String fechaHoraInicio,
            String nombreRuta,
            String nombreEstadoOrigen,
            String nombreMunicipioOrigen,
            boolean completado
    ) {}

    public record HitoOpcion(
            String nombreEstado,
            String nombreMunicipio,
            String nombreParroquia,
            String nombreHito
    ) {}

    public record OpcionesEvaluacionResponse(
            List<RecorridoOpcion> recorridos,
            List<HitoOpcion> hitos
    ) {}

    public record EvaluacionesConsultaResponse(
            List<EvaluacionResumen> evaluaciones,
            BigDecimal promedioEstrellas,
            BigDecimal promedioSeguridad,
            int totalEvaluaciones
    ) {}

    public record RegistrarEvaluacionRequest(
            String cedulaPasaporte,
            @NotNull @Min(1) @Max(5) Integer califEstrellas,
            @NotNull @Min(1) @Max(5) Integer indiceSeguridad,
            @NotBlank String opinionDetallada,
            String fechaHoraInicioRec,
            String nombreEstadoHito,
            String nombreMunicipioHito,
            String nombreParroquiaHito,
            String nombreHito
    ) {}

    public record RegistrarEvaluacionResponse(
            String codigoResena,
            String mensaje
    ) {}

    public record ModerarEvaluacionRequest(
            @NotBlank String accion,
            String motivo
    ) {}

    // ================= REPORTES DE GESTION (HU-39 .. HU-42) =================
    public record ResumenIncidenciaEstado(
            String estadoReporte,
            long totalReportes,
            long reportesConValidador,
            long reportesProrrogados
    ) {}

    public record ResumenCredencialEstado(
            String estadoPase,
            long totalCredenciales,
            long totalBeneficiarios,
            BigDecimal montoTotalRecaudado
    ) {}

    public record IncidenciaCriticaItem(
            int nroReporte,
            String estadoReporte,
            String nivelSeveridad,
            String codigoViaAfectada,
            String nombreHitoAfectado,
            String fechaHoraDeteccion,
            String fechaEstResolucion,
            String rifGubValidador,
            boolean tieneProrroga
    ) {}

    public record MetricaExperienciaItem(
            String tituloExperiencia,
            String fechaActivacion,
            int cupoMaxGrupo,
            long pasesEmitidos,
            long pasesCanjeados,
            long beneficiariosTotales,
            BigDecimal ingresosTotales,
            BigDecimal promedioEvaluacion
    ) {}

    public record ReportesGestionResponse(
            List<ResumenIncidenciaEstado> resumenIncidencias,
            List<ResumenCredencialEstado> resumenCredenciales,
            List<IncidenciaCriticaItem> incidenciasActivasCriticas,
            List<MetricaExperienciaItem> metricasExperiencias
    ) {}
}
