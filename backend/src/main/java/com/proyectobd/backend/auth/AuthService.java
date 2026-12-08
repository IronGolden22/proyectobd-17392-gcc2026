package com.proyectobd.backend.auth;

import com.proyectobd.backend.common.JdbcArrayHelper;
import com.proyectobd.backend.security.ActorRole;
import com.proyectobd.backend.security.AuthPrincipal;
import com.proyectobd.backend.security.SessionTokenService;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Servicio de autenticacion multi-actor delegando hashing SHA-256 y validacion de
 * estado de cuenta a la funcion PostgreSQL ga_fn_autenticar_usuario.
 */
@Service
@Transactional(readOnly = true)
public class AuthService {

    private final JdbcTemplate jdbcTemplate;
    private final SessionTokenService tokenService;

    public AuthService(JdbcTemplate jdbcTemplate, SessionTokenService tokenService) {
        this.jdbcTemplate = jdbcTemplate;
        this.tokenService = tokenService;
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
                                "No se obtuvo respuesta del servicio de autenticacion.", null);
                    }
                    String tipoActor = rs.getString("tipo_actor");
                    String nombreMostrar = rs.getString("nombre_mostrar");
                    String estadoCuenta = rs.getString("estado_cuenta");
                    boolean autenticado = rs.getBoolean("autenticado");
                    String mensaje = rs.getString("mensaje");
                    String licEfectiva = "GUIA_TURISTICO".equals(tipoActor) ? licLimpia : null;

                    String token = null;
                    if (autenticado && tipoActor != null) {
                        ActorRole role = ActorRole.fromTipoActor(tipoActor);
                        token = tokenService.issueToken(
                                new AuthPrincipal(role, idLimpio, licEfectiva, nombreMostrar)
                        );
                    }

                    return new AuthResponse(
                            tipoActor,
                            idLimpio,
                            licEfectiva,
                            nombreMostrar,
                            estadoCuenta,
                            autenticado,
                            mensaje,
                            token
                    );
                }
        );
    }
}
