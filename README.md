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

## Desarrollo local

El motor común es PostgreSQL 19. Consulte [la instalación de la base](database/README.md)
para preparar una instancia desechable y configurar `rvz_app`. Use un JDK con
soporte para compilación Java 17. El wrapper Maven se invoca con Bash en Linux.

```bash
cd backend
bash mvnw spring-boot:run
```

Exporte `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER=rvz_app` y `DB_PASSWORD` antes de
iniciar Spring. Para el frontend, con Node 26 y npm 11 comprobados localmente:

```bash
cd frontend
npm ci
npm start
```

Angular usa el proxy hacia Spring en 8080. Para puertos aislados, use un proxy
local con el destino Spring del agente.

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
`RVZ_OPERADOR_TRANSPORTE`, separadas por comas. Los módulos verifican la
propiedad sobre el recurso y toman la identidad del servidor. Por ahora
`rvz_app` solo ejecuta las dos funciones de sesión. Cada módulo propondrá
concesiones mínimas sobre sus rutinas cuando las incorpore.
