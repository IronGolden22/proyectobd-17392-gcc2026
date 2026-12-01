package com.proyectobd.backend.usuarios;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.List;

/**
 * DTOs de solicitud y respuesta para actores de HU-01 a HU-08.
 */
public final class UsuarioDtos {

    private UsuarioDtos() {
    }

    public record VisitanteRegistroRequest(
            @NotBlank(message = "La cedula o pasaporte es obligatorio.")
            String cedulaPasaporte,
            @NotBlank(message = "La contraseña es obligatoria.")
            @Size(min = 8, message = "La contraseña debe tener al menos 8 caracteres.")
            String contrasena,
            @NotBlank(message = "Los nombres son obligatorios.")
            String nombres,
            @NotBlank(message = "Los apellidos son obligatorios.")
            String apellidos,
            @NotBlank(message = "El pais de origen es obligatorio.")
            String paisOrigen,
            @NotBlank(message = "El idioma nativo es obligatorio.")
            String idiomaNativo,
            @NotBlank(message = "El telefono de emergencia es obligatorio.")
            String telefonoEmergencia,
            @NotBlank(message = "El grupo sanguineo es obligatorio.")
            @Pattern(regexp = "^(O\\+|O-|A\\+|A-|B\\+|B-|AB\\+|AB-)$", message = "Grupo sanguineo invalido.")
            String grupoSanguineo,
            @Email(message = "Formato de correo de contacto invalido.")
            String correoContacto,
            String telefonoContacto,
            List<String> accesibilidades
    ) {
    }

    public record VisitanteActualizacionRequest(
            @Email(message = "Formato de correo de contacto invalido.")
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia,
            String idiomaNativo,
            @Pattern(regexp = "^(O\\+|O-|A\\+|A-|B\\+|B-|AB\\+|AB-)$", message = "Grupo sanguineo invalido.")
            String grupoSanguineo,
            @Size(min = 8, message = "La nueva contraseña debe tener al menos 8 caracteres.")
            String nuevaContrasena,
            List<String> accesibilidades
    ) {
    }

    public record AccesibilidadRequest(
            @NotNull(message = "Debe enviar la lista de requerimientos de accesibilidad (puede ser vacia).")
            List<String> accesibilidades
    ) {
    }

    public record VisitantePerfilDto(
            String cedulaPasaporte,
            String nombres,
            String apellidos,
            String paisOrigen,
            String idiomaNativo,
            String telefonoEmergencia,
            String grupoSanguineo,
            String correoContacto,
            String telefonoContacto,
            String estadoCuenta,
            List<String> requerimientosAcc
    ) {
    }

    public record GuiaRegistroRequest(
            @NotBlank(message = "El Nro. RTN es obligatorio.")
            String nroRtn,
            @NotBlank(message = "El codigo de licencia es obligatorio.")
            String codLicencia,
            @NotBlank(message = "La contraseña es obligatoria.")
            @Size(min = 8, message = "La contraseña debe tener al menos 8 caracteres.")
            String contrasena,
            @NotBlank(message = "Los nombres son obligatorios.")
            String nombres,
            @NotBlank(message = "Los apellidos son obligatorios.")
            String apellidos,
            @NotBlank(message = "La acreditacion oficial es obligatoria.")
            String acreditacionOficial,
            @NotNull(message = "Los años de trayectoria son obligatorios.")
            @PositiveOrZero(message = "Los años de trayectoria no pueden ser negativos.")
            Integer anosTrayectoria,
            @NotNull(message = "La tarifa horaria es obligatoria.")
            @PositiveOrZero(message = "La tarifa horaria no puede ser negativa.")
            BigDecimal tarifaHoraria,
            @NotBlank(message = "El estado de la zona asignada es obligatorio.")
            String nombreEstadoZona,
            @NotBlank(message = "El municipio de la zona asignada es obligatorio.")
            String nombreMunicipioZona,
            @NotEmpty(message = "Debe indicar al menos una especialidad.")
            List<String> especialidades,
            @NotEmpty(message = "Debe indicar al menos un idioma dominado.")
            List<String> idiomas,
            @NotBlank(message = "El estado origen de la ruta inicial es obligatorio (RM-13).")
            String estadoRutaInicial,
            @NotBlank(message = "El municipio origen de la ruta inicial es obligatorio (RM-13).")
            String municipioRutaInicial,
            @NotBlank(message = "El nombre de la ruta inicial es obligatorio (RM-13).")
            String nombreRutaInicial,
            @Email(message = "Formato de correo invalido.")
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia
    ) {
    }

    public record GuiaParametrizacionRequest(
            @NotBlank(message = "El estado de zona geografica es obligatorio.")
            String nombreEstadoZona,
            @NotBlank(message = "El municipio de zona geografica es obligatorio.")
            String nombreMunicipioZona,
            @NotNull(message = "Debe suministrar la lista de idiomas dominados.")
            List<String> idiomas,
            List<String> especialidades
    ) {
    }

    public record GuiaRutaRequest(
            @NotBlank(message = "El estado de origen de la ruta es obligatorio.")
            String estadoOrigen,
            @NotBlank(message = "El municipio de origen de la ruta es obligatorio.")
            String municipioOrigen,
            @NotBlank(message = "El nombre de la ruta es obligatorio.")
            String nombreRuta
    ) {
    }

    public record RutaAsignadaDto(
            String estadoOrigen,
            String municipioOrigen,
            String nombreRuta
    ) {
    }

    public record RutaCatalogoDto(
            String estadoOrigen,
            String municipioOrigen,
            String nombreRuta,
            BigDecimal duracionEstimada,
            String mejorHoraInicio,
            String nivelDificultad,
            String categoriaTematica
    ) {
    }

    public record GuiaDto(
            String nroRtn,
            String codLicencia,
            String nombres,
            String apellidos,
            String acreditacionOficial,
            int anosTrayectoria,
            BigDecimal tarifaHoraria,
            String nombreEstadoZona,
            String nombreMunicipioZona,
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia,
            String estadoCuenta,
            List<String> idiomasDominados,
            List<String> especialidades,
            long cantidadRutas,
            List<RutaAsignadaDto> rutasAsignadas
    ) {
    }

    public record ComercioRegistroRequest(
            @NotBlank(message = "El RIF es obligatorio.")
            @Pattern(regexp = "^[JVEGPjvegp]-[0-9]{8}-[0-9]$", message = "Formato de RIF invalido (ej. J-40123456-7).")
            String rif,
            @NotBlank(message = "La contraseña es obligatoria.")
            @Size(min = 8, message = "La contraseña debe tener al menos 8 caracteres.")
            String contrasena,
            @NotBlank(message = "La razon social es obligatoria.")
            String razonSocial,
            @NotBlank(message = "La categoria comercial es obligatoria.")
            String categoriaComercial,
            @NotNull(message = "El aforo maximo es obligatorio.")
            @Positive(message = "El aforo maximo debe ser mayor que cero.")
            Integer aforoMax,
            @NotBlank(message = "El permiso sanitario es obligatorio.")
            String permisoSanitario,
            @NotBlank(message = "La cuenta bancaria es obligatoria.")
            String cuentaBancaria,
            @NotBlank(message = "El horario comercial es obligatorio.")
            String horarioComercial,
            @Email(message = "Formato de correo invalido.")
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia
    ) {
    }

    public record ComercioDto(
            String rif,
            String razonSocial,
            String categoriaComercial,
            int aforoMax,
            String permisoSanitario,
            String cuentaBancaria,
            String horarioComercial,
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia,
            String estadoCuenta,
            int cantidadExperiencias
    ) {
    }

    public record EnteRegistroRequest(
            @NotBlank(message = "El RIF gubernamental es obligatorio.")
            @Pattern(regexp = "^[Gg]-[0-9]{8}-[0-9]$", message = "Formato de RIF gubernamental invalido (ej. G-20001234-5).")
            String rifGubernamental,
            @NotBlank(message = "La contraseña es obligatoria.")
            @Size(min = 8, message = "La contraseña debe tener al menos 8 caracteres.")
            String contrasena,
            @NotBlank(message = "La denominacion oficial es obligatoria.")
            String denominacionOficial,
            @NotBlank(message = "El nivel de competencia es obligatorio.")
            @Pattern(regexp = "^(?i)(nacional|estadal|municipal)$", message = "Nivel permitido: nacional, estadal o municipal.")
            String nivelCompetencia,
            @NotBlank(message = "El funcionario enlace es obligatorio.")
            String funcionarioEnlace,
            @NotBlank(message = "El decreto de adscripcion es obligatorio.")
            String decretoAdscripcion,
            @Email(message = "Formato de correo invalido.")
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia
    ) {
    }

    public record EntePublicoDto(
            String rifGubernamental,
            String denominacionOficial,
            String nivelCompetencia,
            String funcionarioEnlace,
            String decretoAdscripcion,
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia,
            String estadoCuenta
    ) {
    }

    public record CuentaResumenDto(
            String tipoActor,
            String identificador,
            String codLicencia,
            String nombreMostrar,
            String detalleSecundario,
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia,
            String estadoCuenta
    ) {
    }

    public record CambiarEstadoCuentaRequest(
            @NotBlank(message = "El tipo de actor es obligatorio.")
            String tipoActor,
            @NotBlank(message = "El identificador es obligatorio.")
            String identificador,
            @NotBlank(message = "El nuevo estado es obligatorio.")
            @Pattern(regexp = "^(?i)(activa|suspendida|bloqueada)$", message = "Estado permitido: activa, suspendida o bloqueada.")
            String nuevoEstado,
            String codLicencia,
            String motivo
    ) {
    }

    public record ActualizarContactoRequest(
            @NotBlank(message = "El tipo de actor es obligatorio.")
            String tipoActor,
            @NotBlank(message = "El identificador es obligatorio.")
            String identificador,
            String codLicencia,
            @Email(message = "Formato de correo invalido.")
            String correoContacto,
            String telefonoContacto,
            String telefonoEmergencia,
            @Size(min = 8, message = "La nueva contraseña debe tener al menos 8 caracteres.")
            String nuevaContrasena
    ) {
    }
}
