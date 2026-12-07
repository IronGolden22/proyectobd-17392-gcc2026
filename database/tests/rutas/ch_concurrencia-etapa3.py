"""Prueba carreras de cierre, alta y reactivación sobre una vía de prueba."""
import os
import subprocess
import time
from contextlib import contextmanager

if not os.environ.get("PGDATABASE"):
    raise SystemExit("Define PGDATABASE con la base desechable de pruebas.")

PSQL = ["psql", "-X", "-qAt", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
VIA = "PRUEBA-CARRERA-TRANSBORDO"
CIERRE = f"UPDATE public.via SET estado_via='cierre total por mantenimiento' WHERE codigo_via='{VIA}';"
APERTURA = f"UPDATE public.via SET estado_via='habilitada' WHERE codigo_via='{VIA}';"


def alta(codigo, estado="activa"):
    return (f"CALL public.ch_sp_guardar_parada(ROW('{codigo}','Parada del casco de prueba','autobus superficial',10,"
            f"'Rampa de acceso',10.5054,-66.9162,902,'06:00','20:00','{estado}',8,50,"
            f"true,true,false,false,false,'{VIA}')::public.parada_transporte,'[]',true,NULL);")


def sql(texto):
    return subprocess.run(PSQL, input=texto + "\n", capture_output=True,
                          text=True, check=True, timeout=12).stdout.strip()


@contextmanager
def sesion(nombre, nivel="READ COMMITTED"):
    proceso = subprocess.Popen(PSQL, stdin=subprocess.PIPE, stdout=subprocess.PIPE,
                               stderr=subprocess.PIPE, text=True)
    try:
        enviar(proceso, f"\\set VERBOSITY verbose\nSET application_name='{nombre}'; "
                        f"SET statement_timeout='10s'; BEGIN ISOLATION LEVEL {nivel};")
        yield proceso
    finally:
        if proceso.poll() is None:
            proceso.terminate()
            proceso.communicate(timeout=5)


def enviar(proceso, sentencia):
    proceso.stdin.write(sentencia + "\n")
    proceso.stdin.flush()


def terminar(proceso, codigo=0, fragmento=None):
    salida, error = proceso.communicate(timeout=12)
    assert proceso.returncode == codigo, (proceso.returncode, salida, error)
    if fragmento:
        assert fragmento in error, error


def esperar(nombre):
    for _ in range(40):
        if sql(f"SELECT wait_event_type FROM pg_stat_activity WHERE application_name='{nombre}'") == "Lock":
            return
        time.sleep(0.1)
    raise AssertionError(f"{nombre} no esperó el bloqueo de la vía")


sql(f"""CALL public.ch_sp_guardar_via('{VIA}','Tramo temporal de prueba','avenida','Asfalto',0,
    'habilitada','["a pie"]',true,NULL);""")
try:
    with sesion("transporte-alta-primera") as a, sesion("transporte-cierre-segundo") as b:
        enviar(a, alta("PRUEBA-ALTA-PRIMERA"))
        assert a.stdout.readline().strip() == "PRUEBA-ALTA-PRIMERA"
        enviar(b, CIERRE + " COMMIT; \\q")
        esperar("transporte-cierre-segundo")
        enviar(a, "COMMIT; \\q")
        terminar(a)
        terminar(b)
    assert sql("SELECT estado_disponib FROM public.parada_transporte WHERE codigo_terminal='PRUEBA-ALTA-PRIMERA'") == "fuera de servicio"
    print("Alta antes de cierre: el cierre esperó y desactivó la parada recién confirmada.")

    sql(APERTURA + alta("PRUEBA-REACTIVAR", "en mantenimiento"))
    with sesion("transporte-cierre-primero") as a, sesion("transporte-alta-segunda") as b:
        enviar(a, CIERRE + " SELECT 'lista';")
        assert a.stdout.readline().strip() == "lista"
        enviar(b, alta("PRUEBA-ALTA-SEGUNDA") + " COMMIT; \\q")
        esperar("transporte-alta-segunda")
        directa = subprocess.run(PSQL, text=True, capture_output=True, timeout=8,
            input="\\set VERBOSITY verbose\nUPDATE public.parada_transporte SET estado_disponib='activa' "
                  "WHERE codigo_terminal='PRUEBA-REACTIVAR';\n")
        assert directa.returncode == 3 and "55P03" in directa.stderr, directa.stderr
        enviar(a, "COMMIT; \\q")
        terminar(a)
        terminar(b, 3, "VIA_CERRADA")
    assert sql("SELECT count(*) FROM public.parada_transporte WHERE codigo_terminal='PRUEBA-ALTA-SEGUNDA'") == "0"
    assert sql("SELECT estado_disponib FROM public.parada_transporte WHERE codigo_terminal='PRUEBA-REACTIVAR'") == "en mantenimiento"
    print("Cierre antes de alta: el alta esperó y se rechazó. La reactivación directa concurrente dio 55P03.")

    sql(APERTURA)
    with sesion("transporte-repetible", "REPEATABLE READ") as a:
        enviar(a, f"SELECT estado_via FROM public.via WHERE codigo_via='{VIA}';")
        assert a.stdout.readline().strip() == "habilitada"
        assert sql(alta("PRUEBA-ALTA-REPETIBLE")) == "PRUEBA-ALTA-REPETIBLE"
        enviar(a, CIERRE + " COMMIT; \\q")
        terminar(a, 3, "40001")
    assert sql("SELECT public.ch_fn_parada_disponible_transbordo('PRUEBA-ALTA-REPETIBLE')") == "t"
    print("REPEATABLE READ: 40001 impidió cerrar con una instantánea anterior al alta.")

    clave_ruta = "'Distrito Capital','Libertador','PRUEBA-CIERRE-ITINERARIO'"
    guardar_ruta = (f"CALL public.ch_sp_guardar_ruta_fija({clave_ruta},15,'09:00','bajo',"
        "'Circuito de prueba','2026-10-12','Paso con vía adyacente distinta',"
        """'[{"orden":1,"codigoVia":"VIA-CCS-01","codigoTerminal":"PRUEBA-ALTA-REPETIBLE", """
        """"tiempoEstanciaMin":5}]',true,NULL);""")
    eliminar_ruta = f"CALL public.ch_sp_eliminar_ruta({clave_ruta},'fijas',NULL,NULL);"
    try:
        with sesion("transporte-cierre-ruta") as a, sesion("transporte-ruta-segunda") as b:
            enviar(a, CIERRE + " SELECT 'lista';")
            assert a.stdout.readline().strip() == "lista"
            enviar(b, guardar_ruta + " COMMIT; \\q")
            esperar("transporte-ruta-segunda")
            enviar(a, "COMMIT; \\q")
            terminar(a)
            terminar(b, 3, "PARADA_INDISPONIBLE")
        assert sql(f"SELECT count(*) FROM public.ch_fn_detalle_ruta('fijas',NULL,{clave_ruta});") == "0"
        print("Cierre antes de guardar itinerario: el COMMIT esperó y revirtió la nueva ruta.")

        sql(APERTURA + "UPDATE public.parada_transporte SET estado_disponib='activa' "
                       "WHERE codigo_terminal='PRUEBA-ALTA-REPETIBLE';")
        with sesion("transporte-ruta-primera") as a, sesion("transporte-cierre-despues-ruta") as b:
            enviar(a, guardar_ruta + " SET CONSTRAINTS ALL IMMEDIATE; SELECT 'lista';")
            assert a.stdout.readline().strip() == "t"
            assert a.stdout.readline().strip() == "lista"
            enviar(b, CIERRE + " COMMIT; \\q")
            esperar("transporte-cierre-despues-ruta")
            enviar(a, "COMMIT; \\q")
            terminar(a)
            terminar(b)
        assert sql(f"SELECT resultado->>'disponible' FROM public.ch_fn_detalle_ruta('fijas',NULL,{clave_ruta});") == "false"
        print("Itinerario antes del cierre: la ruta se conservó y quedó marcada como indisponible.")
    finally:
        sql(eliminar_ruta)

finally:
    sql(f"DELETE FROM public.parada_transporte WHERE codigo_via='{VIA}'; DELETE FROM public.via WHERE codigo_via='{VIA}';")
