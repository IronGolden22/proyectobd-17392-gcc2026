#!/usr/bin/env bash
set -euo pipefail
: "${PGDATABASE:?Define PGDATABASE con la base desechable de pruebas}"
db=(psql -X -v ON_ERROR_STOP=1)

"${db[@]}" <<'SQL'
CALL public.ch_sp_guardar_via('PRUEBA-CARRERA', 'Concurrencia', 'calle', 'Asfalto', 0,
    'habilitada', '["a pie"]', true, NULL);
SQL

# La primera conexión avisa después de tomar el bloqueo de la vía.
coproc PRIMERA { "${db[@]}" -qAt; }
pid=$PRIMERA_PID
primera_entrada=${PRIMERA[1]}
primera_salida=${PRIMERA[0]}
printf '%s\n' "BEGIN;"     "CALL public.ch_sp_guardar_via('PRUEBA-CARRERA','Primera','calle','Asfalto',1,'habilitada','[\"bicicleta\"]',false,NULL);"     "SELECT 'BLOQUEADA';" >&"$primera_entrada"
read -r -t 5 -u "$primera_salida" salida
test "$salida" = PRUEBA-CARRERA
read -r -t 5 -u "$primera_salida" salida
test "$salida" = BLOQUEADA

# El fallo 55P03 demuestra que la segunda conexión espera el mismo padre.
segunda="CALL public.ch_sp_guardar_via('PRUEBA-CARRERA','Segunda','calle','Asfalto',2,'habilitada','[\"vehiculo adaptado\"]',false,NULL);"
if mensaje=$("${db[@]}" 2>&1 <<SQL
\\set VERBOSITY verbose
SET lock_timeout = '250ms';
$segunda
SQL
); then
    printf '%s\n' 'La segunda edición no esperó el bloqueo' >&2
    exit 1
fi
[[ "$mensaje" == *55P03* ]]
printf '%s\n' "COMMIT;" "\\q" >&"$primera_entrada"
wait "$pid"

"${db[@]}" <<SQL
$segunda
DO \$\$
BEGIN
    PERFORM FROM public.ch_fn_detalle_via('PRUEBA-CARRERA')
        WHERE "nombreVia" = 'Segunda' AND modos = ARRAY['vehiculo adaptado'];
    IF NOT FOUND THEN
        RAISE EXCEPTION 'La cabecera y los modos de la segunda edición quedaron mezclados';
    END IF;
END
\$\$;
CALL public.ch_sp_eliminar_via('PRUEBA-CARRERA', NULL);
SQL
printf '%s\n' 'Dos sesiones: bloqueo 55P03, COMMIT y segunda edición completa.'
