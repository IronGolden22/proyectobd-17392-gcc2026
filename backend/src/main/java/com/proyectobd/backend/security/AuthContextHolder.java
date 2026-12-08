package com.proyectobd.backend.security;

/**
 * Contenedor ThreadLocal de la identidad autenticada para el hilo HTTP activo.
 */
public final class AuthContextHolder {

    private static final ThreadLocal<AuthPrincipal> CONTEXT = new ThreadLocal<>();

    private AuthContextHolder() {
    }

    public static void set(AuthPrincipal principal) {
        CONTEXT.set(principal);
    }

    public static AuthPrincipal get() {
        return CONTEXT.get();
    }

    public static void clear() {
        CONTEXT.remove();
    }

    public static String effectivePgRole() {
        AuthPrincipal principal = CONTEXT.get();
        return principal != null ? principal.role().pgRole() : null;
    }
}
