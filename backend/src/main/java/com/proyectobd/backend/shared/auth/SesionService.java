// Christian Villera · infraestructura común de HU-15 a HU-28.
package com.proyectobd.backend.shared.auth;

import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthContextHolder;
import com.proyectobd.backend.security.AuthPrincipal;
import com.proyectobd.backend.shared.api.ApiException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.util.EnumSet;
import java.util.Locale;
import java.util.Set;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

@Service
public class SesionService {
    private static final String ACTOR = SesionService.class.getName() + ".actor";
    private final JdbcTemplate jdbc;
    private final String administradores;
    private final String operadores;

    public SesionService(JdbcTemplate jdbc,
                         @Value("${rvz.auth.admin-patrimonial:}") String administradores,
                         @Value("${rvz.auth.operador-transporte:}") String operadores) {
        this.jdbc = jdbc;
        this.administradores = administradores;
        this.operadores = operadores;
    }

    public Actor iniciar(HttpServletRequest request, String id, String password, String licencia) {
        String identificador = normalizar(id);
        String codigoLicencia = normalizar(licencia);
        var actores = jdbc.query("""
            SELECT tipo_actor, nombre_mostrar
            FROM public.ch_fn_iniciar_sesion_web(?::varchar, ?::text, ?::varchar)
            """, (rs, row) -> {
                var tipo = Actor.Tipo.valueOf(rs.getString("tipo_actor"));
                return new Actor(tipo, identificador, codigoLicencia, rs.getString("nombre_mostrar"),
                    permisos(tipo, identificador));
            }, identificador, password, codigoLicencia);
        if (actores.isEmpty()) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "CREDENCIALES_INVALIDAS",
                "Identificador, licencia o contraseña incorrectos, o cuenta inactiva.");
        }
        cerrar(request);
        Actor actor = actores.get(0);
        request.getSession(true).setAttribute(ACTOR, actor);
        return actor;
    }

    public Actor exigirActor(HttpServletRequest request) {
        AuthPrincipal principal = AuthContextHolder.get();
        if (principal != null && principal.isAuthenticated()) {
            return fromPrincipal(principal);
        }

        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute(ACTOR) instanceof Actor actor)) {
            throw sesionRequerida();
        }

        Boolean activa = jdbc.queryForObject("""
            SELECT public.ch_fn_sesion_web_activa(?::varchar, ?::varchar, ?::varchar)
            """, Boolean.class, actor.tipo().name(), actor.identificador(), actor.codigoLicencia());
        if (!Boolean.TRUE.equals(activa)) {
            cerrar(request);
            throw sesionRequerida();
        }
        return actor;
    }

    private Actor fromPrincipal(AuthPrincipal principal) {
        String id = normalizar(principal.identificador());
        String licencia = normalizar(principal.codLicencia());
        String nombre = principal.nombreMostrar();
        return switch (principal.role()) {
            case VISITANTE -> new Actor(Actor.Tipo.VISITANTE, id, null, nombre, Set.of());
            case GUIA_TURISTICO -> new Actor(Actor.Tipo.GUIA_TURISTICO, id, licencia, nombre, Set.of());
            case COMERCIO_ALIADO -> new Actor(Actor.Tipo.COMERCIO_ALIADO, id, null, nombre, Set.of());
            case ENTE_PUBLICO -> {
                Set<Actor.Permiso> entePermisos = (administradores.isBlank() && operadores.isBlank())
                        ? Set.of(Actor.Permiso.ADMIN_PATRIMONIAL, Actor.Permiso.OPERADOR_TRANSPORTE)
                        : permisos(Actor.Tipo.ENTE_PUBLICO, id);
                yield new Actor(Actor.Tipo.ENTE_PUBLICO, id, null, nombre, entePermisos);
            }
            case ADMIN_PATRIMONIAL, ADMIN_SISTEMA -> new Actor(
                    Actor.Tipo.ENTE_PUBLICO,
                    id,
                    null,
                    nombre,
                    Set.of(Actor.Permiso.ADMIN_PATRIMONIAL, Actor.Permiso.OPERADOR_TRANSPORTE)
            );
            case ANONIMO -> throw sesionRequerida();
        };
    }

    public Actor exigirTipo(HttpServletRequest request, Actor.Tipo... tipos) {
        Actor actor = exigirActor(request);
        if (!Set.of(tipos).contains(actor.tipo())) {
            throw accesoDenegado();
        }
        return actor;
    }

    public Actor exigirPermiso(HttpServletRequest request, Actor.Permiso permiso) {
        Actor actor = exigirActor(request);
        if (!actor.permisos().contains(permiso)) {
            throw accesoDenegado();
        }
        return actor;
    }

    public void cerrar(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            session.invalidate();
        }
    }

    private Set<Actor.Permiso> permisos(Actor.Tipo tipo, String id) {
        var permisos = EnumSet.noneOf(Actor.Permiso.class);
        if (tipo == Actor.Tipo.ENTE_PUBLICO) {
            if (asignado(administradores, id)) permisos.add(Actor.Permiso.ADMIN_PATRIMONIAL);
            if (asignado(operadores, id)) permisos.add(Actor.Permiso.OPERADOR_TRANSPORTE);
        }
        return Set.copyOf(permisos);
    }

    private static boolean asignado(String lista, String id) {
        for (String valor : lista.split(",")) {
            if (id.equals(normalizar(valor))) return true;
        }
        return false;
    }

    private static String normalizar(String valor) {
        return valor == null || valor.isBlank() ? null : valor.strip().toUpperCase(Locale.ROOT);
    }

    private static ApiException sesionRequerida() {
        return new ApiException(HttpStatus.UNAUTHORIZED, "SESION_REQUERIDA", "Inicia sesión para continuar.");
    }

    private static ApiException accesoDenegado() {
        return new ApiException(HttpStatus.FORBIDDEN, "ACCESO_DENEGADO", "Tu cuenta no tiene permiso.");
    }
}
