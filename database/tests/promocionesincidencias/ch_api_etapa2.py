"""Verifica cotizaciones y selectores usando las sesiones y los datos de A3."""
from datetime import datetime, timedelta
from urllib.parse import urlencode
from uuid import uuid4
from zoneinfo import ZoneInfo

from http_pruebas import RUTA, iniciar, navegador, pedir, recurso

comercio = iniciar("J-40123456-7", "RVZ_COMERCIO_CLAVE")
guia = iniciar("RTN-CCS-1042", "RVZ_GUIA_CLAVE", "LIC-MINTUR-881")
visitante = iniciar("V-28451902", "RVZ_VISITANTE_CLAVE")
hoy = datetime.now(ZoneInfo("America/Caracas")).date()
token = uuid4().hex[:8].upper()
opciones = RUTA + "/opciones"

pedir(visitante, "GET", opciones, 403)
pedir(comercio, "GET", opciones + "?nombreRuta=incompleta", 400)
pedir(comercio, "GET", opciones + "?sort=otro,asc", 400)
ruta_pagina = pedir(guia, "GET", opciones + "?q=Catedral+y+cacao&size=1&sort=etiqueta,desc", 200)
assert ruta_pagina["totalElements"] == 1 and len(ruta_pagina["items"]) == 1
ruta = ruta_pagina["items"][0]["ruta"]
dirige = ruta_pagina["items"][0]["guia"]
assert dirige == {"nroRtn": "RTN-CCS-1042", "codLicencia": "LIC-MINTUR-881"}
hitos = [
    pedir(comercio, "GET", opciones + "?" + urlencode({**ruta, "page": i, "size": 1, "sort": "etiqueta,desc"}), 200)
    for i in range(3)
]
assert all(pagina["totalElements"] == 2 for pagina in hitos)
assert not hitos[2]["items"]
assert (hitos[0]["items"][0]["hito"]["nombreHito"], hitos[1]["items"][0]["hito"]["nombreHito"]) == (
    "Plaza Bolívar de Caracas", "Casa Natal del Libertador"
)
hito = hitos[0]["items"][0]["hito"]

creadas = []


def alta(sufijo, activacion, fin, codigo=None, porcentaje="50"):
    clave = {"titulo": f"Chuao y Catedral QA {token} {sufijo}", "fechaActivacion": activacion.isoformat()}
    entrada = {
        "clave": {**clave, "titulo": " " + clave["titulo"] + "\t"}, "fechaVencimiento": fin.isoformat(), "descripcion": "Degustación de cacao junto a la plaza.",
        "precioBase": "10.05", "porcentaje": porcentaje, "cupo": 3, "codigo": codigo,
        "rifComercio": "J-40123456-7", "guia": dirige, "ruta": ruta, "hitos": [hito],
    }
    assert pedir(comercio, "POST", RUTA, 201, entrada) == clave
    if sufijo == "vigente":
        pedir(comercio, "POST", RUTA, 409, {**entrada, "clave": clave, "codigo": None})
        pedir(comercio, "POST", RUTA, 400, {**entrada, "clave": {**clave, "titulo": "Control\tdentro"}})
    creadas.append(clave)
    return clave


def cotizar(clave, estado=200, cliente=visitante, **cambios):
    return pedir(cliente, "POST", recurso(clave) + "/cotizaciones", estado,
                 {"beneficiarios": 1, "fechaProgramada": hoy.isoformat(), **cambios})


try:
    vigente = alta("vigente", hoy, hoy + timedelta(days=10), "CHUAO-" + token)
    vencida = alta("vencida", hoy - timedelta(days=4), hoy - timedelta(days=1), "VENCIDA-" + token)
    futura = alta("futura", hoy + timedelta(days=1), hoy + timedelta(days=4), "FUTURA-" + token)
    sin_codigo = alta("abierta", hoy, hoy + timedelta(days=1))
    cero = alta("0", hoy, hoy + timedelta(days=1), porcentaje="0")
    gratis = alta("100", hoy, hoy + timedelta(days=1), porcentaje="100")

    calcular = cotizar(vigente, beneficiarios=3, codigo=f"\t chuao-{token.lower()} ",
                       fechaProgramada=(hoy + timedelta(days=10)).isoformat())
    assert calcular == {
        "clave": vigente, "beneficiarios": 3, "fechaProgramada": (hoy + timedelta(days=10)).isoformat(),
        "precioBase": "10.05", "porcentajeAplicado": "50.00", "descuento": "5.02", "total": "5.03", "moneda": "Bs",
    }
    assert cotizar(vigente)["total"] == "10.05"
    assert cotizar(sin_codigo)["total"] == "5.03"
    assert cotizar(cero)["total"] == "10.05"
    assert cotizar(gratis)["total"] == "0.00"
    for codigo in ("INCORRECTO", "   ", "VENCIDA-" + token):
        assert cotizar(vigente, 422, codigo=codigo)["code"] == "CODIGO_INVALIDO"
    assert cotizar(vencida, 422, codigo="VENCIDA-" + token)["code"] == "FUERA_DE_VIGENCIA"
    assert cotizar(futura, 422, fechaProgramada=(hoy + timedelta(days=2)).isoformat())["code"] == "FUERA_DE_VIGENCIA"
    assert cotizar(vigente, 422, fechaProgramada=(hoy - timedelta(days=1)).isoformat())["code"] == "FUERA_DE_VIGENCIA"
    assert cotizar(vigente, 422, fechaProgramada=(hoy + timedelta(days=11)).isoformat())["code"] == "FUERA_DE_VIGENCIA"
    for cantidad in (0, 4):
        assert cotizar(vigente, 422, beneficiarios=cantidad)["code"] == "CUPO_INVALIDO"
    cotizar(vigente, 400, fechaProgramada=None)
    cotizar(vigente, 400, beneficiarios=1.5)
    cotizar(vigente, 400, beneficiarios=2147483648)
    cotizar(vigente, 403, cliente=comercio)
    cotizar(vigente, 401, cliente=navegador())
    cotizar({**vigente, "titulo": "No existe " + token}, 404)
finally:
    for clave in reversed(creadas):
        pedir(comercio, "DELETE", recurso(clave), 204)

print("API etapa 2: selectores y cotizaciones válidas e inválidas superados.")
