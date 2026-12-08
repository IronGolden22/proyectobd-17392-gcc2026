"""Prueba HTTP contra Spring real, directamente o mediante el proxy Angular."""
import json
import os
import urllib.error
import urllib.request
from http.cookiejar import CookieJar

BASE = os.getenv("RVZ_TEST_URL", "http://127.0.0.1:8081") + "/api/v1"
publico = urllib.request.build_opener()


def pedir(cliente, metodo, ruta, esperado, datos=None, cabecera=True):
    encabezados = {"Content-Type": "application/json"}
    if cabecera:
        encabezados["X-RVZ-Write"] = "1"
    solicitud = urllib.request.Request(
        BASE + ruta, data=json.dumps(datos).encode() if datos is not None else None,
        headers=encabezados, method=metodo,
    )
    try:
        respuesta = cliente.open(solicitud, timeout=5)
    except urllib.error.HTTPError as error:
        respuesta = error
    with respuesta:
        texto = respuesta.read()
        assert respuesta.code == esperado, (metodo, ruta, respuesta.code, texto)
        return (json.loads(texto) if texto else None), respuesta.headers


def iniciar(identificador, variable):
    cliente = urllib.request.build_opener(urllib.request.HTTPCookieProcessor(CookieJar()))
    pedir(cliente, "POST", "/sesion", 200,
          {"identificador": identificador, "contrasena": os.environ[variable]})
    return cliente


via = {"codigoVia": "PRUEBA-HTTP", "nombreVia": "  Caminería de prueba en La Pastora  ",
       "tipoVia": "camineria", "condicionTerreno": "Escalinatas con pasamanos",
       "desnivelPendiente3d": 8.50, "estadoVia": "habilitada", "modos": ["a pie"]}
ruta = "/vias/PRUEBA-HTTP"
pedir(publico, "POST", "/vias", 401, via)
operador = iniciar("G-20009876-1", "RVZ_TEST_OPERADOR_CLAVE")
visitante = iniciar("V-28451902", "RVZ_TEST_VISITANTE_CLAVE")
pedir(visitante, "POST", "/vias", 403, via)
pedir(operador, "POST", "/vias", 403, via, cabecera=False)
creada, headers = pedir(operador, "POST", "/vias", 201, via)
assert headers["Location"].endswith(ruta)
assert creada["nombreVia"] == via["nombreVia"].strip()
try:
    pedir(operador, "POST", "/vias", 409, via)
    pedir(operador, "PUT", ruta, 422, via | {"modos": ["a pie", "z inválido"]})
    assert pedir(publico, "GET", ruta, 200)[0] == creada
    editada, _ = pedir(operador, "PUT", ruta, 200, via | {"modos": ["bicicleta", "a pie"]})
    assert editada["modos"] == ["a pie", "bicicleta"]
    assert pedir(publico, "GET", ruta, 200)[0] == editada
    pedir(operador, "PUT", ruta, 400, via | {"codigoVia": "CLAVE-DISTINTA"})
    pedir(operador, "DELETE", "/vias/VIA-CCS-03", 409)
    pagina, _ = pedir(publico, "GET", "/vias?size=1&q=Pastora&sort=nombreVia,desc", 200)
    assert pagina == {"items": [editada], "totalElements": 1, "page": 0, "size": 1}
    vacia, _ = pedir(publico, "GET", "/vias?page=999&size=1", 200)
    assert vacia["items"] == [] and vacia["totalElements"] >= 9
    pedir(publico, "GET", "/vias?sort=invalido,asc", 400)
    assert pedir(publico, "GET", "/trayectos/puntos?size=2&q=Capitolio", 200)[0]["items"]
finally:
    pedir(operador, "DELETE", ruta, 204)
pedir(publico, "GET", ruta, 404)
pedir(operador, "PUT", ruta, 404, via)
pedir(operador, "DELETE", ruta, 404)

clave = {"estado": "Distrito Capital", "municipio": "Libertador", "parroquia": "Catedral"}
pasos = [
    {"orden": 1, "codigoVia": "VIA-CCS-01", "tiempoEstanciaMin": 5,
     "hito": clave | {"nombreHito": "Plaza Bolívar de Caracas"}},
    {"orden": 2, "codigoVia": "VIA-CCS-01", "tiempoEstanciaMin": 10,
     "hito": clave | {"nombreHito": "Estatua Ecuestre del Libertador"}},
]
url = "/trayectos/estimacion"
resultado, _ = pedir(publico, "POST", url, 200, {"modo": "a pie", "pasos": pasos})
assert resultado["minutosTotal"] == 15.06
assert resultado["segmentos"][0]["distancia3dM"] == 4.5
assert resultado["segmentos"][0]["conexionVerificada"] is False
resultado, _ = pedir(publico, "POST", url, 200, {"modo": "a pie",
    "pasos": [pasos[0], pasos[1] | {"codigoVia": "VIA-CCS-04"}]})
assert resultado["minutosMarcha"] is None
assert resultado["segmentos"][0]["estadoDestino"] == "VIA_CERRADA"
pedir(publico, "POST", url, 422, {"modo": "bicicleta", "pasos": [pasos[0], pasos[1] | {"orden": 3}]})
print("HTTP: 401/403, CRUD 201/200/204/404, rollback 422, duplicado/FK 409, páginas y estimación verificados.")
