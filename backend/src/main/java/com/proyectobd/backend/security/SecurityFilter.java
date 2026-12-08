package com.proyectobd.backend.security;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.time.Instant;

/**
 * Filtro HTTP que valida tokens Bearer para /api/** y establece AuthContextHolder.
 * Solo /api/auth/login y POST /api/visitantes (auto-registro de visitantes) son publicos.
 */
@Component
@Order(Ordered.HIGHEST_PRECEDENCE + 10)
public class SecurityFilter extends OncePerRequestFilter {

    private static final String BEARER_PREFIX = "Bearer ";
    private final SessionTokenService tokenService;

    public SecurityFilter(SessionTokenService tokenService) {
        this.tokenService = tokenService;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {
        String path = request.getRequestURI();
        String method = request.getMethod();

        if (!path.startsWith("/api/") || HttpMethod.OPTIONS.matches(method)) {
            filterChain.doFilter(request, response);
            return;
        }

        boolean isLogin = HttpMethod.POST.matches(method) && "/api/auth/login".equals(path);
        boolean isPublicVisitorRegister = HttpMethod.POST.matches(method) && "/api/visitantes".equals(path);
        boolean isLegacySession = "/api/v1/sesion".equals(path);

        String authHeader = request.getHeader(HttpHeaders.AUTHORIZATION);
        boolean hasBearer = authHeader != null && authHeader.startsWith(BEARER_PREFIX);

        try {
            if (isLogin) {
                AuthContextHolder.set(AuthPrincipal.ANONIMO);
                filterChain.doFilter(request, response);
                return;
            }

            if (hasBearer) {
                String token = authHeader.substring(BEARER_PREFIX.length()).trim();
                AuthPrincipal principal = tokenService.verifyToken(token);
                if (isPublicVisitorRegister && !principal.isAdminSistema()) {
                    writeError(
                            response,
                            HttpStatus.FORBIDDEN,
                            "REGISTRO_RESTRINGIDO",
                            "Una sesion activa no puede registrar nuevos visitantes salvo Admin de Sistema."
                    );
                    return;
                }
                AuthContextHolder.set(principal);
                filterChain.doFilter(request, response);
                return;
            }

            if (isPublicVisitorRegister || isLegacySession) {
                AuthContextHolder.set(AuthPrincipal.ANONIMO);
                filterChain.doFilter(request, response);
                return;
            }

            writeError(
                    response,
                    HttpStatus.UNAUTHORIZED,
                    "SESION_REQUERIDA",
                    "Acceso no autorizado. Debes iniciar sesion para usar la plataforma."
            );
        } catch (UnauthorizedException ex) {
            writeError(response, HttpStatus.UNAUTHORIZED, "SESION_INVALIDA", ex.getMessage());
        } finally {
            AuthContextHolder.clear();
        }
    }

    private void writeError(
            HttpServletResponse response,
            HttpStatus status,
            String codigoRegla,
            String mensaje
    ) throws IOException {
        response.setStatus(status.value());
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        String escapedMsg = mensaje.replace("\\", "\\\\").replace("\"", "\\\"");
        String body = String.format(
                "{\"timestamp\":\"%s\",\"status\":%d,\"codigoRegla\":\"%s\",\"mensaje\":\"%s\",\"campos\":{}}",
                Instant.now(),
                status.value(),
                codigoRegla,
                escapedMsg
        );
        response.getWriter().write(body);
    }
}
