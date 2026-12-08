// Christian Villera · infraestructura común de HU-15 a HU-28.
package com.proyectobd.backend.shared.auth;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/sesion")
public class SesionController {
    private final SesionService sesiones;

    public SesionController(SesionService sesiones) {
        this.sesiones = sesiones;
    }

    @PostMapping
    public Actor iniciar(@Valid @RequestBody InicioSesion entrada, HttpServletRequest request) {
        return sesiones.iniciar(request, entrada.identificador(), entrada.contrasena(), entrada.codigoLicencia());
    }

    @GetMapping
    public Actor consultar(HttpServletRequest request) {
        return sesiones.exigirActor(request);
    }

    @DeleteMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void cerrar(HttpServletRequest request) {
        sesiones.cerrar(request);
    }

    public record InicioSesion(@NotBlank @Size(max = 30) String identificador,
                               @NotBlank @Size(max = 256) String contrasena,
                               @Size(max = 30) String codigoLicencia) {}
}
