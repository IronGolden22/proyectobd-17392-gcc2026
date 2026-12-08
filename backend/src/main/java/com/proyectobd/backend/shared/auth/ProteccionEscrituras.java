// Christian Villera · infraestructura común de HU-15 a HU-28.
package com.proyectobd.backend.shared.auth;

import com.proyectobd.backend.shared.api.ApiException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.Set;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpStatus;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

@Configuration
public class ProteccionEscrituras implements WebMvcConfigurer {
    private static final Set<String> METODOS_SEGUROS = Set.of("GET", "HEAD", "OPTIONS");

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
                if (!METODOS_SEGUROS.contains(request.getMethod())
                    && !"1".equals(request.getHeader("X-RVZ-Write"))) {
                    throw new ApiException(HttpStatus.FORBIDDEN, "SOLICITUD_NO_AUTORIZADA",
                        "La solicitud de escritura debe originarse en la aplicación.");
                }
                response.setHeader("Cache-Control", "no-store");
                return true;
            }
        }).addPathPatterns("/api/v1/**");
    }
}
