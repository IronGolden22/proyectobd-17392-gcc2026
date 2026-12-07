"""Dos inicios de alta sobre la misma PK. Ejecutar en la base aislada vía PG*."""
import os
import subprocess
import time

PSQL = ['psql', '-XqAt', '-v', 'ON_ERROR_STOP=1', '-v', 'VERBOSITY=verbose']
CLAVE = "'Sucre','Sucre','Santa Inés','Castillo San Antonio de la Eminencia','AR-CASA-NATAL-PATIO-01'"
ALTA = f"CALL public.ch_sp_guardar_anclaje_ra({CLAVE},10.464446,-64.171108,2,270,0,15,50,1,true,null);"
DETALLE = f"SELECT count(*) FROM public.ch_fn_ra_detalle({CLAVE});"
BAJA = f"CALL public.ch_sp_eliminar_anclaje_ra({CLAVE});"


def sql(comando):
    return subprocess.check_output(PSQL + ['-c', comando], text=True, timeout=8).strip()


def main():
    assert sql(DETALLE) == '0', 'La clave de prueba debe estar libre.'
    with subprocess.Popen(PSQL, stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True) as primera:
        primera.stdin.write("BEGIN; SET LOCAL idle_in_transaction_session_timeout = '15s';\n"
                            + ALTA + "\nSELECT 'alta_pendiente';\n")
        primera.stdin.flush()
        assert primera.stdout.readline().strip() == 'alta_pendiente'
        assert sql(DETALLE) == '0', 'La fila sin commit debe estar oculta.'
        with subprocess.Popen(PSQL + ['-c', ALTA], stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                              text=True, env={**os.environ, 'PGAPPNAME': 'rvz-ra-segunda'}) as segunda:
            try:
                for _ in range(40):
                    en_espera = sql("""
                        SELECT count(*) FROM pg_stat_activity
                        WHERE application_name = 'rvz-ra-segunda' AND wait_event_type = 'Lock'
                        """)
                    if en_espera == '1':
                        break
                    time.sleep(0.1)
                else:
                    raise AssertionError('La sesión competidora debe esperar por la clave.')
                primera.communicate('COMMIT;\n', timeout=5)
                assert primera.returncode == 0
                _, error = segunda.communicate(timeout=5)
                assert segunda.returncode != 0 and '23505' in error, error
                assert sql(DETALLE) == '1'
                print('OK READ COMMITTED: espera por PK, commit visible y segundo alta rechazada con 23505.')
            finally:
                if primera.poll() is None:
                    primera.communicate('ROLLBACK;\n', timeout=5)
                if sql(DETALLE) == '1':
                    sql(BAJA)


if __name__ == '__main__':
    main()
