"""Prueba de integración RA. Usar solamente con la instancia aislada."""
import http.cookiejar
import json
import os
import urllib.error
import urllib.parse
import urllib.request

BASE = os.environ.get('RA_HTTP_BASE', 'http://127.0.0.1:8082') + '/api/v1'


def cliente():
    return urllib.request.build_opener(
        urllib.request.HTTPCookieProcessor(http.cookiejar.CookieJar())
    )


def comprobar(opener, metodo, ruta, esperado, cuerpo=None, escritura=True):
    datos = None if cuerpo is None else json.dumps(cuerpo).encode()
    headers = {'Content-Type': 'application/json'}
    if escritura:
        headers['X-RVZ-Write'] = '1'
    req = urllib.request.Request(BASE + ruta, data=datos, headers=headers, method=metodo)
    try:
        respuesta = opener.open(req, timeout=15)
    except urllib.error.HTTPError as error:
        respuesta = error
    with respuesta:
        texto = respuesta.read()
        assert respuesta.code == esperado, (metodo, ruta, esperado, respuesta.code, texto)
        print(metodo, ruta, respuesta.code)
        return json.loads(texto) if texto else None, respuesta.headers


def inicio(opener, actor):
    comprobar(opener, 'POST', '/sesion', 200, {
        'identificador': os.environ[f'RA_{actor}_ID'],
        'contrasena': os.environ[f'RA_{actor}_PASSWORD'],
    })


def verificar_cercanos(anonimo):
    ruta = '/ra/cercanos'
    posicion = dict(latitud=10.506082, longitud=-66.912688, altitudMsnm=909.8, radioMaxM=25)

    def consulta(esperado, **cambios):
        path = ruta + '?' + urllib.parse.urlencode({**posicion, **cambios})
        datos, _ = comprobar(anonimo, 'GET', path, esperado)
        return datos

    recursos = consulta(200)
    assert len(recursos) == 1
    recurso = recursos[0]
    assert recurso['clave']['codigoRecurso3d'] == 'AR-CASA-NATAL-PATIO-01'
    assert recurso['clave']['hito']['nombreHito'] == 'Casa Natal del Libertador'
    assert recurso['distancia3dM'] == 0 and recurso['altitudMsnm'] == 909.8
    assert recurso['altitudSueloM'] == 1.8 and recurso['radioActivacionM'] == 25
    assert recurso['url'] == '/ra/casa-natal.obj' and recurso['tipoMedio'] == 'model/obj'
    assert (recurso['azimut'], recurso['inclinacion'], recurso['rotacion'], recurso['escalaVisual']) == (125.5, 5, 0, 1)
    assert consulta(200, altitudMsnm=934.8, radioMaxM=100)[0]['distancia3dM'] == 25
    assert consulta(200, altitudMsnm=934.81, radioMaxM=100) == []
    assert consulta(200, altitudMsnm=914.8, radioMaxM=4.99) == []
    assert consulta(422, latitud=91)['code'] == 'REGLA_DE_NEGOCIO'
    consulta(422, radioMaxM=0)
    consulta(400, altitudMsnm='NaN')
    comprobar(anonimo, 'GET', ruta, 400)


def main():
    anonimo, ajeno, admin = cliente(), cliente(), cliente()
    verificar_cercanos(anonimo)
    comprobar(anonimo, 'GET', '/ra/anclajes', 401)
    inicio(ajeno, 'AJENO')
    comprobar(ajeno, 'GET', '/ra/anclajes', 403)
    inicio(admin, 'ADMIN')
    lista, _ = comprobar(admin, 'GET', '/ra/anclajes?size=1&sort=latitud,desc', 200)
    assert len(lista['items']) == 1 and lista['totalElements'] >= 3
    comprobar(admin, 'GET', '/ra/hitos?q=Casa%20Natal', 200)
    comprobar(admin, 'GET', '/ra/recursos?size=1&page=1', 200)
    comprobar(admin, 'GET', '/ra/anclajes?size=101', 400)
    comprobar(admin, 'GET', '/ra/anclajes?sort=campo,asc', 400)
    comprobar(admin, 'GET', '/ra/anclajes?estado=Sucre', 400)

    hito = dict(estado='Sucre', municipio='Sucre', parroquia='Santa Inés',
                nombreHito='Castillo San Antonio de la Eminencia')
    codigo = 'AR-CASA-NATAL-PATIO-01'
    datos = dict(latitud=10.464446, longitud=-64.171108, altitudSueloM=2.33, azimut=360,
                 inclinacion=-15, rotacion=30, radioActivacionM=35, escalaVisual=1.125)
    alta = dict(clave=dict(hito=hito, codigoRecurso3d=codigo), datos=datos)
    raiz = '/ra/anclajes'
    prefijo = raiz + '/' + '/'.join(urllib.parse.quote(x, safe='') for x in hito.values())
    anterior = prefijo + '/' + codigo
    posterior = prefijo + '/AR-BOLIVAR-EC-1874'
    comprobar(ajeno, 'POST', raiz, 403, alta)
    comprobar(admin, 'POST', raiz, 403, alta, escritura=False)
    comprobar(admin, 'POST', raiz, 422, {**alta, 'datos': {**datos, 'radioActivacionM': 0}})
    comprobar(admin, 'GET', anterior, 404)
    _, headers = comprobar(admin, 'POST', raiz, 201, alta)
    assert urllib.parse.unquote(headers['Location']) == '/api/v1' + urllib.parse.unquote(anterior)
    actual = anterior
    try:
        comprobar(admin, 'POST', raiz, 409, alta)
        comprobar(admin, 'PUT', anterior, 409, {**datos, 'nuevoCodigoRecurso3d': 'NO-AUTORIZADO'})
        detalle, _ = comprobar(admin, 'GET', anterior, 200)
        assert detalle['altitudSueloM'] == 2.33 and detalle['url'] == '/ra/casa-natal.obj'
        comprobar(admin, 'PUT', anterior, 200, {**datos, 'altitudSueloM': 3.5,
                                                'nuevoCodigoRecurso3d': 'AR-BOLIVAR-EC-1874'})
        actual = posterior
        comprobar(admin, 'GET', anterior, 404)
        nuevo, _ = comprobar(admin, 'GET', posterior, 200)
        assert nuevo['altitudSueloM'] == 3.5 and nuevo['url'] == '/ra/estatua-ecuestre.obj'
    finally:
        comprobar(admin, 'DELETE', actual, 204)
    comprobar(admin, 'GET', posterior, 404)


if __name__ == '__main__':
    main()
