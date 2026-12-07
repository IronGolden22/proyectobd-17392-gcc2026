"""Comprueba el contrato de transporte y sus efectos en vías y rutas."""
import json
import os
import urllib.error
import urllib.request
from http.cookiejar import CookieJar
from urllib.parse import quote, urlencode

BASE = os.getenv("RVZ_TEST_URL", "http://127.0.0.1:8081") + "/api/v1"
PUBLICO = urllib.request.build_opener()


def pedir(cliente, metodo, ruta, esperado, datos=None, cabecera=True):
    encabezados = {"Content-Type": "application/json"}
    if cabecera:
        encabezados["X-RVZ-Write"] = "1"
    solicitud = urllib.request.Request(BASE + ruta,
        data=json.dumps(datos).encode() if datos is not None else None, headers=encabezados, method=metodo)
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
    pedir(cliente, "POST", "/sesion", 200, {"identificador": identificador, "contrasena": os.environ[variable]})
    return cliente


via = {"codigoVia": "PRUEBA-HTTP-ADYACENTE", "nombreVia": "Tramo de prueba Parque Central",
       "tipoVia": "avenida", "condicionTerreno": "Pavimento nivelado", "desnivelPendiente3d": 1,
       "estadoVia": "habilitada", "modos": ["a pie"]}
ruta_via = "/vias/" + via["codigoVia"]
parada = {
    "codigoTerminal": "PRUEBA-HTTP-TERMINAL", "nombreDescriptivo": "Parada de prueba Parque Central",
    "modalidadTransporte": "autobus superficial", "tarifaBasicaBs": "18.50",
    "nivelAccesibilidad": "Rampa y zona de espera señalizada", "latitud": 10.5011, "longitud": -66.902,
    "altitudMsnm": 911.20, "horaApertura": "06:30:00", "horaCierre": "19:00:00",
    "estadoDisponibilidad": "activa", "frecuenciaPasoMin": 10, "capacidadMaxEspera": 70,
    "tieneTecho": True, "iluminacionNocturna": True, "tieneTaquilla": False,
    "vigilanciaPermanente": True, "estacionamientoTransferencia": False, "codigoVia": via["codigoVia"],
    "cercanias": [{"hito": {"estado": "Distrito Capital", "municipio": "Libertador",
         "parroquia": "Catedral", "nombreHito": "Plaza Bolívar de Caracas"}, "distanciaMetros": 1200}],
}
ruta_parada = "/paradas/" + parada["codigoTerminal"]
clave_ruta = {"estadoOrigen": "Distrito Capital", "municipioOrigen": "Libertador", "nombreRuta": "Paseo de prueba con parada"}
detalle = "/rutas/dinamicas/" + "/".join(quote(v, safe="") for v in clave_ruta.values())
itinerario = {"clave": clave_ruta, "duracionEstimada": 20, "mejorHoraInicio": "10:00:00",
              "nivelDificultad": "bajo", "categoriaTematica": "Transporte", "preferenciaTransporte": "a pie",
              "pasos": [{"orden": 1, "codigoVia": "VIA-CCS-01", "codigoTerminal": parada["codigoTerminal"],
                         "tiempoEstanciaMin": 3}]}

operador = iniciar("G-20009876-1", "RVZ_TEST_OPERADOR_CLAVE")
visitante = iniciar("V-28451902", "RVZ_TEST_VISITANTE_CLAVE")
pedir(PUBLICO, "POST", "/paradas", 401, parada)
pedir(visitante, "POST", "/paradas", 403, parada)
pedir(operador, "POST", "/paradas", 403, parada, cabecera=False)
pedir(PUBLICO, "GET", "/paradas?equipamiento=invalido", 400)
pedir(operador, "POST", "/vias", 201, via)
try:
    pedir(operador, "POST", "/paradas", 422, parada | {"horaCierre": "05:00:00"})
    pedir(operador, "POST", "/paradas", 422, parada | {"tarifaBasicaBs": "-1"})
    pedir(operador, "POST", "/paradas", 409, parada | {"codigoVia": "NO-EXISTE"})
    creada, headers = pedir(operador, "POST", "/paradas", 201, parada)
    assert headers["Location"].endswith(ruta_parada)
    try:
        pedir(operador, "POST", "/paradas", 409, parada)
        assert creada["tarifaBasicaBs"] == "18.50" and creada["disponibleTransbordo"]
        assert pedir(PUBLICO, "GET", ruta_parada, 200)[0] == creada
        filtros = urlencode({"q": "Parque Central", "size": 1, "sort": "capacidadMaxEspera,desc",
            "modalidad": "autobus superficial", "accesibilidad": "rampa", "equipamiento": "tieneTecho",
            "disponible": "true"})
        pagina, _ = pedir(PUBLICO, "GET", "/paradas?" + filtros, 200)
        assert pagina["totalElements"] == 1 and pagina["items"][0]["capacidadMaxEspera"] == 70
        invalida = parada["cercanias"][0] | {"hito": parada["cercanias"][0]["hito"] | {"nombreHito": "inexistente"}}
        pedir(operador, "PUT", ruta_parada, 409, parada | {"capacidadMaxEspera": 99, "cercanias": [invalida]})
        assert pedir(PUBLICO, "GET", ruta_parada, 200)[0] == creada
        parada = parada | {"capacidadMaxEspera": 75}
        assert pedir(operador, "PUT", ruta_parada, 200, parada)[0]["capacidadMaxEspera"] == 75
        pedir(visitante, "POST", "/rutas/dinamicas", 201, itinerario)
        try:
            pedir(operador, "DELETE", ruta_parada, 409)
            pedir(operador, "PUT", ruta_via, 200, via | {"estadoVia": "cierre total por mantenimiento"})
            ficha = pedir(PUBLICO, "GET", ruta_parada, 200)[0]
            assert not ficha["disponibleTransbordo"] and ficha["estadoDisponibilidad"] == "fuera de servicio"
            ficha_ruta = pedir(visitante, "GET", detalle, 200)[0]
            assert not ficha_ruta["disponible"] and ficha_ruta["pasos"][0]["estado"] == "PARADA_INDISPONIBLE"
            pedir(visitante, "PUT", detalle, 409, itinerario)
            error, _ = pedir(operador, "PUT", ruta_parada, 409, parada)
            assert error["code"] == "VIA_CERRADA"
            pedir(operador, "PUT", ruta_via, 200, via)
            assert not pedir(PUBLICO, "GET", ruta_parada, 200)[0]["disponibleTransbordo"]
            assert pedir(operador, "PUT", ruta_parada, 200, parada)[0]["disponibleTransbordo"]
            assert pedir(visitante, "GET", detalle, 200)[0]["disponible"]
        finally:
            pedir(visitante, "DELETE", detalle, 204)
    finally:
        pedir(operador, "DELETE", ruta_parada, 204)
    pedir(PUBLICO, "GET", ruta_parada, 404)
finally:
    pedir(operador, "DELETE", ruta_via, 204)
print("HTTP HU-19 a HU-21: CRUD, permisos, filtros combinados, rollback y cierre/reapertura verificados.")
