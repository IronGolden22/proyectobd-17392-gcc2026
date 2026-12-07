package com.proyectobd.backend.auth;

import com.proyectobd.backend.common.JdbcArrayHelper;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * Servicio de autenticacion multi-actor delegando hashing SHA-256 y validacion de
 * estado de cuenta a la funcion PostgreSQL ga_fn_autenticar_usuario.
 */
@Service
public class AuthService {

    private final JdbcTemplate jdbcTemplate;

    public AuthService(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    public AuthResponse autenticar(LoginRequest request) {
        String idLimpio = request.identificador().trim().toUpperCase();
        String licLimpia = request.codLicencia() != null && !request.codLicencia().isBlank()
                ? request.codLicencia().trim().toUpperCase()
                : null;

        return jdbcTemplate.query(
                con -> {
                    var ps = con.prepareStatement(
                            "SELECT tipo_actor, identificador, nombre_mostrar, estado_cuenta, autenticado, mensaje " +
                                    "FROM ga_fn_autenticar_usuario(?::varchar, ?::text, ?::varchar)"
                    );
                    ps.setString(1, idLimpio);
                    ps.setString(2, request.contrasena());
                    JdbcArrayHelper.setNullableVarchar(ps, 3, licLimpia);
                    return ps;
                },
                rs -> {
                    if (!rs.next()) {
                        return new AuthResponse(null, idLimpio, licLimpia, null, null, false,
                                "No se obtuvo respuesta del servicio de autenticacion.");
                    }
                    String tipoActor = rs.getString("tipo_actor");
                    String nombreMostrar = rs.getString("nombre_mostrar");
                    String estadoCuenta = rs.getString("estado_cuenta");
                    boolean autenticado = rs.getBoolean("autenticado");
                    String mensaje = rs.getString("mensaje");

                    return new AuthResponse(
                            tipoActor,
                            idLimpio,
                            "GUIA_TURISTICO".equals(tipoActor) ? licLimpia : null,
                            nombreMostrar,
                            estadoCuenta,
                            autenticado,
                            mensaje
                    );
                }
        );
    }
}
