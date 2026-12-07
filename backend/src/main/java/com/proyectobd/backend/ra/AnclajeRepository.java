// Christian Villera · HU-22 a HU-24.
package com.proyectobd.backend.ra;

import com.proyectobd.backend.shared.api.Claves.AnclajeKey;
import com.proyectobd.backend.shared.api.Claves.HitoKey;
import java.math.BigDecimal;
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
            SELECT public.ch_fn_ra_listar(?, ?, ?, ?, ?, ?, ?, ?, ?, ?)::text
            """, String.class, lista, page, size, q, campo, sentido,
            hito.estado(), hito.municipio(), hito.parroquia(), hito.nombreHito());
    }

    List<String> detalle(AnclajeKey clave) {
        HitoKey h = clave.hito();
        return jdbc.query("""
            SELECT to_jsonb(a)::text FROM public.ch_fn_ra_detalle(?, ?, ?, ?, ?) a
            """, (row, index) -> row.getString(1),
            h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), clave.codigoRecurso3d());
    }

    List<AnclajeCercano> cercanos(BigDecimal latitud, BigDecimal longitud, BigDecimal altitudMsnm,
                                  BigDecimal radioMaxM) {
        return jdbc.query("""
            SELECT * FROM public.ch_fn_buscar_anclajes_cercanos_3d(?, ?, ?, ?)
            ORDER BY distancia_3d_m, estado, municipio, parroquia, nombre_hito, codigo_recurso_3d
            """, (row, index) -> new AnclajeCercano(
                new AnclajeKey(new HitoKey(row.getString("estado"), row.getString("municipio"),
                    row.getString("parroquia"), row.getString("nombre_hito")), row.getString("codigo_recurso_3d")),
                row.getString("nombre_recurso"), row.getString("tipo_medio"), row.getString("url"),
                row.getBigDecimal("latitud"), row.getBigDecimal("longitud"),
                row.getBigDecimal("altitud_suelo_m"), row.getBigDecimal("altitud_msnm"),
                row.getBigDecimal("azimut"), row.getBigDecimal("inclinacion"), row.getBigDecimal("rotacion"),
                row.getBigDecimal("escala_visual"), row.getBigDecimal("radio_activacion_m"),
                row.getBigDecimal("distancia_3d_m")),
            latitud, longitud, altitudMsnm, radioMaxM);
    }

    void guardar(AnclajeKey clave, AnclajeDatos datos, boolean crear) {
        HitoKey h = clave.hito();
        jdbc.update("""
            CALL public.ch_sp_guardar_anclaje_ra(?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """, h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), clave.codigoRecurso3d(),
            datos.latitud(), datos.longitud(), datos.altitudSueloM(), datos.azimut(),
            datos.inclinacion(), datos.rotacion(), datos.radioActivacionM(), datos.escalaVisual(),
            crear, datos.nuevoCodigoRecurso3d());
    }

    void eliminar(AnclajeKey clave) {
        HitoKey h = clave.hito();
        jdbc.update("CALL public.ch_sp_eliminar_anclaje_ra(?, ?, ?, ?, ?)",
            h.estado(), h.municipio(), h.parroquia(), h.nombreHito(), clave.codigoRecurso3d());
    }
}
