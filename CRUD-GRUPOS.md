# CRUD de Grupos y Asignación de Participantes

Documentación para implementar el CRUD de grupos y la asignación de participantes (clientes) en un frontend **Flutter**. Describe el comportamiento del frontend React actual y la API que debe consumir el cliente Flutter.

---

## 1. Resumen del modelo

- **Grupo**: entidad con nombre, jefe de grupo (opcional), estado activo/inactivo y una lista de **participantes**.
- **Participantes**: son **clientes** (tabla `customers`). Cada cliente tiene un campo `group_id` que apunta al grupo. La asignación se hace enviando un arreglo `customers` (IDs de clientes) en crear/actualizar grupo; el backend actualiza el `group_id` de cada cliente.
- **Jefe de grupo**: es un **usuario** (`users`), referenciado por `leader_id` en el grupo. Opcional (`leader_id` puede ser `null`).

**Base URL API:** `https://{subdominio}.tenancy.fullapps.us/api/v1`  
**Prefijo grupos:** `/groups`

**Headers en todas las peticiones:**
```http
Authorization: Bearer {token}
Content-Type: application/json
Accept: application/json
```

En Flutter puedes usar `dio` o `http` y configurar los headers una vez (interceptors o cliente base).

---

## 2. Listar grupos (READ – lista con paginación)

### Endpoint
```http
GET /api/v1/groups
```

### Query params (todos opcionales)
| Parámetro   | Tipo    | Descripción                              |
|------------|---------|------------------------------------------|
| `name`     | string  | Búsqueda parcial por nombre (case-insensitive) |
| `is_active`| boolean | `true` / `false` para filtrar por estado |
| `leader_id`| integer | Filtrar por ID del jefe de grupo        |
| `sort_by`  | string  | Campo de orden (default: `name`)        |
| `sort_order` | string | `asc` / `desc` (default: `asc`)       |
| `per_page` | integer | Elementos por página (default: 15)     |
| `page`     | integer | Número de página (default: 1)          |

### Ejemplo de petición (Flutter/Dart)
```dart
final response = await dio.get(
  '/v1/groups',
  queryParameters: {
    'page': 1,
    'per_page': 15,
    'sort_by': 'name',
    'sort_order': 'asc',
    if (isActive != null) 'is_active': isActive,
    if (nameFilter != null && nameFilter!.isNotEmpty) 'name': nameFilter,
  },
);
```

### Respuesta exitosa (200)
Estructura típica Laravel paginada:

```json
{
  "status": true,
  "success": true,
  "data": {
    "current_page": 1,
    "data": [
      {
        "id": 1,
        "name": "Grupo de Ventas",
        "leader_id": 1,
        "is_active": true,
        "created_at": "2024-01-15T10:00:00.000000Z",
        "updated_at": "2024-01-15T10:00:00.000000Z",
        "customers_count": 2,
        "customers": [
          {
            "id": 10,
            "name": "Cliente Demo 1",
            "phone": "+52 555-000-1111",
            "email": "cliente1@example.com"
          },
          { "id": 12, "name": "Cliente Demo 2", "phone": "...", "email": "..." }
        ],
        "leader": {
          "id": 1,
          "name": "Juan Pérez",
          "email": "juan@example.com",
          "created_at": "...",
          "updated_at": "..."
        }
      }
    ],
    "first_page_url": "...",
    "from": 1,
    "last_page": 1,
    "last_page_url": "...",
    "links": [...],
    "next_page_url": null,
    "path": "...",
    "per_page": 15,
    "prev_page_url": null,
    "to": 2,
    "total": 2
  }
}
```

- Lista de grupos: `data.data`.
- Paginación: `data.current_page`, `data.last_page`, `data.per_page`, `data.total`, `data.from`, `data.to`.
- Cada grupo puede traer `customers` (participantes) y `leader` (jefe). En listados grandes, a veces el backend solo envía `customers_count` y no el array `customers`; para el detalle se usa GET por ID.

---

## 3. Obtener un grupo por ID (READ – detalle / edición)

### Endpoint
```http
GET /api/v1/groups/{id}
```

### Uso
- Pantalla de detalle o formulario de edición.
- La respuesta incluye la lista completa de `customers` del grupo para mostrar o pre-seleccionar participantes.

### Respuesta exitosa (200)
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Grupo de Ventas",
    "leader_id": 1,
    "is_active": true,
    "created_at": "2024-01-15T10:00:00.000000Z",
    "updated_at": "2024-01-15T10:00:00.000000Z",
    "customers_count": 2,
    "customers": [
      { "id": 10, "name": "Cliente Demo 1", "phone": "...", "email": "..." },
      { "id": 12, "name": "Cliente Demo 2", "phone": "...", "email": "..." }
    ],
    "leader": {
      "id": 1,
      "name": "Juan Pérez",
      "email": "juan@example.com",
      "created_at": "...",
      "updated_at": "..."
    }
  }
}
```

En Flutter, al abrir el formulario de edición, llamar a este endpoint y rellenar:
- Nombre, `leader_id`, `is_active`.
- Lista de participantes = `data.customers` (o sus `id` para enviar luego en PUT).

---

## 4. Crear grupo (CREATE)

### Endpoint
```http
POST /api/v1/groups
```

### Body (JSON)
| Campo        | Tipo     | Requerido | Descripción                                      |
|-------------|----------|-----------|--------------------------------------------------|
| `name`      | string   | Sí        | Nombre del grupo (máx. 255 caracteres)          |
| `leader_id` | int?     | No        | ID del usuario que es jefe de grupo; `null` si no hay |
| `is_active` | boolean  | No        | Default: `true`                                 |
| `customers` | int[]    | No        | IDs de clientes que serán participantes del grupo |

El backend asigna los participantes actualizando en la tabla `customers` el campo `group_id` para cada ID en `customers`. Los clientes que antes estaban en otro grupo pasan a este; los que se quiten del array quedarán con `group_id = null` (o según lógica del backend).

### Ejemplo de body
```json
{
  "name": "Grupo de Marketing",
  "leader_id": 1,
  "is_active": true,
  "customers": [10, 12, 15]
}
```

### Ejemplo en Flutter
```dart
final payload = {
  'name': nameController.text.trim(),
  'leader_id': selectedLeaderId ?? null,
  'is_active': isActive,
  'customers': selectedCustomerIds, // List<int> ej. [10, 12, 15]
};

final response = await dio.post('/v1/groups', data: payload);
```

### Respuesta exitosa (201)
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 3,
    "name": "Grupo de Marketing",
    "leader_id": 1,
    "is_active": true,
    "created_at": "2024-01-15T10:00:00.000000Z",
    "updated_at": "2024-01-15T10:00:00.000000Z",
    "customers_count": 3,
    "customers": [ ... ],
    "leader": { ... }
  },
  "message": "Grupo creado exitosamente"
}
```

---

## 5. Actualizar grupo (UPDATE)

### Endpoint
```http
PUT /api/v1/groups/{id}
```

### Body (JSON)
Misma estructura que en POST. Se envía **siempre la lista completa** de participantes deseada.

| Campo        | Tipo     | Requerido | Descripción                                      |
|-------------|----------|-----------|--------------------------------------------------|
| `name`      | string   | Opcional  | Nombre (máx. 255)                                |
| `leader_id` | int?     | No        | Jefe de grupo; `null` para quitar jefe          |
| `is_active` | boolean  | No        | Activo/inactivo                                  |
| `customers` | int[]    | No        | **Lista completa** de IDs de clientes que deben quedar en el grupo |

Importante para Flutter:
- No se envían “solo los cambios” de participantes. Se envía el array completo de IDs que debe tener el grupo después del guardado.
- El backend sincroniza: asigna `group_id` a los que están en `customers` y quita el grupo a los que ya no están en la lista.

### Ejemplo de body
```json
{
  "name": "Grupo de Ventas Actualizado",
  "leader_id": 2,
  "is_active": true,
  "customers": [10, 14, 17]
}
```

### Ejemplo en Flutter
```dart
final payload = {
  'name': nameController.text.trim(),
  'leader_id': selectedLeaderId,
  'is_active': isActive,
  'customers': selectedCustomerIds, // Lista actual completa
};

final response = await dio.put('/v1/groups/$groupId', data: payload);
```

### Respuesta exitosa (200)
Misma estructura que en POST (objeto grupo con `customers`, `leader`, etc.) y típicamente un `message` de éxito.

---

## 6. Eliminar grupo (DELETE)

### Endpoint
```http
DELETE /api/v1/groups/{id}
```

### Comportamiento
- Si el grupo **no tiene clientes asignados** (y según backend, sin otras restricciones), se elimina.
- Si **tiene clientes asignados**, el backend puede responder **400** con mensaje tipo: *"No se puede eliminar el grupo porque tiene clientes asignados. Retírelos del grupo antes de eliminarlo."*

En Flutter conviene:
1. Mostrar confirmación antes de borrar.
2. Si la respuesta no es 2xx, leer `message` (y `errors` si existe) y mostrarlos al usuario.

### Respuesta exitosa (200)
```json
{
  "status": true,
  "success": true,
  "message": "Grupo eliminado exitosamente"
}
```

### Respuesta de error (400) con clientes asignados
```json
{
  "status": false,
  "success": false,
  "message": "No se puede eliminar el grupo porque tiene clientes asignados. Retírelos del grupo antes de eliminarlo."
}
```

---

## 7. Asignación de participantes (clientes) al grupo

### Cómo funciona en el backend
- La relación es **grupo → muchos clientes** mediante el campo `customers.group_id`.
- No hay tabla pivot: el grupo “tiene” participantes porque varios `customers` tienen su `group_id` igual al `id` del grupo.
- **Crear grupo con participantes:** en el POST se envía `customers: [id1, id2, ...]`; el backend asigna a cada cliente ese `group_id`.
- **Actualizar participantes:** en el PUT se envía de nuevo `customers` con la lista **completa** de IDs que deben estar en el grupo. El backend:
  - Pone `group_id = id_del_grupo` en los clientes que están en la lista.
  - Quita el grupo (p. ej. `group_id = null`) a los que ya no están en la lista.

### En el frontend (Flutter) – flujo recomendado

1. **Pantalla crear grupo**
   - Campos: nombre, selector de jefe (opcional), switch activo, selector múltiple de clientes.
   - Al guardar: construir `List<int>` con los IDs de los clientes seleccionados y enviarlos en `customers` en el POST.

2. **Pantalla editar grupo**
   - GET `/v1/groups/{id}` para obtener grupo actual y su `data.customers`.
   - Mostrar nombre, jefe, activo y lista de participantes (por ejemplo chips o lista con opción de quitar).
   - Para agregar: usar un selector/búsqueda de clientes (catálogo desde GET `/v1/customers`) y añadir el ID a la lista local.
   - Para quitar: quitar el ID de la lista local.
   - Al guardar: enviar en el PUT la lista actualizada completa en `customers`.

3. **Catálogo de clientes para elegir participantes**
   - Listar o buscar clientes con `GET /v1/customers` (paginación, filtros según tu API).
   - Obtener cliente por ID con `GET /v1/customers/{id}` si quieres buscar por documento (como en el React actual).
   - Evitar duplicados: no añadir un mismo `customer.id` dos veces al array que se enviará en `customers`.

### Endpoints auxiliares que usa el React (referencia para Flutter)

- **Líderes (para el selector de jefe de grupo):**  
  `GET /v1/leaders` o el endpoint que devuelva usuarios/líderes en formato lista o select (p. ej. con `value`/`label` o `id`/`name`). En el React se usa `leadersService.getLeadersForSelect()`.
- **Clientes (para el selector múltiple de participantes):**  
  `GET /v1/customers?per_page=1000&is_active=true` (o paginado) para cargar el listado; `GET /v1/customers/{id}` para buscar por ID/documento y añadir al grupo.

---

## 8. Otros endpoints útiles

| Método | Ruta | Uso |
|--------|------|-----|
| GET | `/v1/groups/search?q={texto}` | Búsqueda por nombre (mín. 2 caracteres). |
| GET | `/v1/groups/active` | Lista de grupos activos (sin paginación). |
| GET | `/v1/groups/get-all-for-select` | Lista para dropdowns (formato `value`, `label`, `name`, `leader_id`, `leader_name`). |

Útiles en Flutter para combos o búsquedas rápidas.

---

## 9. Códigos HTTP y errores

| Código | Significado |
|--------|-------------|
| 200 | OK (GET, PUT, DELETE correctos). |
| 201 | Created (POST grupo creado). |
| 400 | Bad Request (p. ej. no se puede eliminar por tener clientes). |
| 404 | Grupo no encontrado. |
| 422 | Error de validación (campos incorrectos). Body suele incluir `errors` por campo. |
| 500 | Error interno del servidor. |

En Flutter, en respuestas con `status: false` o código 4xx/5xx, leer `message` y, si existe, `errors` para mostrar mensajes claros al usuario.

---

## 10. Resumen para Flutter

- **Base URL:** `https://{tenant}.tenancy.fullapps.us/api` (tenant según autenticación).
- **CRUD:** GET lista (`/v1/groups`), GET uno (`/v1/groups/{id}`), POST (`/v1/groups`), PUT (`/v1/groups/{id}`), DELETE (`/v1/groups/{id}`).
- **Participantes:** son clientes; se asignan con el array `customers` (lista de IDs) en POST y PUT; en PUT siempre enviar la lista completa deseada.
- **Jefe de grupo:** campo opcional `leader_id` (ID de usuario); puede ser `null`.
- **Autenticación:** header `Authorization: Bearer {token}` en todas las peticiones.

Con esto puedes implementar en Flutter el CRUD de grupos y la asignación de participantes de forma compatible con el backend y el frontend React actual.
