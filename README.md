# Proyecto de Bases de Datos (`proyectobd-17392-gcc2026`)

Proyecto full-stack para la asignatura de Sistemas de Bases de Datos en la Universidad Catolica Andres Bello. Curso dictado por la profesora Marlene Goncalves

## Stack Tecnológico

- **Backend**: Java + Spring Boot (Spring Web, Spring Data JPA, Validation, PostgreSQL Driver) en [`backend/`](./backend)
- **Frontend**: Angular (HTML, CSS, TypeScript / JavaScript) en [`frontend/`](./frontend)
- **Base de Datos**: PostgreSQL (scripts SQL y configuración Docker Compose) en [`database/`](./database)

## Estructura del Repositorio

```text
proyectobd-17392-gcc2026/
├── backend/       # API REST con Java y Spring Boot (Maven)
├── frontend/      # Aplicación web con Angular
├── database/      # Scripts DDL/DML e inicialización de PostgreSQL
├── docker-compose.yml # Servicio de PostgreSQL listo para levantar
├── .env.example   # Variables de entorno de conexión
├── .gitignore
└── README.md
```

## Arranque local

Requisitos: PostgreSQL 19.0 (nativo o Docker Compose), un JDK con destino Java 17,
Node.js 26 y npm 11. Desde la raíz, copia `.env.example` a `.env` y completa
`DB_PASSWORD` y `POSTGRES_OWNER_PASSWORD` con contraseñas locales distintas. Para
habilitar las cuentas institucionales de la demostración, asigna
`RVZ_ADMIN_PATRIMONIAL=G-20001234-5` y `RVZ_OPERADOR_TRANSPORTE=G-20009876-1`.

### PostgreSQL

```bash
docker compose -p rutas-venezuela up -d --wait
```

Compose carga esquema y datos de demostración al inicializar el volumen nuevo.
Si se usa Podman, ejecuta `podman system service --time 0 "unix://$XDG_RUNTIME_DIR/rvz-podman.sock"`
en otra terminal y exporta `DOCKER_HOST="unix://$XDG_RUNTIME_DIR/rvz-podman.sock"`
antes de ejecutar Compose.

Para PostgreSQL nativo, crea primero una base **vacía y desechable**. Desde la raíz,
con las variables de `.env` exportadas y una cuenta instaladora autorizada:

```bash
psql -X -h "$DB_HOST" -p "$DB_PORT" -U postgres -d "$DB_NAME" -f database/install_all.sql
```

`install_all.sql` reconstruye el esquema y carga datos de muestra. Para una
instalación previa de la infraestructura común o de los tres módulos,
usa `database/actualizar.sql` sobre una copia de respaldo verificada. El script
actualiza los objetos y conserva los registros. Para actualizar el init cuando
cambie el manifiesto, usa `python3 database/generar_init.py` y verifica con
`python3 database/generar_init.py --check`.

### Spring Boot y Angular

En la primera terminal, desde la raíz:

```bash
set -a
. ./.env
set +a
unset POSTGRES_OWNER_PASSWORD
cd backend
bash mvnw spring-boot:run
```

En otra terminal, desde la raíz:

```bash
cd frontend
npm ci --ignore-scripts
npm start
```

Abre [Rutas Venezuela](http://localhost:4200). Angular envía las solicitudes a
Spring en `127.0.0.1:8080`. La cabecera ofrece un único inicio de sesión. Las
cuentas ficticias de visitante, guía, comercio y entes se definen en
`database/07_seeds/01_datos_prueba_venezuela.sql`. Usa la licencia junto al RTN
si entras como guía. La cotización está en el detalle de una experiencia para
visitantes. El visor se puede demostrar con coordenadas de prueba en localhost.

## Contrato compartido de sesión

`POST /api/v1/sesion` recibe `identificador`, `contrasena` y `codigoLicencia` para
guías. `GET` consulta la sesión y `DELETE` la cierra. La cookie HttpOnly conserva
la sesión del servidor. Las escrituras bajo `/api/v1` requieren
`X-RVZ-Write: 1`, agregado por el interceptor Angular. Conserve el mismo origen y
no habilite CORS con credenciales para orígenes ajenos. En HTTPS active
`RVZ_SESSION_SECURE=true`.

Los controladores usan `SesionService.exigirActor`, `exigirTipo` o
`exigirPermiso`. Los permisos de administración patrimonial y transporte se
asignan mediante listas de RIF institucionales en `RVZ_ADMIN_PATRIMONIAL` y
`RVZ_OPERADOR_TRANSPORTE`, separadas por comas. Spring deriva la identidad de la sesión y comprueba el perfil. Las rutinas SQL
comprueban la pertenencia que corresponda a partir de esa identidad. El login
técnico `rvz_app` es común a los perfiles web y se reserva al backend. Usa las
rutinas de sesión y las entradas SQL concedidas de los módulos.
