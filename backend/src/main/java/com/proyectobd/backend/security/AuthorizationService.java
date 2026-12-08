package com.proyectobd.backend.security;

import org.springframework.stereotype.Component;

import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;

/**
 * Servicio centralizado de autorizacion por rol funcional y propiedad de cuenta (RBAC).
 */
@Component
public class AuthorizationService {

    public AuthPrincipal currentPrincipal() {
        AuthPrincipal principal = AuthContextHolder.get();
        if (principal == null || !principal.isAuthenticated()) {
            throw new UnauthorizedException("Debes iniciar sesion para acceder a este recurso.");
        }
        return principal;
    }

    public AuthPrincipal requireRoles(ActorRole... allowed) {
        AuthPrincipal principal = currentPrincipal();
        Set<ActorRole> set = EnumSet.noneOf(ActorRole.class);
        set.addAll(Arrays.asList(allowed));
        if (!set.contains(principal.role())) {
            throw new ForbiddenException(
                    "Acceso denegado: el rol " + principal.role().name() + " no tiene permiso para esta operacion."
            );
        }
        return principal;
    }

    public AuthPrincipal requireAdminSistema() {
        return requireRoles(ActorRole.ADMIN_SISTEMA);
    }

    public AuthPrincipal requireSelfOrAdminSistema(ActorRole expectedActorRole, String targetIdentificador) {
        AuthPrincipal principal = currentPrincipal();
        if (principal.isAdminSistema()) {
            return principal;
        }
        if (principal.role() != expectedActorRole || !principal.isSelf(targetIdentificador)) {
            throw new ForbiddenException(
                    "Acceso denegado: solo puedes consultar o modificar tu propia cuenta."
            );
        }
        return principal;
    }

    public AuthPrincipal requireGuiaSelfOrAdminSistema(String nroRtn, String codLicencia) {
        AuthPrincipal principal = currentPrincipal();
        if (principal.isAdminSistema()) {
            return principal;
        }
        if (!principal.isSelfGuia(nroRtn, codLicencia)) {
            throw new ForbiddenException(
                    "Acceso denegado: solo el propio guia o el Admin de Sistema puede realizar esta operacion."
            );
        }
        return principal;
    }

    public AuthPrincipal requireContactoUpdatePermission(
            String tipoActor,
            String identificador,
            String codLicencia
    ) {
        AuthPrincipal principal = currentPrincipal();
        if (principal.isAdminSistema()) {
            return principal;
        }
        ActorRole targetRole = ActorRole.fromTipoActor(tipoActor);
        if (targetRole == ActorRole.GUIA_TURISTICO) {
            return requireGuiaSelfOrAdminSistema(identificador, codLicencia);
        }
        if (targetRole == ActorRole.VISITANTE
                || targetRole == ActorRole.COMERCIO_ALIADO
                || targetRole == ActorRole.ENTE_PUBLICO) {
            return requireSelfOrAdminSistema(targetRole, identificador);
        }
        throw new ForbiddenException("Acceso denegado para actualizar contacto de este tipo de usuario.");
    }
}
