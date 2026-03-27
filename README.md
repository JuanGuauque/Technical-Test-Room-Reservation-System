# Room Reservations API

API en Rails para gestionar reservas de salas, aplicando reglas de negocio para evitar conflictos, limitar capacidad y controlar cancelaciones.

## Stack

- Ruby 3.2+
- Rails 8 (API mode)
- SQLite
- RSpec + FactoryBot + Shoulda Matchers

## Reglas de negocio implementadas

- BR1: no puede haber reservas activas solapadas en la misma sala.
- BR2: una reserva no puede durar mas de 4 horas.
- BR3: solo se permiten reservas de lunes a viernes entre 09:00 y 18:00.
- BR4: usuarios no admin solo pueden reservar salas con capacidad <= `max_capacity_allowed`.
- BR5: usuarios no admin no pueden tener mas de 3 reservas activas futuras.
- BR6: una reserva solo se puede cancelar con mas de 60 minutos de anticipacion.
- BR7: reservas recurrentes (`daily` / `weekly`) se crean de forma atomica (todo o nada).

## Setup rapido

```bash
# 1) Instalar dependencias
bundle install

# 2) Crear/actualizar DB
bundle exec rails db:migrate

# 3) Cargar datos de ejemplo para pruebas manuales
bundle exec rails db:seed

# 4) Ejecutar tests
bundle exec rspec

# 5) Levantar API
bundle exec rails server
```

La API queda disponible en `http://localhost:3000`.

## Endpoints

### Rooms

- `GET /api/v1/rooms`
- `GET /api/v1/rooms/:id`
- `POST /api/v1/rooms` (admin only, usando header `X-User-Id`)
- `GET /api/v1/rooms/:id/availability?date=YYYY-MM-DD`

### Users

- `GET /api/v1/users`
- `GET /api/v1/users/:id`
- `POST /api/v1/users`

### Reservations

- `GET /api/v1/reservations`
- `GET /api/v1/reservations/:id`
- `POST /api/v1/reservations`
- `PATCH /api/v1/reservations/:id/cancel`

## Datos seed para pruebas manuales

Luego de `bundle exec rails db:seed` se crean:

- Usuarios:
  - Admin: `admin@meetingrooms.test`
  - Regular: `ana@meetingrooms.test` (`max_capacity_allowed: 8`)
  - Regular: `leo@meetingrooms.test` (`max_capacity_allowed: 15`)
- Salas:
  - `Focus-1` (4)
  - `Meeting-Blue` (8)
  - `Board-Room` (20)
- Reservas:
  - activas, recurrentes y una cancelada para validar casos reales.

## Pruebas en Postman (quick start)

Configura:

- Base URL: `http://localhost:3000`
- Header JSON: `Content-Type: application/json`

Ejemplos:

```bash
# Listar usuarios
GET /api/v1/users

# Listar salas
GET /api/v1/rooms

# Disponibilidad de sala para una fecha
GET /api/v1/rooms/2/availability?date=2026-03-30
```

Crear reserva valida:

```json
{
  "reservation": {
    "user_id": 3,
    "room_id": 1,
    "title": "Tech Sync",
    "starts_at": "2026-03-31T10:00:00Z",
    "ends_at": "2026-03-31T11:00:00Z"
  }
}
```

Crear sala (solo admin):

- Endpoint: `POST /api/v1/rooms`
- Header adicional: `X-User-Id: 1`

```json
{
  "room": {
    "name": "Workshop-1",
    "capacity": 12,
    "has_projector": true,
    "has_video_conference": false,
    "floor": 4
  }
}
```

## Estructura del proyecto

```text
app/
  controllers/api/v1/       # Endpoints API
  models/                   # Validaciones, asociaciones y scopes
  services/reservations/    # Logica de negocio compleja (create/cancel)
db/
  migrate/                  # Migraciones e indices
  seeds.rb                  # Datos de ejemplo para pruebas manuales
spec/
  models/                   # Specs de modelos
  services/                 # Specs de service objects
  requests/                 # Specs de endpoints
```

## Comandos utiles

```bash
# Correr toda la suite
bundle exec rspec

# Correr un archivo en particular
bundle exec rspec spec/models/reservation_spec.rb

# Consola Rails
bundle exec rails console
```
