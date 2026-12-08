export interface ApiErrorResponse {
  timestamp: string;
  status: number;
  codigoRegla: string;
  mensaje: string;
  campos: Record<string, string>;
}

export interface ResumenPlataforma {
  totalVisitantes: number;
  totalGuias: number;
  guiasActivos: number;
  totalComercios: number;
  totalEntes: number;
  cuentasPorEstado: Record<string, number>;
  totalEstados: number;
  totalMunicipios: number;
  totalParroquias: number;
  totalHitos: number;
  hitosPorEstadoOperativo: Record<string, number>;
  gruposCoexistenciaVertical3d: number;
}

export interface ResumenPatrimonial {
  totalEstados: number;
  totalMunicipios: number;
  totalParroquias: number;
  totalHitos: number;
  totalAnclajesRa: number;
  gruposCoexistenciaVertical3d: number;
}

export interface LoginRequest {
  identificador: string;
  contrasena: string;
  codLicencia?: string | null;
}

export interface AuthResponse {
  tipoActor: string | null;
  identificador: string;
  codLicencia: string | null;
  nombreMostrar: string | null;
  estadoCuenta: string | null;
  autenticado: boolean;
  mensaje: string;
  token?: string | null;
}

export interface VisitanteRegistroRequest {
  cedulaPasaporte: string;
  contrasena: string;
  nombres: string;
  apellidos: string;
  paisOrigen: string;
  idiomaNativo: string;
  telefonoEmergencia: string;
  grupoSanguineo: string;
  correoContacto?: string | null;
  telefonoContacto?: string | null;
  accesibilidades: string[];
}

export interface VisitanteActualizacionRequest {
  correoContacto?: string | null;
  telefonoContacto?: string | null;
  telefonoEmergencia?: string | null;
  idiomaNativo?: string | null;
  grupoSanguineo?: string | null;
  nuevaContrasena?: string | null;
  accesibilidades?: string[] | null;
}

export interface VisitantePerfil {
  cedulaPasaporte: string;
  nombres: string;
  apellidos: string;
  paisOrigen: string;
  idiomaNativo: string;
  telefonoEmergencia: string;
  grupoSanguineo: string;
  correoContacto: string | null;
  telefonoContacto: string | null;
  estadoCuenta: string;
  requerimientosAcc: string[];
}

export interface RutaAsignada {
  estadoOrigen: string;
  municipioOrigen: string;
  nombreRuta: string;
}

export interface RutaCatalogo {
  estadoOrigen: string;
  municipioOrigen: string;
  nombreRuta: string;
  duracionEstimada: number;
  mejorHoraInicio: string;
  nivelDificultad: string;
  categoriaTematica: string;
}

export interface GuiaRegistroRequest {
  nroRtn: string;
  codLicencia: string;
  contrasena: string;
  nombres: string;
  apellidos: string;
  acreditacionOficial: string;
  anosTrayectoria: number;
  tarifaHoraria: number;
  nombreEstadoZona: string;
  nombreMunicipioZona: string;
  especialidades: string[];
  idiomas: string[];
  estadoRutaInicial: string;
  municipioRutaInicial: string;
  nombreRutaInicial: string;
  correoContacto?: string | null;
  telefonoContacto?: string | null;
  telefonoEmergencia?: string | null;
}

export interface GuiaParametrizacionRequest {
  nombreEstadoZona: string;
  nombreMunicipioZona: string;
  idiomas: string[];
  especialidades?: string[] | null;
}

export interface Guia {
  nroRtn: string;
  codLicencia: string;
  nombres: string;
  apellidos: string;
  acreditacionOficial: string;
  anosTrayectoria: number;
  tarifaHoraria: number;
  nombreEstadoZona: string;
  nombreMunicipioZona: string;
  correoContacto: string | null;
  telefonoContacto: string | null;
  telefonoEmergencia: string | null;
  estadoCuenta: string;
  idiomasDominados: string[];
  especialidades: string[];
  cantidadRutas: number;
  rutasAsignadas: RutaAsignada[];
}

export interface ComercioRegistroRequest {
  rif: string;
  contrasena: string;
  razonSocial: string;
  categoriaComercial: string;
  aforoMax: number;
  permisoSanitario: string;
  cuentaBancaria: string;
  horarioComercial: string;
  correoContacto?: string | null;
  telefonoContacto?: string | null;
  telefonoEmergencia?: string | null;
}

export interface Comercio {
  rif: string;
  razonSocial: string;
  categoriaComercial: string;
  aforoMax: number;
  permisoSanitario: string;
  cuentaBancaria: string;
  horarioComercial: string;
  correoContacto: string | null;
  telefonoContacto: string | null;
  telefonoEmergencia: string | null;
  estadoCuenta: string;
  cantidadExperiencias: number;
}

export interface EnteRegistroRequest {
  rifGubernamental: string;
  contrasena: string;
  denominacionOficial: string;
  nivelCompetencia: 'nacional' | 'estadal' | 'municipal';
  funcionarioEnlace: string;
  decretoAdscripcion: string;
  correoContacto?: string | null;
  telefonoContacto?: string | null;
  telefonoEmergencia?: string | null;
}

export interface EntePublico {
  rifGubernamental: string;
  denominacionOficial: string;
  nivelCompetencia: string;
  funcionarioEnlace: string;
  decretoAdscripcion: string;
  correoContacto: string | null;
  telefonoContacto: string | null;
  telefonoEmergencia: string | null;
  estadoCuenta: string;
}

export interface CuentaResumen {
  tipoActor: string;
  identificador: string;
  codLicencia: string | null;
  nombreMostrar: string;
  detalleSecundario: string;
  correoContacto: string | null;
  telefonoContacto: string | null;
  telefonoEmergencia: string | null;
  estadoCuenta: string;
}

export interface CambiarEstadoCuentaRequest {
  tipoActor: string;
  identificador: string;
  nuevoEstado: 'activa' | 'suspendida' | 'bloqueada';
  codLicencia?: string | null;
  motivo?: string | null;
}

export interface ActualizarContactoRequest {
  tipoActor: string;
  identificador: string;
  codLicencia?: string | null;
  correoContacto?: string | null;
  telefonoContacto?: string | null;
  telefonoEmergencia?: string | null;
  nuevaContrasena?: string | null;
}

export interface JerarquiaTerritorial {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  totalHitos: number;
  hitosDisponibles: number;
}

export interface RegistrarJerarquiaRequest {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
}

export interface HitoCatalogo {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  latitud: number;
  longitud: number;
  altitudMsnm: number;
  estadoOperativo: string;
  libreAcceso: boolean;
  categorias: string[];
}

export interface AnclajeRa {
  codigoRecurso3d: string;
  latitudRa: number;
  longitudRa: number;
  altitudSuelo: number;
  azimut: number;
  inclinacion: number;
  rotacion: number;
  radioActivacionM: number;
  escalaVisual: number;
}

export interface ParadaCercana {
  codigoTerminal: string;
  nombreDescriptivo: string;
  modalidadTransp: string;
  distanciaMetros: number;
  estadoDisponib: string;
}

export interface HitoFichaIntegral {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  latitud: number;
  longitud: number;
  altitudMsnm: number;
  estadoOperativo: string;
  libreAcceso: boolean;
  historia: string;
  categorias: string[];
  horariosVisita: string[];
  cronogramaEventos: string[];
  cantidadAnclajesRa: number;
  rutasAsociadas: string[];
  anclajesRa: AnclajeRa[];
  paradasCercanas: ParadaCercana[];
}

export interface RegistrarHitoRequest {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  latitud: number;
  longitud: number;
  altitudMsnm: number;
  estadoOperativo: string;
  libreAcceso: boolean;
  historia: string;
  categorias: string[];
  horarios: string[];
  cronogramaEventos: string[];
}

export interface ActualizarEstadoHitoRequest {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  nuevoEstado: string;
  nuevoEvento?: string | null;
  nuevosHorarios?: string[] | null;
}

export interface Distancia3d {
  lat1: number;
  lon1: number;
  alt1: number;
  lat2: number;
  lon2: number;
  alt2: number;
  distanciaHorizontal2dM: number;
  desnivelVerticalM: number;
  distancia3dM: number;
}

export interface HitoCercano3d {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  latitud: number;
  longitud: number;
  altitudMsnm: number;
  estadoOperativo: string;
  diferenciaAltM: number;
  distancia3dM: number;
}

export interface HitoVerticalItem {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  altitudMsnm: number;
  estadoOperativo: string;
  libreAcceso: boolean;
}

export interface CoexistenciaVerticalGrupo {
  latitud: number;
  longitud: number;
  altitudMinMsnm: number;
  altitudMaxMsnm: number;
  desnivelTotalM: number;
  hitos: HitoVerticalItem[];
}

export interface ValidacionUnicidadHito {
  nombreDuplicadoEnParroquia: boolean;
  coordenada3dExactaDuplicada: boolean;
  comparteCoordenadaHorizontalConOtraAltitud: boolean;
  hitosMismaCoordenadaHorizontal: string[];
  mensaje: string;
}

export interface AnclajeRaAdmin {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  codigoRecurso3d: string;
  latitudRa: number;
  longitudRa: number;
  altitudSuelo: number;
  azimut: number;
  inclinacion: number;
  rotacion: number;
  radioActivacionM: number;
  escalaVisual: number;
}

export interface AnclajeRaRequest {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
  codigoRecurso3d: string;
  latitudRa: number;
  longitudRa: number;
  altitudSuelo: number;
  azimut: number;
  inclinacion: number;
  rotacion: number;
  radioActivacionM: number;
  escalaVisual: number;
}

// Operación (HU-32 .. HU-42)
export interface CredencialResumen {
  codigoVerificacion: string;
  fechaHoraProgramada: string;
  montoAbonado: number;
  cantidadBeneficiarios: number;
  estadoPase: string;
  cedulaPasaporte: string;
  tituloExperiencia: string | null;
  fechaActivacion: string | null;
}

export interface ExperienciaOfertaItem {
  tituloExperiencia: string;
  fechaActivacion: string;
  fechaVencimiento: string;
  precioTotal: number;
  porcentajeDescuento: number;
  cupoMaxGrupo: number;
  rifComercio: string;
  nombreRuta: string;
}

export interface AdquirirCredencialRequest {
  cedulaPasaporte?: string | null;
  fechaHoraProgramada: string;
  cantidadBeneficiarios: number;
  montoBaseUnitario: number;
  tituloExperiencia?: string | null;
  fechaActivacion?: string | null;
  codigoPromocional?: string | null;
}

export interface AdquirirCredencialResponse {
  codigoVerificacion: string;
  montoAbonado: number;
  mensaje: string;
}

export interface ExpirarCredencialesResponse {
  totalVencidas: number;
  mensaje: string;
}

export interface EvaluacionResumen {
  codigoResena: string;
  califEstrellas: number;
  indiceSeguridad: number;
  fechaEmision: string;
  opinionDetallada: string;
  cedulaPasaporte: string;
  fechaHoraInicioRec: string | null;
  nombreEstadoHito: string | null;
  nombreMunicipioHito: string | null;
  nombreParroquiaHito: string | null;
  nombreHito: string | null;
  ocultaPorModeracion: boolean;
}

export interface RecorridoOpcion {
  fechaHoraInicio: string;
  nombreRuta: string;
  nombreEstadoOrigen: string;
  nombreMunicipioOrigen: string;
  completado: boolean;
}

export interface HitoOpcion {
  nombreEstado: string;
  nombreMunicipio: string;
  nombreParroquia: string;
  nombreHito: string;
}

export interface OpcionesEvaluacionResponse {
  recorridos: RecorridoOpcion[];
  hitos: HitoOpcion[];
}

export interface EvaluacionesConsultaResponse {
  evaluaciones: EvaluacionResumen[];
  promedioEstrellas: number;
  promedioSeguridad: number;
  totalEvaluaciones: number;
}

export interface RegistrarEvaluacionRequest {
  cedulaPasaporte?: string | null;
  califEstrellas: number;
  indiceSeguridad: number;
  opinionDetallada: string;
  fechaHoraInicioRec?: string | null;
  nombreEstadoHito?: string | null;
  nombreMunicipioHito?: string | null;
  nombreParroquiaHito?: string | null;
  nombreHito?: string | null;
}

export interface RegistrarEvaluacionResponse {
  codigoResena: string;
  mensaje: string;
}

export interface ModerarEvaluacionRequest {
  accion: 'ocultar' | 'restaurar' | 'eliminar';
  motivo?: string | null;
}

export interface ResumenIncidenciaEstado {
  estadoReporte: string;
  totalReportes: number;
  reportesConValidador: number;
  reportesProrrogados: number;
}

export interface ResumenCredencialEstado {
  estadoPase: string;
  totalCredenciales: number;
  totalBeneficiarios: number;
  montoTotalRecaudado: number;
}

export interface IncidenciaCriticaItem {
  nroReporte: number;
  estadoReporte: string;
  nivelSeveridad: string;
  codigoViaAfectada: string | null;
  nombreHitoAfectado: string | null;
  fechaHoraDeteccion: string;
  fechaEstResolucion: string;
  rifGubValidador: string | null;
  tieneProrroga: boolean;
}

export interface MetricaExperienciaItem {
  tituloExperiencia: string;
  fechaActivacion: string;
  cupoMaxGrupo: number;
  pasesEmitidos: number;
  pasesCanjeados: number;
  beneficiariosTotales: number;
  ingresosTotales: number;
  promedioEvaluacion: number;
}

export interface ReportesGestionResponse {
  resumenIncidencias: ResumenIncidenciaEstado[];
  resumenCredenciales: ResumenCredencialEstado[];
  incidenciasActivasCriticas: IncidenciaCriticaItem[];
  metricasExperiencias: MetricaExperienciaItem[];
}

export function extraerMensajeError(err: unknown): string {
  if (typeof err === 'object' && err !== null && 'error' in err) {
    const inner = (err as { error?: unknown }).error;
    if (typeof inner === 'object' && inner !== null && 'mensaje' in inner) {
      const msg = (inner as { mensaje?: unknown }).mensaje;
      if (typeof msg === 'string' && msg.trim().length > 0) {
        return msg;
      }
    }
    if (typeof inner === 'string' && inner.trim().length > 0) {
      return inner;
    }
  }
  if (err instanceof Error && err.message) {
    return err.message;
  }
  return 'Ocurrió un error al comunicarse con el servidor.';
}
