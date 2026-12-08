"""Verifica registro, privacidad y folios concurrentes en el entorno A3."""
from concurrent.futures import ThreadPoolExecutor
from urllib.parse import urlencode
from uuid import uuid4

from http_pruebas import iniciar, navegador, pedir

URL = "/incidencias"
token = "HU28 QA " + uuid4().hex[:12]
visitante = iniciar("V-28451902", "RVZ_VISITANTE_CLAVE")
guia = iniciar("RTN-CCS-1042", "RVZ_GUIA_CLAVE", "LIC-MINTUR-881")
comercio = iniciar("J-40123456-7", "RVZ_COMERCIO_CLAVE")
anonimo = navegador()
hito = {"estado": "Distrito Capital", "municipio": "Libertador", "parroquia": "Catedral",
        "nombreHito": "Casa Natal del Libertador"}
entrada = {"deteccion": "2026-12-01T10:30:00-04:00", "resolucionEstimada": "2026-12-01T15:30:00Z",
           "descripcion": token + " Adoquines desprendidos en el acceso.", "severidad": "medio",
           "codigoVia": "VIA-CCS-01"}

pedir(anonimo, "POST", URL, 401, entrada)
pedir(anonimo, "GET", URL + "/mias", 401)
pedir(comercio, "POST", URL, 403, entrada)
pedir(comercio, "GET", URL + "/mias", 403)
pedir(comercio, "GET", URL + "/ubicaciones?tipo=via", 403)
pedir(visitante, "POST", URL, 403, entrada, origen=False)

for campo, contenido in (
    ("emisor", "RTN-CCS-1042"), ("cedulaPasaporteReporta", "V-30821466"), ("estado", "activo"),
    ("rifGubValidador", "G-20009876-1"), ("nroReporte", 1000000),
):
    pedir(visitante, "POST", URL, 400, {**entrada, campo: contenido})
for cambios, codigo in (
    ({"codigoVia": "VIA-DESCONOCIDA"}, "UBICACION_INVALIDA"),
    ({"codigoVia": None, "hito": {"estado": "Distrito Capital"}}, "UBICACION_INVALIDA"),
    ({"codigoVia": None, "hito": {**hito, "nombreHito": "Hito inexistente"}}, "UBICACION_INVALIDA"),
    ({"codigoVia": None}, "INCIDENCIA_INVALIDA"),
    ({"resolucionEstimada": "2026-12-01T14:29:59Z"}, "INCIDENCIA_INVALIDA"),
):
    assert pedir(visitante, "POST", URL, 422, {**entrada, **cambios})["code"] == codigo
for cambios in (
    {"descripcion": None}, {"descripcion": " \t\n"}, {"severidad": "urgente"},
    {"deteccion": "2026-12-01T10:30:00"},
):
    pedir(visitante, "POST", URL, 400, {**entrada, **cambios})
assert pedir(visitante, "GET", URL + "/mias?" + urlencode({"q": token}), 200)["totalElements"] == 0

via = pedir(visitante, "GET", URL + "/ubicaciones?tipo=via&q=VIA-CCS-01&size=1", 200)
assert via["totalElements"] == 1 and via["items"][0]["codigoVia"] == "VIA-CCS-01"
opcion = pedir(guia, "GET", URL + "/ubicaciones?tipo=hito&q=Casa+Natal&sort=etiqueta,desc", 200)
assert opcion["items"][0]["hito"] == hito
pedir(visitante, "GET", URL + "/ubicaciones?tipo=via&size=101", 400)

unico = pedir(visitante, "POST", URL, 201, entrada)
otro = pedir(visitante, "POST", URL, 201, {**entrada, "hito": hito, "severidad": "critico"})
guia_alta = pedir(guia, "POST", URL, 201, {**entrada, "codigoVia": None, "hito": hito, "severidad": "bajo"})
assert all(a["estado"] == "preliminar" for a in (unico, otro, guia_alta))
detalle = pedir(visitante, "GET", f"{URL}/{otro['nroReporte']}", 200)
assert detalle["hito"] == hito and detalle["codigoVia"] == "VIA-CCS-01"
assert detalle["deteccion"] == "2026-12-01T14:30:00.000000Z"
assert "emisor" not in detalle and "rifGubValidador" not in detalle
pedir(guia, "GET", f"{URL}/{otro['nroReporte']}", 404)
pedir(visitante, "GET", f"{URL}/{guia_alta['nroReporte']}", 404)
pedir(visitante, "GET", URL + "/mias?sort=otro,desc", 400)
paginas = [
    pedir(visitante, "GET", URL + "/mias?" + urlencode(
        {"q": token, "size": 1, "sort": "severidad,desc", "page": i}), 200)
    for i in range(3)
]
assert all(p["totalElements"] == 2 for p in paginas)
assert paginas[0]["items"][0]["nroReporte"] == otro["nroReporte"]
assert paginas[1]["items"][0]["nroReporte"] == unico["nroReporte"]
assert paginas[2]["items"] == []
assert pedir(guia, "GET", URL + "/mias?" + urlencode({"q": token}), 200)["totalElements"] == 1


def alta_concurrente(i):
    cliente = iniciar("V-28451902", "RVZ_VISITANTE_CLAVE")
    return pedir(cliente, "POST", URL, 201, {
        **entrada, "descripcion": f"{token} Adoquines, observación de prueba concurrente {i}.",
    })["nroReporte"]


with ThreadPoolExecutor(max_workers=8) as ejecutor:
    folios = list(ejecutor.map(alta_concurrente, range(8)))
assert len(set(folios + [unico["nroReporte"], otro["nroReporte"], guia_alta["nroReporte"]])) == 11
propias = pedir(visitante, "GET", URL + "/mias?" + urlencode({"q": token}), 200)
assert propias["totalElements"] == 10 and set(folios).issubset({r["nroReporte"] for r in propias["items"]})
print("API HU-28: ambos perfiles, catálogo, combinaciones de ubicación, privacidad, inyección rechazada y 8 altas concurrentes.")
