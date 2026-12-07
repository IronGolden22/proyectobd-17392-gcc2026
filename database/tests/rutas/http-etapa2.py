"""Prueba de contratos de itinerarios sobre PostgreSQL real."""
import json
import os
import urllib.error
import urllib.request
from http.cookiejar import CookieJar
from urllib.parse import quote, urlencode

BASE = os.getenv("RVZ_TEST_URL", "http://127.0.0.1:8081") + "/api/v1/rutas"
PUBLICO = urllib.request.build_opener()


def pedir(cliente, metodo, ruta, esperado, datos=None, cabecera=True):
    encabezados = {"Content-Type": "application/json"}
    if cabecera:
        encabezados["X-RVZ-Write"] = "1"
    solicitud = urllib.request.Request(
        (BASE.removesuffix("/rutas") + ruta if ruta == "/sesion" else BASE + ruta), data=json.dumps(datos).encode() if datos is not None else None,
        headers=encabezados, method=metodo,
    )
    try:
        respuesta = cliente.open(solicitud, timeout=8)
    except urllib.error.HTTPError as error:
        respuesta = error
    with respuesta:
        texto = respuesta.read()
        assert respuesta.code == esperado, (metodo, ruta, respuesta.code, texto.decode())
        return (json.loads(texto) if texto else None), respuesta.headers


def iniciar(identificador, variable):
    cliente = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(CookieJar()))
    pedir(cliente, "POST", "/sesion", 200,
          {"identificador": identificador, "contrasena": os.environ[variable]})
    return cliente


def segmento(clave):
    return "/" + "/".join(quote(clave[k], safe="") for k in ("estadoOrigen", "municipioOrigen", "nombreRuta"))


capital = {"estadoOrigen": "Distrito Capital", "municipioOrigen": "Libertador"}
clave = capital | {"nombreRuta": "Circuito de prueba Catedral"}
clave_dinamica = capital | {"nombreRuta": "Paseo de prueba Catedral"}
clave_historial = capital | {"nombreRuta": "Ruta Histórica Libertadora"}
hito = {"estado": "Distrito Capital", "municipio": "Libertador", "parroquia": "Catedral",
        "nombreHito": "Plaza Bolívar de Caracas"}
pasos = [{"orden": 1, "codigoVia": "VIA-CCS-03", "codigoTerminal": "TERM-CCS-CAP", "tiempoEstanciaMin": 5},
         {"orden": 2, "codigoVia": "VIA-CCS-01", "hito": hito, "tiempoEstanciaMin": 10}]
campos = {"duracionEstimada": 25, "mejorHoraInicio": "09:00:00", "nivelDificultad": "bajo",
          "categoriaTematica": "Patrimonio", "pasos": pasos}
fija = campos | {"clave": clave, "fechaCuraduria": "2026-10-12", "resenaExperto": "Circuito de Catedral."}
dinamica = campos | {"clave": clave_dinamica, "preferenciaTransporte": "vehiculo adaptado"}
detalle_fijo = "/fijas" + segmento(clave)
detalle_dinamico = "/dinamicas" + segmento(clave_dinamica)

admin = iniciar("G-20001234-5", "RVZ_TEST_ADMIN_CLAVE")
visitante = iniciar("V-28451902", "RVZ_TEST_VISITANTE_CLAVE")
otro = iniciar("V-30821466", "RVZ_TEST_OTRO_CLAVE")
pedir(PUBLICO, "GET", "/dinamicas", 401)
pedir(admin, "GET", "/dinamicas", 403)
pedir(visitante, "POST", "/fijas", 403, fija)
pedir(PUBLICO, "POST", "/fijas", 401, fija)
pedir(admin, "POST", "/fijas", 403, fija, cabecera=False)
pedir(PUBLICO, "GET", "/fijas?page=invalido", 400)
assert pedir(PUBLICO, "GET", "/origenes?q=Libertador&size=1", 200)[0]["totalElements"] >= 2
historial, _ = pedir(PUBLICO, "GET", segmento(clave_historial) + "/historial", 200)
assert historial["totalElements"] > 0 and "cedulaPasaporte" not in historial["items"][0]
assert historial["items"][0]["fechaInicio"].endswith("Z")
pedir(admin, "DELETE", "/fijas" + segmento(clave_historial), 409)

fija_con_espacios = fija | {"clave": clave | {"nombreRuta": "  " + clave["nombreRuta"] + "\t"}}
creada, headers = pedir(admin, "POST", "/fijas", 201, fija_con_espacios)
assert creada["nombreRuta"] == clave["nombreRuta"]
assert headers["Location"].endswith(detalle_fijo), headers["Location"]
try:
    assert pedir(PUBLICO, "GET", detalle_fijo, 200)[0] == creada
    pedir(admin, "POST", "/fijas", 409, fija)
    pedir(admin, "POST", "/fijas", 409, fija_con_espacios)
    pedir(admin, "POST", "/fijas", 400, fija | {"clave": clave | {"nombreRuta": "Control\tdentro"}})
    pedir(admin, "PUT", detalle_fijo, 400, fija | {"clave": clave | {"nombreRuta": "Otra ruta"}})
    rechazada = fija | {"duracionEstimada": 100, "pasos": [pasos[0], pasos[1] | {"orden": 3}]}
    pedir(admin, "PUT", detalle_fijo, 422, rechazada)
    assert pedir(PUBLICO, "GET", detalle_fijo, 200)[0] == creada
    editada, _ = pedir(admin, "PUT", detalle_fijo, 200, fija_con_espacios | {
        "duracionEstimada": 33, "pasos": [pasos[1] | {"orden": 1}, pasos[0] | {"orden": 2}]})
    assert editada["pasos"][0]["codigoVia"] == "VIA-CCS-01"
    assert editada["duracionEstimada"] == 33
    consulta = urlencode({"q": clave["nombreRuta"], "size": 1, "sort": "duracionEstimada,desc"})
    pagina, _ = pedir(PUBLICO, "GET", "/fijas?" + consulta, 200)
    assert pagina["totalElements"] == 1 and pagina["items"][0]["nombreRuta"] == clave["nombreRuta"]
finally:
    pedir(admin, "DELETE", detalle_fijo, 204)
pedir(PUBLICO, "GET", detalle_fijo, 404)

creada, _ = pedir(visitante, "POST", "/dinamicas", 201, dinamica | {"cedulaPasaporteCreador": "V-30821466"})
try:
    assert creada["fechaGeneracion"].endswith("Z")
    pedir(visitante, "POST", "/dinamicas", 409,
          dinamica | {"clave": clave_dinamica | {"nombreRuta": clave_dinamica["nombreRuta"] + "\t"}})
    assert pedir(visitante, "GET", detalle_dinamico, 200)[0] == creada
    assert pedir(otro, "GET", "/dinamicas?" + urlencode({"q": clave_dinamica["nombreRuta"]}), 200)[0]["items"] == []
    pedir(otro, "GET", detalle_dinamico, 403)
    pedir(otro, "PUT", detalle_dinamico, 403, dinamica)
    pedir(otro, "DELETE", detalle_dinamico, 403)
    pedir(otro, "GET", segmento(clave_dinamica) + "/historial", 403)
    pedir(PUBLICO, "GET", segmento(clave_dinamica) + "/historial", 401)
    error, _ = pedir(visitante, "PUT", detalle_dinamico, 422, dinamica | {
        "pasos": [pasos[0], pasos[1] | {"codigoVia": "VIA-CCS-02"}]})
    assert error["code"] == "MODO_INCOMPATIBLE", error
    error, _ = pedir(visitante, "PUT", detalle_dinamico, 409, dinamica | {
        "pasos": [pasos[0], pasos[1] | {"codigoVia": "VIA-CCS-04"}]})
    assert error["code"] == "VIA_CERRADA", error
    assert pedir(visitante, "GET", detalle_dinamico, 200)[0] == creada
    editada, _ = pedir(visitante, "PUT", detalle_dinamico, 200, dinamica | {
        "duracionEstimada": 30, "pasos": [pasos[1] | {"orden": 1}, pasos[0] | {"orden": 2}]})
    assert editada["pasos"][0]["codigoVia"] == "VIA-CCS-01"
finally:
    pedir(visitante, "DELETE", detalle_dinamico, 204)
pedir(visitante, "GET", detalle_dinamico, 404)
print("HTTP HU-15/HU-16: permisos, persistencia, titularidad, historial, reordenamiento y rollback.")
