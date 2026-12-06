package com.proyectobd.backend.ra;

import com.proyectobd.backend.shared.api.Claves.AnclajeKey;
import com.proyectobd.backend.shared.api.Claves.HitoKey;
import java.util.List;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
class AnclajeRepository {
    private final JdbcTemplate jdbc;

    AnclajeRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    String listar(String lista, int page, int size, String q, String campo, String sentido, HitoKey hito) {
        return jdbc.queryForObject("""
            SELECT public.fn_ra_listar(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, lista, page, size, q, campo, sentido,
            hito.estado(), hito.municipio(), hito.parroquia(), hito.nombreHito());
    }

    List<String> detalle(AnclajeKey clave) {
        HitoKey h = clave.hito();
        return jdbc.query("""
            SELECT to_jsonb(a)::text FROM public.fn_ra_detalle(?, ?, ?, ?, ?) a
            """, (row, index) -> row.getString(1),
            h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), clave.codigoRecurso3d());
    }

    void guardar(AnclajeKey clave, AnclajeDatos datos, boolean crear) {
        HitoKey h = clave.hito();
        jdbc.update("""
            CALL public.sp_guardar_anclaje_ra(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), clave.codigoRecurso3d(),
            datos.latitud(), datos.longitud(), datos.altitudSueloM(), datos.azimut(),
            datos.inclinacion(), datos.rotacion(), datos.radioActivacionM(), datos.escalaVisual(),
            crear, datos.nuevoCodigoRecurso3d());
    }

    void eliminar(AnclajeKey clave) {
        HitoKey h = clave.hito();
        jdbc.update("CALL public.sp_eliminar_anclaje_ra(?, ?, ?, ?, ?)",
            h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), clave.codigoRecurso3d());
    }
}
