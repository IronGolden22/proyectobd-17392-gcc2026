"""Dos transacciones reales sobre el agregado de ruta en rvz_a1."""
import os
import subprocess
import time
from contextlib import contextmanager

if not os.environ.get("PGDATABASE"):
    raise SystemExit("Define PGDATABASE con la base desechable de pruebas.")

PSQL = ["psql", "-X", "-qAt", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
NOMBRE = "PRUEBA-CARRERA-RUTA"
CLAVE = f"'Distrito Capital','Libertador','{NOMBRE}'"
CONDICION = f"(nombre_estado_origen,nombre_municipio_origen,nombre_ruta)=({CLAVE})"
PASOS = """'[
{"orden":1,"codigoVia":"VIA-CCS-03","codigoTerminal":"TERM-CCS-CAP","tiempoEstanciaMin":5},
{"orden":2,"codigoVia":"VIA-CCS-03","codigoTerminal":"TERM-CCS-CAP","tiempoEstanciaMin":10}
]'::jsonb"""


def sql(texto):
    salida = subprocess.run(PSQL, input=texto + "\n", capture_output=True, text=True,
                            check=True, timeout=12)
    return salida.stdout.strip()


def guardar(minutos, reseña, pasos=PASOS, crear=False):
    return (f"CALL public.ch_sp_guardar_ruta_fija({CLAVE},{minutos},'09:00','bajo','Casco histórico',"
            f"'2026-10-12','{reseña}',{pasos},{str(crear).lower()},NULL);")


@contextmanager
def sesion(nombre):
    proceso = subprocess.Popen(PSQL, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                               stderr=subprocess.PIPE, text=True)
    try:
        enviar(proceso, f"\\set VERBOSITY verbose\nSET application_name='{nombre}'; "
                        "SET statement_timeout='10s'; BEGIN;")
        yield proceso
    finally:
        if proceso.poll() is None:
            proceso.terminate()
            proceso.communicate(timeout=5)


def enviar(proceso, sentencia):
    proceso.stdin.write(sentencia + "\n")
    proceso.stdin.flush()


def esperar_bloqueo(nombre):
    for _ in range(40):
        if sql(f"SELECT wait_event_type FROM pg_stat_activity WHERE application_name='{nombre}';") == "Lock":
            return
        time.sleep(0.1)
    raise AssertionError(f"{nombre} no esperó el bloqueo del padre")


def terminar(proceso, codigo=0, fragmento=None):
    stdout, stderr = proceso.communicate(timeout=12)
    assert proceso.returncode == codigo, (proceso.returncode, stdout, stderr)
    if fragmento:
        assert fragmento in stderr, stderr
    return stdout.strip()


assert sql(guardar(25, "Curaduría inicial", crear=True)) == "t"
try:
    with sesion("rvz-etapa2-edicion-a") as a, sesion("rvz-etapa2-edicion-b") as b:
        enviar(a, guardar(31, "Primera edición") + " SELECT 'lista';")
        assert a.stdout.readline().strip() == "t"
        assert a.stdout.readline().strip() == "lista"
        ultimos = f"jsonb_set({PASOS},'{{1,tiempoEstanciaMin}}','19')"
        enviar(b, guardar(42, "Segunda edición", ultimos) + " COMMIT; \\q")
        esperar_bloqueo("rvz-etapa2-edicion-b")
        enviar(a, "COMMIT; \\q")
        terminar(a)
        assert terminar(b) == "t"
    assert sql(f"SELECT duracion_estimada FROM public.ruta_turistica WHERE {CONDICION};") == "42.00"
    assert sql(f"SELECT tiempo_estancia_min FROM public.paso_itinerario WHERE {CONDICION} AND nro_orden_secuencia=2;") == "19.00"
    print("Dos ediciones: espera observada, segunda cabecera y pasos confirmados juntos.")

    with sesion("rvz-etapa2-baja-a") as a, sesion("rvz-etapa2-baja-b") as b:
        enviar(a, f"DELETE FROM public.paso_itinerario WHERE {CONDICION} AND nro_orden_secuencia=2; SELECT 'lista';")
        assert a.stdout.readline().strip() == "lista"
        enviar(b, f"DELETE FROM public.paso_itinerario WHERE {CONDICION} AND nro_orden_secuencia=1; "
                  f"UPDATE public.paso_itinerario SET nro_orden_secuencia=1 "
                  f"WHERE {CONDICION} AND nro_orden_secuencia=2; COMMIT; \\q")
        esperar_bloqueo("rvz-etapa2-baja-b")
        enviar(a, "COMMIT; \\q")
        terminar(a)
        terminar(b, 3, "ch_chk_ruta_secuencia")
    assert sql(f"SELECT nro_orden_secuencia FROM public.paso_itinerario WHERE {CONDICION};") == "1"
    print("Dos bajas de hijos distintos: espera observada, segunda transacción rechazada con ch_chk_ruta_secuencia.")

    with sesion("rvz-etapa2-baja-padre-a") as a, sesion("rvz-etapa2-baja-padre-b") as b:
        llamada = f"CALL public.ch_sp_eliminar_ruta({CLAVE},'fijas',NULL,NULL);"
        enviar(a, llamada + " SELECT 'lista';")
        assert a.stdout.readline().strip() == "t"
        assert a.stdout.readline().strip() == "lista"
        enviar(b, llamada + " COMMIT; \\q")
        esperar_bloqueo("rvz-etapa2-baja-padre-b")
        enviar(a, "COMMIT; \\q")
        terminar(a)
        assert terminar(b) == "f"
    print("Dos bajas de la misma ruta: una elimina el agregado y la segunda obtiene ausente.")
finally:
    sql(f"CALL public.ch_sp_eliminar_ruta({CLAVE},'fijas',NULL,NULL);")
