"""Ejecuta el contrato HTTP contra Spring 8083 o mediante el proxy Angular 4203."""
from copy import deepcopy
from datetime import datetime, timedelta
from http.cookiejar import CookieJar
import json
import os
from urllib.error import HTTPError
from urllib.parse import quote, urlencode
from urllib.request import build_opener, HTTPCookieProcessor, Request
from uuid import uuid4
from zoneinfo import ZoneInfo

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


anonimo = navegador()
pedir(anonimo, "GET", RUTA, 401)
comercio = iniciar("J-40123456-7", "RVZ_COMERCIO_CLAVE")
guia = iniciar("RTN-CCS-1042", "RVZ_GUIA_CLAVE", "LIC-MINTUR-881")
tercero = iniciar("J-50987654-3", "RVZ_TERCERO_CLAVE")
hoy = datetime.now(ZoneInfo("America/Caracas")).date()
token = uuid4().hex[:10]
clave = {"titulo": "Recorrido Catedral QA " + token, "fechaActivacion": (hoy - timedelta(days=1)).isoformat()}
hito = {"estado": "Distrito Capital", "municipio": "Libertador", "parroquia": "Catedral",
        "nombreHito": "Plaza Bolívar de Caracas"}
entrada = {
    "clave": clave, "fechaVencimiento": (hoy + timedelta(days=10)).isoformat(),
    "descripcion": "Visita de interpretación y degustación en San Jacinto.", "precioBase": "215.45",
    "porcentaje": "0", "cupo": 1, "codigo": f" prueba-{token} ",
    "rifComercio": "J-40123456-7", "guia": {"nroRtn": "RTN-CCS-1042", "codLicencia": "LIC-MINTUR-881"},
    "ruta": {"estadoOrigen": "Distrito Capital", "municipioOrigen": "Libertador",
             "nombreRuta": "Catedral y cacao en San Jacinto"}, "hitos": [hito],
}
guiada = deepcopy(entrada)
guiada["clave"]["titulo"] += " guía"
guiada["codigo"] = None
creadas = []
try:
    pedir(comercio, "POST", RUTA, 403, entrada, origen=False)
    pedir(tercero, "POST", RUTA, 403, entrada)
    pedir(guia, "POST", RUTA, 403, {**entrada, "rifComercio": "J-50987654-3"})
    protegida = {"titulo": "Combo Bolívar y Cacao Mantuanos", "fechaActivacion": "2026-11-01"}
    pedir(comercio, "DELETE", recurso(protegida), 409)
    pedir(comercio, "POST", RUTA, 201, entrada)
    creadas.append((comercio, clave))
    pedir(guia, "POST", RUTA, 201, guiada)
    creadas.append((guia, guiada["clave"]))
    detalle = pedir(guia, "GET", recurso(clave), 200)
    assert detalle["precioBase"] == "215.45" and detalle["codigo"] == f"PRUEBA-{token.upper()}"
    assert detalle["hitos"] == [hito] and detalle["gestionable"] and detalle["ofertable"]
    assert pedir(tercero, "GET", recurso(clave), 200)["codigo"] is None
    pedir(tercero, "PUT", recurso(clave), 403, entrada)
    pedir(tercero, "DELETE", recurso(clave), 403)
    pedir(comercio, "POST", RUTA, 409, entrada)

    nueva = {**entrada, "porcentaje": "100", "precioBase": "0"}
    pedir(guia, "PUT", recurso(clave), 200, nueva)
    assert pedir(comercio, "GET", recurso(clave), 200)["porcentaje"] == "100.00"

    for cambios in (
        {"fechaVencimiento": clave["fechaActivacion"]},
        {"fechaVencimiento": (hoy - timedelta(days=2)).isoformat()},
        {"cupo": 0}, {"precioBase": "-1"}, {"porcentaje": "-1"},
        {"porcentaje": "101"}, {"codigo": "   "}, {"hitos": []},
        {"hitos": [hito, {**hito, "nombreHito": "Monumento imposible"}]},
        {"guia": {"nroRtn": "RTN-MIR-2075", "codLicencia": "LIC-MINTUR-914"}},
        {"hitos": [hito, {"estado": "Distrito Capital", "municipio": "Libertador",
                          "parroquia": "Altagracia", "nombreHito": "Panteón Nacional"}]},
    ):
        estado = 409 if "guia" in cambios or "Monumento imposible" in str(cambios) else 422
        pedir(comercio, "PUT", recurso(clave), estado, {**entrada, **cambios})
    assert pedir(comercio, "GET", recurso(clave), 200)["hitos"] == [hito]
    assert pedir(comercio, "GET", recurso(clave), 200)["porcentaje"] == "100.00"

    pagina = dict(q=token, size=1, sort="precioBase,asc", mias="true")
    resultados = [
        pedir(comercio, "GET", RUTA + "?" + urlencode({**pagina, "page": i}), 200)
        for i in range(3)
    ]
    assert all(r["totalElements"] == 2 for r in resultados)
    assert resultados[0]["items"][0]["clave"] == clave and resultados[2]["items"] == []
    pedir(comercio, "GET", RUTA + "?size=101", 400)
    pedir(comercio, "GET", RUTA + "?sort=invalido,asc", 400)
finally:
    for cliente, identificador in reversed(creadas):
        pedir(cliente, "DELETE", recurso(identificador), 204)
        pedir(cliente, "GET", recurso(identificador), 404)

print("API etapa 1: altas por ambos perfiles, titularidad, detalle, edición, baja, rollback, reglas y paginación correctos.")
