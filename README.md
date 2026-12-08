# Proyecto de Bases de Datos (`proyectobd-17392-gcc2026`)

Proyecto full-stack para la asignatura de Sistemas de Bases de Datos en la Universidad Católica Andrés Bello. Curso dictado por la profesora Marlene Goncalves.

## Stack Tecnológico

- **Backend**: Java 17+ / Spring Boot 4.2.0 (Spring Web, Spring JDBC/Data JPA, Validation, PostgreSQL Driver) en [`backend/`](./backend)
- **Frontend**: Angular 22.3.0 (Standalone Components, Signals, Reactive/Template Forms, CSS moderno) en [`frontend/`](./frontend)
- **Base de Datos**: PostgreSQL 19 (31 tablas, constraints, funciones, triggers diferibles y procedimientos almacenados) en [`database/`](./database)

## Estructura del Repositorio

```text
proyectobd-17392-gcc2026/
├── backend/             # API REST con Java y Spring Boot (Maven)
├── frontend/            # Aplicación web con Angular
├── database/            # Scripts DDL/DML, SPs, funciones, triggers y seeds de PostgreSQL
├── docker-compose.yml   # Servicio de PostgreSQL listo para levantar
├── .env.example         # Variables de entorno de conexión
└── README.md
```

## Cobertura Full-Stack (`HU-01` a `HU-14`)

| Historias | Módulo Backend (`/api/...`) | Vista Frontend (`/`) | Objetos PostgreSQL Invocados |
| :--- | :--- | :--- | :--- |
| `HU-01`, `HU-02` | `/api/auth/login`, `/api/visitantes` | `/acceso`, `/usuarios` | `ga_fn_autenticar_usuario`, `ga_sp_registrar_visitante`, `ga_fn_obtener_perfil_visitante`, `ga_sp_actualizar_perfil_visitante` |
| `HU-03`, `HU-04` | `/api/guias` (`rutas-catalogo`, `parametrizacion`, `rutas`) | `/acceso`, `/usuarios` | `ga_sp_registrar_guia_turistico`, `ga_sp_parametrizar_idiomas_zona_guia`, `ga_fn_buscar_guias_disponibles`, `ga_trg_rm13_*` |
| `HU-05`, `HU-06` | `/api/comercios`, `/api/entes` | `/acceso`, `/usuarios` | `ga_sp_registrar_comercio_aliado`, `ga_sp_registrar_ente_publico` |
| `HU-07`, `HU-08` | `/api/cuentas/estado`, `/api/cuentas/contacto` | `/usuarios` | `ga_sp_cambiar_estado_cuenta_usuario`, `ga_sp_actualizar_contacto_actor` |
| `HU-09` | `/api/territorio/*` | `/territorio` | `ga_sp_registrar_jerarquia_territorial`, `ga_fn_listar_jerarquia_territorial`, `ga_trg_rm01_*`, `ga_trg_rm02_*` |
| `HU-10`..`HU-14` | `/api/hitos`, `/api/hitos/ficha`, `/api/hitos/distancia-3d`, `/api/hitos/cercanos-3d`, `/api/hitos/coexistencia-vertical`, `/api/hitos/validar-unicidad` | `/hitos` | `ga_sp_registrar_hito_completo`, `ga_sp_actualizar_estado_operativo_hito`, `ga_fn_catalogo_hitos`, `ga_fn_consultar_ficha_integral_hito`, `ga_fn_calcular_distancia_3d_m`, `ga_fn_buscar_hitos_cercanos_3d` |

## Ejecución Rápida

### Backend (Spring Boot)

```powershell
cd backend
.\mvnw.cmd spring-boot:run
```

### Frontend (Angular)

```powershell
cd frontend
npm install
npm start
```
