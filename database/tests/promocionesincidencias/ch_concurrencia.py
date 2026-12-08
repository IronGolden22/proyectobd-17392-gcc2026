"""Prueba dos carreras desde sesiones psql en la BD desechable de A3."""
import os
import subprocess
import time

if not os.environ.get("PGDATABASE"):
    raise SystemExit("Define PGDATABASE con la base desechable de pruebas.")

PSQL = ["psql", "-X", "-qAt", "-v", "ON_ERROR_STOP=1", "-v", "VERBOSITY=verbose"]
TITULO = "titulo_experiencia = 'Cata de Barlovento en San Jacinto'"
HITO = "nombre_hito = 'Plaza Bolívar de Caracas'"


def sql(texto):
    return subprocess.check_output(PSQL + ["-c", texto], text=True).strip()


def carrera(primera, segunda, error):
    with subprocess.Popen(PSQL, text=True, stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE) as a:
        a.stdin.write(f"BEGIN; {primera};\nSELECT 'lista';\n")
        a.stdin.flush()
        assert a.stdout.readline().strip() == "lista"
        with subprocess.Popen(
            PSQL + ["-c", f"SET lock_timeout='6s'; BEGIN; {segunda}; COMMIT;"],
            env={**os.environ, "PGAPPNAME": "rvz-a3-carrera-b"},
            stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True
        ) as b:
            try:
                for _ in range(25):
                    if sql("SELECT count(*) FROM pg_stat_activity WHERE "
                           "application_name='rvz-a3-carrera-b' AND wait_event_type='Lock'") == "1":
                        break
                    time.sleep(.1)
                else:
                    raise AssertionError("La sesión B no esperó el bloqueo")
                a.stdin.write("COMMIT;\n")
                a.stdin.close()
                assert a.wait(timeout=8) == 0
                _, stderr = b.communicate(timeout=8)
                assert b.returncode != 0 and error in stderr, stderr
            finally:
                if a.poll() is None:
                    a.terminate()
    print(f"Sesión B bloqueada y rechazada por {error}", flush=True)


faltante = f"DELETE FROM experiencia_incluye_hito WHERE {TITULO} AND {HITO}"
try:
    carrera(faltante, f"DELETE FROM experiencia_incluye_hito WHERE {TITULO} AND NOT ({HITO})",
            "ch_chk_exp_minimo_hitos")
    assert sql(f"SELECT count(*) FROM experiencia_incluye_hito WHERE {TITULO}") == "1"
finally:
    sql(f"""INSERT INTO experiencia_incluye_hito
        SELECT titulo_experiencia, fecha_activacion, 'Distrito Capital','Libertador','Catedral','Plaza Bolívar de Caracas'
        FROM experiencia_promocional WHERE {TITULO} ON CONFLICT DO NOTHING""")

try:
    carrera(f"UPDATE experiencia_promocional SET codigo_promocional=' ejemplo-a3 ' WHERE {TITULO}",
            "UPDATE experiencia_promocional SET codigo_promocional='EJEMPLO-A3' "
            "WHERE titulo_experiencia='Combo Bolívar y Cacao Mantuanos'", "uq_exp_codigo_promocional")
    assert sql("SELECT count(*) FROM experiencia_promocional WHERE codigo_promocional='EJEMPLO-A3'") == "1"
finally:
    sql(f"UPDATE experiencia_promocional SET codigo_promocional='CACAO-SAN-JACINTO' WHERE {TITULO}")

# La futura transacción toma el bloqueo y vuelve a consultar en una sentencia posterior.
try:
    carrera(f"UPDATE experiencia_promocional SET codigo_promocional='CACAO-RENOVADO' WHERE {TITULO}",
            "SELECT public.ch_fn_bloquear_promociones(); "
            "SELECT c.total FROM experiencia_promocional e CROSS JOIN LATERAL "
            "public.ch_fn_cotizar_experiencia(e.titulo_experiencia, e.fecha_activacion, 1, "
            "(statement_timestamp() AT TIME ZONE 'America/Caracas')::date, 'CACAO-SAN-JACINTO') c "
            f"WHERE e.{TITULO}", "RV030")
finally:
    sql(f"UPDATE experiencia_promocional SET codigo_promocional='CACAO-SAN-JACINTO' WHERE {TITULO}")
