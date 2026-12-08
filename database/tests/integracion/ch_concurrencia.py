"""Pruebas C1 con psql y PGHOST/PGPORT en rvz_correcciones, una base desechable."""
from contextlib import contextmanager
import os
import subprocess
import time

PSQL = ["psql", "-XqAt", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
CONTENDIENTE = f"rvz-c1-{os.getpid()}"
TIMEOUT = "SET statement_timeout = '6s';"
PROMO = "Cata de Barlovento en San Jacinto"
RUTA_PROMO = "Catedral y cacao en San Jacinto"
RUTA_LIBRE = "Mi Paseo por Catedral"


def sql(sentencia):
    return subprocess.check_output(PSQL + ["-c", TIMEOUT, "-c", sentencia], text=True).strip()


@contextmanager
def transaccion(sentencia):
    with subprocess.Popen(PSQL, text=True, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE) as proceso:
        try:
            proceso.stdin.write(f"{TIMEOUT} BEGIN; {sentencia}; SELECT 'lista';\n")
            proceso.stdin.flush()
            for linea in proceso.stdout:
                if linea.strip() == "lista":
                    break
            else:
                raise AssertionError(proceso.stderr.read())
            yield proceso
        finally:
            if proceso.poll() is None:
                proceso.terminate()


def terminar(proceso, sentencia, error=None):
    salida, stderr = proceso.communicate(sentencia + "\n" if sentencia else None, timeout=9)
    if error:
        assert proceso.returncode != 0 and error in stderr, (salida, stderr)
    else:
        assert proceso.returncode == 0, (salida, stderr)


def contender(sentencia):
    return subprocess.Popen(PSQL + ["-c", TIMEOUT, "-c", sentencia], text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            env={**os.environ, "PGAPPNAME": CONTENDIENTE})


def esperar_bloqueo():
    for _ in range(40):
        if sql(f"SELECT wait_event_type FROM pg_stat_activity WHERE application_name='{CONTENDIENTE}'") == "Lock":
            return
        time.sleep(0.1)
    raise AssertionError("La segunda sesión no esperó por la fila de ruta")


def condicion(ruta):
    return ("nombre_estado_origen='Distrito Capital' AND nombre_municipio_origen='Libertador'"
            f" AND nombre_ruta='{ruta}'")


def tocar_paso(ruta):
    return (f"UPDATE paso_itinerario SET tiempo_estancia_min=tiempo_estancia_min+1"
            f" WHERE {condicion(ruta)} AND nro_orden_secuencia=1")


def estancia(ruta):
    return sql(f"SELECT tiempo_estancia_min FROM paso_itinerario WHERE {condicion(ruta)} AND nro_orden_secuencia=1")


def main():
    assert sql("SELECT current_database()") == "rvz_correcciones", "Usa una base desechable"

    # Reproduce el orden del caso auditado: A tiene la ruta, B edita pasos,
    # A obtiene el control promocional. B solo necesita la fila de ruta.
    ruta = condicion(RUTA_PROMO)
    original = estancia(RUTA_PROMO)
    with transaccion(f"UPDATE ruta_turistica SET duracion_estimada=duracion_estimada WHERE {ruta}") as a:
        with contender(f"BEGIN; {tocar_paso(RUTA_PROMO)}; ROLLBACK;") as b:
            esperar_bloqueo()
            terminar(a, "SELECT public.ch_fn_bloquear_promociones(); ROLLBACK;")
            terminar(b, "")
    assert estancia(RUTA_PROMO) == original

    # Una promoción en curso no impide modificar los pasos de otra ruta.
    with transaccion("SELECT public.ch_fn_bloquear_promociones()") as a:
        for nombre in (RUTA_LIBRE, RUTA_PROMO):
            anterior = estancia(nombre)
            assert anterior
            sql(f"BEGIN; {tocar_paso(nombre)}; ROLLBACK;")
            assert estancia(nombre) == anterior
        terminar(a, "ROLLBACK;")

    # Una experiencia no puede confirmar su escritura sobre una ruta ocupada.
    promocion = f"titulo_experiencia='{PROMO}'"
    descripcion = sql(f"SELECT descripcion_detallada FROM experiencia_promocional WHERE {promocion}")
    with transaccion(tocar_paso(RUTA_PROMO)) as a:
        with contender(f"BEGIN; UPDATE experiencia_promocional SET descripcion_detallada='cambio temporal' "
                       f"WHERE {promocion}; COMMIT;") as b:
            terminar(b, "", "55P03")
        terminar(a, "ROLLBACK;")
    assert estancia(RUTA_PROMO) == original
    assert sql(f"SELECT descripcion_detallada FROM experiencia_promocional WHERE {promocion}") == descripcion

    # La pertenencia de los hitos sigue protegida al alterar los pasos.
    with contender("BEGIN; UPDATE paso_itinerario SET codigo_terminal='TERM-CCS-CAP', "
                   "nombre_estado_hito=NULL,nombre_municipio_hito=NULL,nombre_parroquia_hito=NULL,nombre_hito=NULL "
                   f"WHERE {ruta} AND nro_orden_secuencia=1; COMMIT;") as b:
        terminar(b, "", "ch_chk_exp_hito_itinerario")
    assert estancia(RUTA_PROMO) == original
    assert sql(f"SELECT nombre_hito FROM paso_itinerario WHERE {ruta} AND nro_orden_secuencia=1") == "Plaza Bolívar de Caracas"
    print("C1: concurrencia cruzada, rutas con y sin promoción, rechazo y rollback verificados.")


if __name__ == "__main__":
    main()
