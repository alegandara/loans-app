# API de Préstamos (Loans)

Documentación orientada al frontend para préstamos en el sistema multi-tenant.

**Base URL:** `https://{subdomain}.fullapps.us/api/v1`

**Autenticación:** Bearer Token (Sanctum), salvo que se indique lo contrario.

**Nota sobre el mensajero:** En la base de datos y en el JSON el campo es **`messenger_id`** (no `messanger_id`). Relaciona el préstamo con la tabla `messengers`.

---

## Tabla de Contenidos

1. [Listar préstamos (filtro por mensajero)](#1-listar-préstamos-filtro-por-mensajero)
2. [Préstamos por mensajero (endpoint dedicado)](#2-préstamos-por-mensajero-endpoint-dedicado)

---

## 1. Listar préstamos (filtro por mensajero)

Ya puedes filtrar por mensajero en el listado general:

```
GET /api/v1/loans?messenger_id={id}
```

| Parámetro | Tipo | Descripción |
|-----------|------|-------------|
| `messenger_id` | integer | Solo préstamos cuyo `messenger_id` coincide |

Misma respuesta paginada que `GET /loans` (ver `API.md` sección Loans).

---

## 2. Préstamos por mensajero (endpoint dedicado)

Devuelve los préstamos asignados a un mensajero concreto, usando el campo `messenger_id`, e incluye datos del mensajero y paginación.

### Endpoint

```
GET /api/v1/loans/by-messenger/{messengerId}
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de ruta

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `messengerId` | integer | Sí | ID del mensajero en `messengers` |

### Parámetros de query

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `per_page` | integer | No | Resultados por página (default: 15, máximo: 100) |
| `sort_by` | string | No | Campo de orden (default: `date`) |
| `sort_order` | string | No | `asc` o `desc` (default: `desc`) |

### Ejemplo cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/loans/by-messenger/2?per_page=20' \
  --header 'Accept: application/json' \
  --header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

### Respuesta exitosa (200)

```json
{
  "status": true,
  "success": true,
  "data": {
    "messenger": {
      "id": 2,
      "code": "M02",
      "name": "Pedro Mensajero"
    },
    "loans": {
      "current_page": 1,
      "data": [
        {
          "id": 10,
          "messenger_id": 2,
          "client_id": 5,
          "loan_amount": 5000.00,
          "status": "open",
          "messenger": {
            "id": 2,
            "code": "M02",
            "name": "Pedro Mensajero"
          },
          "client": { "id": 5, "name": "Ana López" }
        }
      ],
      "per_page": 20,
      "total": 1
    }
  },
  "message": "Préstamos del mensajero obtenidos exitosamente"
}
```

### Errores

**404 — Mensajero no existe**

```json
{
  "status": false,
  "success": false,
  "message": "Mensajero no encontrado"
}
```

**401 — No autenticado**

```json
{
  "message": "Unauthenticated."
}
```

---

**Última actualización:** 2026-03-28
