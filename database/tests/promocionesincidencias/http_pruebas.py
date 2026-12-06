"""Sesiones y aserciones HTTP compartidas por las pruebas de promociones."""
from http.cookiejar import CookieJar
import json
import os
from urllib.error import HTTPError
from urllib.parse import quote
from urllib.request import build_opener, HTTPCookieProcessor, Request

BASE = os.getenv("RVZ_API_URL", "http://127.0.0.1:8083") + "/api/v1"
RUTA = "/experiencias"


def navegador():
    return build_opener(HTTPCookieProcessor(CookieJar()))


def pedir(cliente, metodo, ruta, esperado, datos=None, origen=True):
    headers = {"X-RVZ-Write": "1"} if origen else {}
    if datos is not None:
        headers["Content-Type"] = "application/json"
    request = Request(BASE + ruta, method=metodo, headers=headers,
                      data=None if datos is None else json.dumps(datos).encode())
    try:
        respuesta = cliente.open(request, timeout=10)
    except HTTPError as error:
        respuesta = error
    with respuesta:
        cuerpo = respuesta.read()
        assert respuesta.status == esperado, (metodo, ruta, esperado, respuesta.status, cuerpo.decode())
        return json.loads(cuerpo) if cuerpo else None


def iniciar(identificador, variable, licencia=None):
    cliente = navegador()
    datos = {"identificador": identificador, "contrasena": os.environ[variable]}
    if licencia:
        datos["codigoLicencia"] = licencia
    pedir(cliente, "POST", "/sesion", 200, datos)
    return cliente


def recurso(clave):
    return RUTA + "/" + quote(clave["titulo"], safe="") + "/" + clave["fechaActivacion"]
