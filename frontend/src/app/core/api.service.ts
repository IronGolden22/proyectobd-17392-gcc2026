import { HttpClient, HttpParams } from '@angular/common/http';
import { Injectable, inject } from '@angular/core';
import { Observable } from 'rxjs';
import {
  ActualizarContactoRequest,
  ActualizarEstadoHitoRequest,
  AdquirirCredencialRequest,
  AdquirirCredencialResponse,
  AnclajeRaAdmin,
  AnclajeRaRequest,
  AuthResponse,
  CambiarEstadoCuentaRequest,
  CoexistenciaVerticalGrupo,
  Comercio,
  ComercioRegistroRequest,
  CredencialResumen,
  CuentaResumen,
  Distancia3d,
  EntePublico,
  EnteRegistroRequest,
  EvaluacionesConsultaResponse,
  ExperienciaOfertaItem,
  ExpirarCredencialesResponse,
  Guia,
  GuiaParametrizacionRequest,
  GuiaRegistroRequest,
  HitoCatalogo,
  HitoCercano3d,
  HitoFichaIntegral,
  JerarquiaTerritorial,
  LoginRequest,
  ModerarEvaluacionRequest,
  OpcionesEvaluacionResponse,
  RegistrarEvaluacionRequest,
  RegistrarEvaluacionResponse,
  RegistrarHitoRequest,
  RegistrarJerarquiaRequest,
  ReportesGestionResponse,
  ResumenPatrimonial,
  ResumenPlataforma,
  RutaAsignada,
  RutaCatalogo,
  ValidacionUnicidadHito,
  VisitanteActualizacionRequest,
  VisitantePerfil,
  VisitanteRegistroRequest,
} from './models';

const API_BASE = 'http://localhost:8080/api';

@Injectable({ providedIn: 'root' })
export class ApiService {
  private readonly http = inject(HttpClient);

  obtenerResumen(): Observable<ResumenPlataforma> {
    return this.http.get<ResumenPlataforma>(`${API_BASE}/resumen`);
  }

  obtenerResumenPatrimonial(): Observable<ResumenPatrimonial> {
    return this.http.get<ResumenPatrimonial>(`${API_BASE}/resumen/patrimonial`);
  }

  login(req: LoginRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${API_BASE}/auth/login`, req);
  }

  // HU-01 / HU-02 / HU-08 Visitantes
  listarVisitantes(): Observable<VisitantePerfil[]> {
    return this.http.get<VisitantePerfil[]>(`${API_BASE}/visitantes`);
  }

  obtenerPerfilVisitante(cedula: string): Observable<VisitantePerfil> {
    return this.http.get<VisitantePerfil>(`${API_BASE}/visitantes/${encodeURIComponent(cedula)}`);
  }

  registrarVisitante(req: VisitanteRegistroRequest): Observable<VisitantePerfil> {
    return this.http.post<VisitantePerfil>(`${API_BASE}/visitantes`, req);
  }

  actualizarPerfilVisitante(
    cedula: string,
    req: VisitanteActualizacionRequest,
  ): Observable<VisitantePerfil> {
    return this.http.put<VisitantePerfil>(
      `${API_BASE}/visitantes/${encodeURIComponent(cedula)}`,
      req,
    );
  }

  actualizarAccesibilidadVisitante(
    cedula: string,
    accesibilidades: string[],
  ): Observable<VisitantePerfil> {
    return this.http.put<VisitantePerfil>(
      `${API_BASE}/visitantes/${encodeURIComponent(cedula)}/accesibilidad`,
      {
        accesibilidades,
      },
    );
  }

  // HU-03 / HU-04 Guias
  buscarGuias(filtros: {
    idioma?: string;
    estadoZona?: string;
    municipioZona?: string;
    especialidad?: string;
    incluirInactivos?: boolean;
  }): Observable<Guia[]> {
    let params = new HttpParams();
    if (filtros.idioma) params = params.set('idioma', filtros.idioma);
    if (filtros.estadoZona) params = params.set('estadoZona', filtros.estadoZona);
    if (filtros.municipioZona) params = params.set('municipioZona', filtros.municipioZona);
    if (filtros.especialidad) params = params.set('especialidad', filtros.especialidad);
    if (filtros.incluirInactivos) params = params.set('incluirInactivos', 'true');
    return this.http.get<Guia[]>(`${API_BASE}/guias`, { params });
  }

  listarRutasCatalogo(): Observable<RutaCatalogo[]> {
    return this.http.get<RutaCatalogo[]>(`${API_BASE}/guias/rutas-catalogo`);
  }

  obtenerGuia(nroRtn: string, codLicencia: string): Observable<Guia> {
    return this.http.get<Guia>(
      `${API_BASE}/guias/${encodeURIComponent(nroRtn)}/${encodeURIComponent(codLicencia)}`,
    );
  }

  registrarGuia(req: GuiaRegistroRequest): Observable<Guia> {
    return this.http.post<Guia>(`${API_BASE}/guias`, req);
  }

  parametrizarGuia(
    nroRtn: string,
    codLicencia: string,
    req: GuiaParametrizacionRequest,
  ): Observable<Guia> {
    return this.http.put<Guia>(
      `${API_BASE}/guias/${encodeURIComponent(nroRtn)}/${encodeURIComponent(codLicencia)}/parametrizacion`,
      req,
    );
  }

  asignarRutaGuia(nroRtn: string, codLicencia: string, ruta: RutaAsignada): Observable<Guia> {
    return this.http.post<Guia>(
      `${API_BASE}/guias/${encodeURIComponent(nroRtn)}/${encodeURIComponent(codLicencia)}/rutas`,
      ruta,
    );
  }

  removerRutaGuia(nroRtn: string, codLicencia: string, ruta: RutaAsignada): Observable<Guia> {
    const params = new HttpParams()
      .set('estadoOrigen', ruta.estadoOrigen)
      .set('municipioOrigen', ruta.municipioOrigen)
      .set('nombreRuta', ruta.nombreRuta);
    return this.http.delete<Guia>(
      `${API_BASE}/guias/${encodeURIComponent(nroRtn)}/${encodeURIComponent(codLicencia)}/rutas`,
      { params },
    );
  }

  // HU-05 Comercios
  listarComercios(categoria?: string, q?: string): Observable<Comercio[]> {
    let params = new HttpParams();
    if (categoria) params = params.set('categoria', categoria);
    if (q) params = params.set('q', q);
    return this.http.get<Comercio[]>(`${API_BASE}/comercios`, { params });
  }

  obtenerComercio(rif: string): Observable<Comercio> {
    return this.http.get<Comercio>(`${API_BASE}/comercios/${encodeURIComponent(rif)}`);
  }

  registrarComercio(req: ComercioRegistroRequest): Observable<Comercio> {
    return this.http.post<Comercio>(`${API_BASE}/comercios`, req);
  }

  // HU-06 Entes Publicos
  listarEntes(nivelCompetencia?: string, q?: string): Observable<EntePublico[]> {
    let params = new HttpParams();
    if (nivelCompetencia) params = params.set('nivelCompetencia', nivelCompetencia);
    if (q) params = params.set('q', q);
    return this.http.get<EntePublico[]>(`${API_BASE}/entes`, { params });
  }

  obtenerEnte(rifGubernamental: string): Observable<EntePublico> {
    return this.http.get<EntePublico>(
      `${API_BASE}/entes/${encodeURIComponent(rifGubernamental)}`,
    );
  }

  registrarEnte(req: EnteRegistroRequest): Observable<EntePublico> {
    return this.http.post<EntePublico>(`${API_BASE}/entes`, req);
  }

  // HU-07 / HU-08 Cuentas y Contacto
  listarCuentas(
    tipoActor?: string,
    estadoCuenta?: string,
    q?: string,
  ): Observable<CuentaResumen[]> {
    let params = new HttpParams();
    if (tipoActor) params = params.set('tipoActor', tipoActor);
    if (estadoCuenta) params = params.set('estadoCuenta', estadoCuenta);
    if (q) params = params.set('q', q);
    return this.http.get<CuentaResumen[]>(`${API_BASE}/cuentas`, { params });
  }

  cambiarEstadoCuenta(req: CambiarEstadoCuentaRequest): Observable<CuentaResumen> {
    return this.http.patch<CuentaResumen>(`${API_BASE}/cuentas/estado`, req);
  }

  actualizarContacto(req: ActualizarContactoRequest): Observable<CuentaResumen> {
    return this.http.put<CuentaResumen>(`${API_BASE}/cuentas/contacto`, req);
  }

  // HU-09 Territorio
  listarJerarquia(estado?: string, municipio?: string): Observable<JerarquiaTerritorial[]> {
    let params = new HttpParams();
    if (estado) params = params.set('estado', estado);
    if (municipio) params = params.set('municipio', municipio);
    return this.http.get<JerarquiaTerritorial[]>(`${API_BASE}/territorio/jerarquia`, { params });
  }

  listarEstados(): Observable<string[]> {
    return this.http.get<string[]>(`${API_BASE}/territorio/estados`);
  }

  listarMunicipios(estado?: string): Observable<string[]> {
    let params = new HttpParams();
    if (estado) params = params.set('estado', estado);
    return this.http.get<string[]>(`${API_BASE}/territorio/municipios`, { params });
  }

  listarParroquias(estado: string, municipio: string): Observable<string[]> {
    const params = new HttpParams().set('estado', estado).set('municipio', municipio);
    return this.http.get<string[]>(`${API_BASE}/territorio/parroquias`, { params });
  }

  registrarJerarquia(req: RegistrarJerarquiaRequest): Observable<JerarquiaTerritorial> {
    return this.http.post<JerarquiaTerritorial>(`${API_BASE}/territorio/jerarquia`, req);
  }

  eliminarParroquia(estado: string, municipio: string, parroquia: string): Observable<void> {
    const params = new HttpParams()
      .set('estado', estado)
      .set('municipio', municipio)
      .set('parroquia', parroquia);
    return this.http.delete<void>(`${API_BASE}/territorio/jerarquia`, { params });
  }

  // HU-10 a HU-14 Hitos 3D
  listarHitos(filtros: {
    estado?: string;
    municipio?: string;
    parroquia?: string;
    categoria?: string;
    estadoOperativo?: string;
  }): Observable<HitoCatalogo[]> {
    let params = new HttpParams();
    if (filtros.estado) params = params.set('estado', filtros.estado);
    if (filtros.municipio) params = params.set('municipio', filtros.municipio);
    if (filtros.parroquia) params = params.set('parroquia', filtros.parroquia);
    if (filtros.categoria) params = params.set('categoria', filtros.categoria);
    if (filtros.estadoOperativo) params = params.set('estadoOperativo', filtros.estadoOperativo);
    return this.http.get<HitoCatalogo[]>(`${API_BASE}/hitos`, { params });
  }

  consultarFichaHito(
    estado: string,
    municipio: string,
    parroquia: string,
    nombreHito: string,
  ): Observable<HitoFichaIntegral> {
    const params = new HttpParams()
      .set('estado', estado)
      .set('municipio', municipio)
      .set('parroquia', parroquia)
      .set('nombreHito', nombreHito);
    return this.http.get<HitoFichaIntegral>(`${API_BASE}/hitos/ficha`, { params });
  }

  registrarHito(req: RegistrarHitoRequest): Observable<HitoFichaIntegral> {
    return this.http.post<HitoFichaIntegral>(`${API_BASE}/hitos`, req);
  }

  actualizarEstadoHito(req: ActualizarEstadoHitoRequest): Observable<HitoFichaIntegral> {
    return this.http.patch<HitoFichaIntegral>(`${API_BASE}/hitos/estado-operativo`, req);
  }

  eliminarHito(
    estado: string,
    municipio: string,
    parroquia: string,
    nombreHito: string,
  ): Observable<void> {
    const params = new HttpParams()
      .set('estado', estado)
      .set('municipio', municipio)
      .set('parroquia', parroquia)
      .set('nombreHito', nombreHito);
    return this.http.delete<void>(`${API_BASE}/hitos`, { params });
  }

  listarAnclajesRa(filtros?: {
    estado?: string;
    municipio?: string;
    parroquia?: string;
    nombreHito?: string;
  }): Observable<AnclajeRaAdmin[]> {
    let params = new HttpParams();
    if (filtros?.estado) params = params.set('estado', filtros.estado);
    if (filtros?.municipio) params = params.set('municipio', filtros.municipio);
    if (filtros?.parroquia) params = params.set('parroquia', filtros.parroquia);
    if (filtros?.nombreHito) params = params.set('nombreHito', filtros.nombreHito);
    return this.http.get<AnclajeRaAdmin[]>(`${API_BASE}/hitos/ar`, { params });
  }

  crearAnclajeRa(req: AnclajeRaRequest): Observable<AnclajeRaAdmin> {
    return this.http.post<AnclajeRaAdmin>(`${API_BASE}/hitos/ar`, req);
  }

  actualizarAnclajeRa(req: AnclajeRaRequest): Observable<AnclajeRaAdmin> {
    return this.http.put<AnclajeRaAdmin>(`${API_BASE}/hitos/ar`, req);
  }

  eliminarAnclajeRa(
    estado: string,
    municipio: string,
    parroquia: string,
    nombreHito: string,
    codigoRecurso3d: string,
  ): Observable<void> {
    const params = new HttpParams()
      .set('estado', estado)
      .set('municipio', municipio)
      .set('parroquia', parroquia)
      .set('nombreHito', nombreHito)
      .set('codigoRecurso3d', codigoRecurso3d);
    return this.http.delete<void>(`${API_BASE}/hitos/ar`, { params });
  }

  calcularDistancia3d(
    lat1: number,
    lon1: number,
    alt1: number,
    lat2: number,
    lon2: number,
    alt2: number,
  ): Observable<Distancia3d> {
    const params = new HttpParams()
      .set('lat1', lat1)
      .set('lon1', lon1)
      .set('alt1', alt1)
      .set('lat2', lat2)
      .set('lon2', lon2)
      .set('alt2', alt2);
    return this.http.get<Distancia3d>(`${API_BASE}/hitos/distancia-3d`, { params });
  }

  buscarCercanos3d(
    latitud: number,
    longitud: number,
    altitudMsnm: number,
    radioMaxM: number,
  ): Observable<HitoCercano3d[]> {
    const params = new HttpParams()
      .set('latitud', latitud)
      .set('longitud', longitud)
      .set('altitudMsnm', altitudMsnm)
      .set('radioMaxM', radioMaxM);
    return this.http.get<HitoCercano3d[]>(`${API_BASE}/hitos/cercanos-3d`, { params });
  }

  listarCoexistenciaVertical(): Observable<CoexistenciaVerticalGrupo[]> {
    return this.http.get<CoexistenciaVerticalGrupo[]>(`${API_BASE}/hitos/coexistencia-vertical`);
  }

  validarUnicidadHito(paramsInput: {
    estado?: string;
    municipio?: string;
    parroquia?: string;
    nombreHito?: string;
    latitud?: number | null;
    longitud?: number | null;
    altitudMsnm?: number | null;
  }): Observable<ValidacionUnicidadHito> {
    let params = new HttpParams();
    if (paramsInput.estado) params = params.set('estado', paramsInput.estado);
    if (paramsInput.municipio) params = params.set('municipio', paramsInput.municipio);
    if (paramsInput.parroquia) params = params.set('parroquia', paramsInput.parroquia);
    if (paramsInput.nombreHito) params = params.set('nombreHito', paramsInput.nombreHito);
    if (paramsInput.latitud != null) params = params.set('latitud', paramsInput.latitud);
    if (paramsInput.longitud != null) params = params.set('longitud', paramsInput.longitud);
    if (paramsInput.altitudMsnm != null)
      params = params.set('altitudMsnm', paramsInput.altitudMsnm);
    return this.http.get<ValidacionUnicidadHito>(`${API_BASE}/hitos/validar-unicidad`, { params });
  }

  // HU-32 .. HU-34 Credenciales
  listarCredenciales(): Observable<CredencialResumen[]> {
    return this.http.get<CredencialResumen[]>(`${API_BASE}/operacion/credenciales`);
  }

  listarExperienciasDisponibles(): Observable<ExperienciaOfertaItem[]> {
    return this.http.get<ExperienciaOfertaItem[]>(`${API_BASE}/operacion/credenciales/experiencias`);
  }

  adquirirCredencial(req: AdquirirCredencialRequest): Observable<AdquirirCredencialResponse> {
    return this.http.post<AdquirirCredencialResponse>(`${API_BASE}/operacion/credenciales`, req);
  }

  canjearCredencial(codigo: string): Observable<CredencialResumen> {
    return this.http.post<CredencialResumen>(
      `${API_BASE}/operacion/credenciales/${encodeURIComponent(codigo)}/canjear`,
      {},
    );
  }

  expirarCredencialesVencidas(): Observable<ExpirarCredencialesResponse> {
    return this.http.post<ExpirarCredencialesResponse>(
      `${API_BASE}/operacion/credenciales/expirar`,
      {},
    );
  }

  // HU-35 .. HU-38 Evaluaciones y Moderación
  listarEvaluaciones(): Observable<EvaluacionesConsultaResponse> {
    return this.http.get<EvaluacionesConsultaResponse>(`${API_BASE}/operacion/evaluaciones`);
  }

  listarOpcionesEvaluacion(): Observable<OpcionesEvaluacionResponse> {
    return this.http.get<OpcionesEvaluacionResponse>(`${API_BASE}/operacion/evaluaciones/opciones`);
  }

  registrarEvaluacion(req: RegistrarEvaluacionRequest): Observable<RegistrarEvaluacionResponse> {
    return this.http.post<RegistrarEvaluacionResponse>(`${API_BASE}/operacion/evaluaciones`, req);
  }

  moderarEvaluacion(codigo: string, req: ModerarEvaluacionRequest): Observable<{ mensaje: string }> {
    return this.http.patch<{ mensaje: string }>(
      `${API_BASE}/operacion/evaluaciones/${encodeURIComponent(codigo)}/moderar`,
      req,
    );
  }

  // HU-39 .. HU-42 Reportes de Gestión y Auditoría
  obtenerReportesGestion(soloCriticas = false): Observable<ReportesGestionResponse> {
    const params = new HttpParams().set('soloCriticas', soloCriticas);
    return this.http.get<ReportesGestionResponse>(`${API_BASE}/operacion/reportes`, { params });
  }
}
