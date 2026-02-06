# API Documentation - Sistema de Préstamos Multi-Tenant

## 📋 Tabla de Contenidos

1. [Información General](#información-general)
2. [Autenticación](#autenticación)
3. [Estructura de Respuestas](#estructura-de-respuestas)
4. [Estructura de Tablas](#estructura-de-tablas)
5. [Endpoints](#endpoints)
   - [Auth](#auth)
   - [Customers](#customers)
   - [Loans](#loans)
   - [Loan Details](#loan-details)
   - [Companies](#companies)
   - [Currency](#currency)
   - [Series](#series)
   - [Terms](#terms)
   - [Taxes](#taxes)
   - [Groups](#groups)
   - [Leaders](#leaders)
   - [Periods](#periods)

---

## Información General

### Base URL
```
https://{tenant}.fullapps.us/api/v1
```

**Ejemplo:**
```
https://mich-loans.fullapps.us/api/v1
```

### Headers Requeridos

Para endpoints que requieren autenticación:
```
Accept: application/json
Authorization: Bearer {token}
Content-Type: application/json
```

Para endpoints con archivos (multipart/form-data):
```
Accept: application/json
Authorization: Bearer {token}
Content-Type: multipart/form-data
```

### Códigos de Estado HTTP

- `200` - Éxito
- `201` - Creado exitosamente
- `400` - Solicitud incorrecta
- `401` - No autenticado
- `404` - No encontrado
- `409` - Conflicto (ej: intentar eliminar un cliente con préstamos)
- `422` - Error de validación
- `500` - Error del servidor

---

## Autenticación

El sistema utiliza **Laravel Sanctum** para autenticación mediante tokens Bearer.

### Flujo de Autenticación

1. **Registro/Login** → Obtener token
2. **Usar token** en header `Authorization: Bearer {token}`
3. **Logout** → Invalidar token

---

## Estructura de Respuestas

### Respuesta Exitosa

```json
{
  "status": true,
  "success": true,
  "data": { ... },
  "message": "Operación exitosa"
}
```

### Respuesta con Paginación

```json
{
  "status": true,
  "success": true,
  "data": {
    "current_page": 1,
    "data": [ ... ],
    "first_page_url": "...",
    "from": 1,
    "last_page": 5,
    "last_page_url": "...",
    "links": [ ... ],
    "next_page_url": "...",
    "path": "...",
    "per_page": 15,
    "prev_page_url": null,
    "to": 15,
    "total": 75
  }
}
```

### Respuesta de Error

```json
{
  "status": false,
  "success": false,
  "message": "Error de validación",
  "errors": {
    "campo": ["Mensaje de error"]
  }
}
```

---

## Estructura de Tablas

### customers

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string(255) | Nombre completo | Sí |
| vat | string(255) | Número de identificación/VAT | No (único) |
| email | string(255) | Email | No |
| phone | string(20) | Teléfono | No |
| address | text | Dirección | No |
| city | string(100) | Ciudad | No |
| state | string(100) | Estado | No |
| country | string(100) | País | No |
| postal_code | string(10) | Código postal | No |
| rfc | string(13) | RFC | No (único) |
| curp | string(18) | CURP | No (único) |
| identification_type | enum | Tipo: dni, ruc, ce | No |
| identification_number | string | Número de identificación | No |
| birth_date | date | Fecha de nacimiento | No |
| gender | enum | Género: male, female, other | No |
| occupation | string(100) | Ocupación | No |
| notes | text | Notas | No |
| photo | string | Ruta de foto | No |
| photo_url | string | URL completa de foto | Calculado |
| is_active | boolean | Activo | No (default: true) |
| group_id | integer | ID del grupo | No |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### loans

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| user_id | integer | ID del usuario | No |
| client_id | integer | ID del cliente | No |
| term_id | integer | ID del término de pago | No |
| tax_id | integer | ID del impuesto | No |
| date | timestamp | Fecha del préstamo | No |
| date_init | timestamp | Fecha inicio | No |
| date_final | timestamp | Fecha final | No |
| group_id | integer | ID del grupo | No |
| period_id | integer | ID del período | No |
| loan_amount | decimal(15,2) | Monto del préstamo | Sí |
| tax_amount | decimal(15,2) | Monto del impuesto | No |
| extra_tax_amount | decimal(15,2) | Impuesto extra | No |
| total_amount | decimal(15,2) | Monto total | No |
| pay_amount | decimal(15,2) | Monto de pago | No |
| profil_amount | decimal(15,2) | Monto de perfil | No |
| quotas | integer | Número de cuotas | No |
| status | string | Estado: open, close, canceled, in process | No (default: open) |
| percent | integer | Porcentaje (0-100) | No |
| payments | decimal(15,2) | Total pagado | No |
| balance | decimal(15,2) | Saldo pendiente | No |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### loans_details

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| loan_id | integer | ID del préstamo | Sí |
| line | integer | Número de línea | No |
| pay_day | timestamp | Fecha programada de pago | No |
| amount_to_pay | decimal(15,2) | Monto a pagar | Sí |
| image_pay | string | Ruta de imagen de pago | No |
| image_pay_url | string | URL completa de imagen | Calculado |
| real_pay_day | timestamp | Fecha real de pago | No |
| days_late | integer | Días de retraso | No (default: 0) |
| interest | decimal(15,2) | Interés | No |
| earnings | decimal(15,2) | Ganancias | No |
| pay | decimal(15,2) | Pago | No |
| real_pay | decimal(15,2) | Pago real | No |
| gross_payment | decimal(15,2) | Pago bruto | No |
| notes | text | Notas | No |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### companies

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre de la empresa | Sí |
| nombreComercial | string | Nombre comercial | No |
| address | text | Dirección | Sí |
| ubigueo | string | Ubigeo | No |
| departamento | string | Departamento | No |
| provincia | string | Provincia | No |
| distrito | string | Distrito | No |
| urbanizacion | string | Urbanización | No |
| codLocal | string | Código local | No |
| vat | string | VAT | Sí (único) |
| ident_fiscal | string(8) | Identificación fiscal | No |
| api_migo | string | API Migo | No |
| api_app | string | API App | No |
| currency_id | integer | ID de moneda | No |
| envio_real | boolean | Envío real | No (default: false) |
| genera_folio_sunat | boolean | Genera folio SUNAT | No (default: false) |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### currency

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| codigo | char(3) | Código (ej: USD, PEN) | Sí (único) |
| name | string | Nombre | Sí |
| signo | string(8) | Símbolo (ej: $, S/) | No |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### series

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre | Sí |
| serie | char(4) | Serie | Sí (único) |
| contador | integer | Contador | No (default: 0) |
| document_type | string(20) | Tipo: FACTURA, BOLETA, TICKET | No (default: TICKET) |
| header_pdf | text | Header PDF | No |
| bottom_pdf | text | Pie PDF | No |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### terms

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| codigo | string(20) | Código | Sí (único) |
| name | string | Nombre | Sí |
| description | text | Descripción | No |
| days | integer | Días | No (default: 0) |
| discount_percentage | decimal(5,2) | Porcentaje descuento | No (default: 0.00) |
| is_active | boolean | Activo | No (default: true) |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### taxes

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre | Sí |
| percentage | decimal(5,2) | Porcentaje (0-100) | Sí |
| is_active | boolean | Activo | No (default: true) |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### groups

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre | Sí |
| leader_id | integer | ID del líder | No |
| is_active | boolean | Activo | No (default: true) |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### leaders

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre | Sí |
| calificacion | integer | Calificación (0-100) | Sí |
| is_active | boolean | Activo | No (default: true) |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### periods

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre | Sí |
| days | integer | Días | Sí |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

### users

| Campo | Tipo | Descripción | Requerido |
|-------|------|-------------|-----------|
| id | integer | ID único | Auto |
| name | string | Nombre | Sí |
| email | string | Email | Sí (único) |
| password | string | Contraseña (hasheada) | Sí |
| image | string | Ruta de imagen | No |
| email_verified_at | timestamp | Email verificado | No |
| created_at | timestamp | Fecha creación | Auto |
| updated_at | timestamp | Fecha actualización | Auto |

---

## Endpoints

## Auth

### POST /auth/register

Registrar un nuevo usuario.

**Headers:**
```
Accept: application/json
Content-Type: application/json
```

**Body (JSON):**
```json
{
  "name": "Juan Pérez",
  "email": "juan@example.com",
  "password": "password123",
  "image": null
}
```

**Body (multipart/form-data) - Con imagen:**
```
name: Juan Pérez
email: juan@example.com
password: password123
image: [archivo]
```

**Validación:**
- `name`: required|string|max:255
- `email`: required|email|max:255|unique:users,email
- `password`: required|string|min:3
- `image`: nullable|image|mimes:jpg,jpeg,png,webp|max:4096

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "image": null,
    "created_at": "2026-01-15T10:00:00.000000Z",
    "updated_at": "2026-01-15T10:00:00.000000Z"
  },
  "mensaje": "Usuario Registrado"
}
```

**Ejemplo Flutter (Dio):**
```dart
final dio = Dio();
final formData = FormData.fromMap({
  'name': 'Juan Pérez',
  'email': 'juan@example.com',
  'password': 'password123',
  if (imageFile != null) 'image': await MultipartFile.fromFile(imageFile.path),
});

final response = await dio.post(
  'https://mich-loans.fullapps.us/api/v1/auth/register',
  data: formData,
  options: Options(
    headers: {'Accept': 'application/json'},
  ),
);
```

---

### POST /auth/login

Iniciar sesión.

**Headers:**
```
Accept: application/json
Content-Type: application/json
```

**Body:**
```json
{
  "email": "juan@example.com",
  "password": "password123"
}
```

**Validación:**
- `email`: required|email
- `password`: required|string

**Respuesta Exitosa (200):**
```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "image": "https://mich-loans.fullapps.us/storage/users/xxx.jpg",
    "token": "1|xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx"
  }
}
```

**Ejemplo Flutter:**
```dart
final response = await dio.post(
  'https://mich-loans.fullapps.us/api/v1/auth/login',
  data: {
    'email': 'juan@example.com',
    'password': 'password123',
  },
  options: Options(
    headers: {'Accept': 'application/json'},
  ),
);

final token = response.data['data']['token'];
// Guardar token para usar en siguientes requests
```

---

### POST /auth/logout

Cerrar sesión.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "message": "Sesión cerrada exitosamente"
}
```

**Ejemplo Flutter:**
```dart
await dio.post(
  'https://mich-loans.fullapps.us/api/v1/auth/logout',
  options: Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  ),
);
```

---

### GET /auth/me

Obtener información del usuario autenticado.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "email": "juan@example.com",
    "image": "users/xxx.jpg",
    "created_at": "2026-01-15T10:00:00.000000Z",
    "updated_at": "2026-01-15T10:00:00.000000Z"
  },
  "message": "Perfil obtenido exitosamente"
}
```

---

## Customers

### GET /customers

Listar clientes con filtros y paginación.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Query Parameters:**
- `name` (string): Buscar por nombre (case-insensitive)
- `group_id` (integer): Filtrar por grupo
- `identification_type` (string): dni, ruc, ce
- `vat` (string): Buscar por VAT
- `rfc` (string): Buscar por RFC
- `curp` (string): Buscar por CURP
- `email` (string): Buscar por email
- `is_active` (boolean): Filtrar por estado activo
- `sort_by` (string): Campo para ordenar (default: created_at)
- `sort_order` (string): asc o desc (default: desc)
- `per_page` (integer): Resultados por página (default: 15)

**Ejemplo:**
```
GET /customers?name=Juan&group_id=1&per_page=20&sort_by=name&sort_order=asc
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "current_page": 1,
    "data": [
      {
        "id": 1,
        "name": "Juan Pérez",
        "vat": "12345678",
        "email": "juan@example.com",
        "phone": "987654321",
        "address": "Calle 123",
        "city": "Lima",
        "state": "Lima",
        "country": "Perú",
        "postal_code": "15001",
        "rfc": null,
        "curp": null,
        "identification_type": "dni",
        "identification_number": "12345678",
        "birth_date": "1990-01-01",
        "gender": "male",
        "occupation": "Ingeniero",
        "notes": null,
        "photo": "customers/xxx.jpg",
        "photo_url": "https://mich-loans.fullapps.us/storage/customers/xxx.jpg",
        "is_active": true,
        "group_id": 1,
        "group": {
          "id": 1,
          "name": "Grupo A"
        },
        "created_at": "2026-01-15T10:00:00.000000Z",
        "updated_at": "2026-01-15T10:00:00.000000Z"
      }
    ],
    "per_page": 15,
    "total": 1
  }
}
```

**Ejemplo Flutter:**
```dart
final response = await dio.get(
  'https://mich-loans.fullapps.us/api/v1/customers',
  queryParameters: {
    'name': 'Juan',
    'group_id': 1,
    'per_page': 20,
  },
  options: Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  ),
);
```

---

### POST /customers

Crear un nuevo cliente.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
Content-Type: multipart/form-data (si hay foto)
```

**Body (JSON - sin foto):**
```json
{
  "name": "Juan Pérez",
  "vat": "12345678",
  "email": "juan@example.com",
  "phone": "987654321",
  "address": "Calle 123",
  "city": "Lima",
  "state": "Lima",
  "country": "Perú",
  "postal_code": "15001",
  "rfc": null,
  "curp": null,
  "identification_type": "dni",
  "identification_number": "12345678",
  "birth_date": "1990-01-01",
  "gender": "male",
  "occupation": "Ingeniero",
  "notes": null,
  "is_active": true,
  "group_id": 1
}
```

**Body (multipart/form-data - con foto):**
```
name: Juan Pérez
vat: 12345678
email: juan@example.com
phone: 987654321
address: Calle 123
city: Lima
state: Lima
country: Perú
postal_code: 15001
identification_type: dni
identification_number: 12345678
birth_date: 1990-01-01
gender: male
occupation: Ingeniero
is_active: true
group_id: 1
photo: [archivo]
```

**Validación:**
- `name`: required|string|max:255
- `vat`: nullable|string|max:255|unique:customers,vat
- `email`: nullable|email|max:255
- `phone`: nullable|string|max:20
- `address`: nullable|string|max:1000
- `city`: nullable|string|max:100
- `state`: nullable|string|max:100
- `country`: nullable|string|max:100
- `postal_code`: nullable|string|max:10
- `rfc`: nullable|string|max:13|unique:customers,rfc
- `curp`: nullable|string|max:18|unique:customers,curp
- `identification_type`: nullable|in:dni,ruc,ce
- `identification_number`: nullable|string
- `birth_date`: nullable|date
- `gender`: nullable|in:male,female,other
- `occupation`: nullable|string|max:100
- `notes`: nullable|string
- `photo`: nullable|image|mimes:jpg,jpeg,png,webp|max:5120
- `is_active`: nullable|boolean
- `group_id`: nullable|integer|exists:groups,id

**Respuesta Exitosa (201):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "vat": "12345678",
    "email": "juan@example.com",
    "phone": "987654321",
    "photo": "customers/xxx.jpg",
    "photo_url": "https://mich-loans.fullapps.us/storage/customers/xxx.jpg",
    "group": {
      "id": 1,
      "name": "Grupo A"
    },
    "created_at": "2026-01-15T10:00:00.000000Z",
    "updated_at": "2026-01-15T10:00:00.000000Z"
  },
  "message": "Cliente creado exitosamente"
}
```

**Ejemplo Flutter:**
```dart
final formData = FormData.fromMap({
  'name': 'Juan Pérez',
  'vat': '12345678',
  'email': 'juan@example.com',
  'phone': '987654321',
  'address': 'Calle 123',
  'city': 'Lima',
  'state': 'Lima',
  'country': 'Perú',
  'postal_code': '15001',
  'identification_type': 'dni',
  'identification_number': '12345678',
  'birth_date': '1990-01-01',
  'gender': 'male',
  'occupation': 'Ingeniero',
  'is_active': true,
  'group_id': 1,
  if (photoFile != null) 'photo': await MultipartFile.fromFile(photoFile.path),
});

final response = await dio.post(
  'https://mich-loans.fullapps.us/api/v1/customers',
  data: formData,
  options: Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  ),
);
```

---

### GET /customers/{id}

Obtener un cliente específico.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "vat": "12345678",
    "email": "juan@example.com",
    "phone": "987654321",
    "photo_url": "https://mich-loans.fullapps.us/storage/customers/xxx.jpg",
    "group": {
      "id": 1,
      "name": "Grupo A"
    },
    "created_at": "2026-01-15T10:00:00.000000Z",
    "updated_at": "2026-01-15T10:00:00.000000Z"
  }
}
```

---

### PUT /customers/{id}

Actualizar un cliente.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
Content-Type: multipart/form-data (si hay foto)
```

**Body:** Mismo formato que POST, pero todos los campos son opcionales (excepto los requeridos si se envían).

**Nota:** Si envías una nueva foto, la anterior se elimina automáticamente.

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez Actualizado",
    "photo_url": "https://mich-loans.fullapps.us/storage/customers/yyy.jpg",
    ...
  },
  "message": "Cliente actualizado exitosamente"
}
```

**Ejemplo Flutter (con _method para PUT):**
```dart
final formData = FormData.fromMap({
  '_method': 'PUT',
  'name': 'Juan Pérez Actualizado',
  if (newPhotoFile != null) 'photo': await MultipartFile.fromFile(newPhotoFile.path),
});

final response = await dio.post(
  'https://mich-loans.fullapps.us/api/v1/customers/1',
  data: formData,
  options: Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  ),
);
```

---

### DELETE /customers/{id}

Eliminar un cliente.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "message": "Cliente eliminado exitosamente"
}
```

**Error (409) - Cliente con préstamos:**
```json
{
  "status": false,
  "success": false,
  "message": "No se puede eliminar el cliente porque tiene préstamos asignados."
}
```

**Ejemplo Flutter:**
```dart
try {
  await dio.delete(
    'https://mich-loans.fullapps.us/api/v1/customers/1',
    options: Options(
      headers: {
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
    ),
  );
} on DioException catch (e) {
  if (e.response?.statusCode == 409) {
    // Cliente tiene préstamos
    print('No se puede eliminar: ${e.response?.data['message']}');
  }
}
```

---

### GET /customers/search

Buscar clientes (búsqueda general).

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Query Parameters:**
- `query` (string, required): Término de búsqueda

**Búsqueda en:** name, vat, rfc, curp, email

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Juan Pérez",
      "vat": "12345678",
      "rfc": null,
      "curp": null,
      "phone": "987654321",
      "email": "juan@example.com",
      "photo": "customers/xxx.jpg",
      "photo_url": "https://mich-loans.fullapps.us/storage/customers/xxx.jpg"
    }
  ]
}
```

**Límite:** Máximo 10 resultados

---

### GET /customers/search/by-name

Buscar clientes por nombre.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Query Parameters:**
- `name` (string, required): Nombre a buscar
- `limit` (integer): Límite de resultados (1-50, default: 20)

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Juan Pérez",
      "vat": "12345678",
      "rfc": null,
      "curp": null,
      "phone": "987654321",
      "email": "juan@example.com",
      "address": "Calle 123",
      "city": "Lima",
      "state": "Lima",
      "photo": "customers/xxx.jpg",
      "photo_url": "https://mich-loans.fullapps.us/storage/customers/xxx.jpg",
      "is_active": true,
      "group_id": 1,
      "group": {
        "id": 1,
        "name": "Grupo A"
      }
    }
  ],
  "count": 1
}
```

---

### GET /customers/{customer}/statistics

Obtener estadísticas de un cliente.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "total_orders": 0,
    "total_spent": 0.00,
    "average_order_value": 0.00,
    "last_order_date": null,
    "last_order_total": 0.00
  }
}
```

---

### GET /public/consulta-cliente

Consulta pública de créditos por cliente (NO requiere autenticación).

**Headers:**
```
Accept: application/json
```

**Query Parameters:**
- `identification_number` (string): Número de identificación (required_without:vat)
- `vat` (string): VAT (required_without:identification_number)

**Ejemplo:**
```
GET /public/consulta-cliente?vat=12345678
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "customer": {
      "id": 1,
      "name": "Juan Pérez",
      "vat": "12345678",
      "email": "juan@example.com",
      "phone": "987654321",
      "photo_url": "https://mich-loans.fullapps.us/storage/customers/xxx.jpg",
      "group": {
        "id": 1,
        "name": "Grupo A"
      }
    },
    "loans": [
      {
        "id": 1,
        "client_id": 1,
        "loan_amount": 10000.00,
        "total_amount": 12000.00,
        "status": "open",
        "payments": 5000.00,
        "balance": 7000.00,
        "loan_details": [
          {
            "id": 1,
            "loan_id": 1,
            "pay_day": "2026-01-20T00:00:00.000000Z",
            "amount_to_pay": 2000.00,
            "real_pay": 2000.00,
            "real_pay_day": "2026-01-20T00:00:00.000000Z",
            "image_pay_url": "https://mich-loans.fullapps.us/storage/loan-payments/xxx.jpg",
            "gross_payment": 2000.00
          }
        ]
      }
    ],
    "summary": {
      "total_loans": 1,
      "active_loans": 1,
      "closed_loans": 0,
      "total_loan_amount": 10000.00,
      "total_paid": 5000.00,
      "total_balance": 7000.00
    }
  },
  "message": "Consulta realizada exitosamente"
}
```

**Error (404):**
```json
{
  "status": false,
  "success": false,
  "message": "Cliente no encontrado"
}
```

---

## Loans

### GET /loans

Listar préstamos con filtros y paginación.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
```

**Query Parameters:**
- `user_id` (integer): Filtrar por usuario
- `client_id` (integer): Filtrar por cliente
- `term_id` (integer): Filtrar por término de pago
- `tax_id` (integer): Filtrar por impuesto
- `group_id` (integer): Filtrar por grupo
- `period_id` (integer): Filtrar por período
- `date_from` (date): Fecha desde
- `date_to` (date): Fecha hasta
- `sort_by` (string): Campo para ordenar (default: date)
- `sort_order` (string): asc o desc (default: desc)
- `per_page` (integer): Resultados por página (default: 15)

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "current_page": 1,
    "data": [
      {
        "id": 1,
        "user_id": 1,
        "client_id": 1,
        "term_id": 1,
        "tax_id": 1,
        "group_id": 1,
        "period_id": 1,
        "date": "2026-01-15T10:00:00.000000Z",
        "date_init": "2026-01-15T00:00:00.000000Z",
        "date_final": "2026-07-15T00:00:00.000000Z",
        "loan_amount": 10000.00,
        "tax_amount": 1800.00,
        "extra_tax_amount": 0.00,
        "total_amount": 11800.00,
        "pay_amount": 1966.67,
        "profil_amount": 0.00,
        "quotas": 6,
        "status": "open",
        "percent": 0,
        "payments": 5000.00,
        "balance": 6800.00,
        "user": {
          "id": 1,
          "name": "Admin"
        },
        "client": {
          "id": 1,
          "name": "Juan Pérez"
        },
        "term": {
          "id": 1,
          "name": "30 días"
        },
        "tax": {
          "id": 1,
          "name": "IGV",
          "percentage": 18.00
        },
        "group": {
          "id": 1,
          "name": "Grupo A"
        },
        "period": {
          "id": 1,
          "name": "Mensual",
          "days": 30
        },
        "created_at": "2026-01-15T10:00:00.000000Z",
        "updated_at": "2026-01-15T10:00:00.000000Z"
      }
    ],
    "per_page": 15,
    "total": 1
  }
}
```

---

### POST /loans

Crear un nuevo préstamo.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
Content-Type: application/json
```

**Body:**
```json
{
  "user_id": 1,
  "client_id": 1,
  "term_id": 1,
  "tax_id": 1,
  "date": "2026-01-15",
  "date_init": "2026-01-15",
  "date_final": "2026-07-15",
  "group_id": 1,
  "period_id": 1,
  "loan_amount": 10000.00,
  "tax_amount": 1800.00,
  "extra_tax_amount": 0.00,
  "total_amount": 11800.00,
  "pay_amount": 1966.67,
  "profil_amount": 0.00,
  "quotas": 6,
  "quotes": 6,
  "status": "open",
  "percent": 0,
  "payments": 0.00,
  "balance": 11800.00
}
```

**Validación:**
- `user_id`: nullable|integer|exists:users,id
- `client_id`: nullable|integer|exists:customers,id
- `term_id`: nullable|integer|exists:terms,id
- `tax_id`: nullable|integer|exists:taxes,id
- `date`: nullable|date
- `date_init`: nullable|date
- `date_final`: nullable|date|after_or_equal:date_init
- `group_id`: nullable|integer|exists:groups,id
- `period_id`: nullable|integer|exists:periods,id
- `loan_amount`: required|numeric|min:0
- `tax_amount`: nullable|numeric|min:0
- `extra_tax_amount`: nullable|numeric|min:0
- `total_amount`: nullable|numeric|min:0
- `pay_amount`: nullable|numeric|min:0
- `profil_amount`: nullable|numeric|min:0
- `quotas`: nullable|integer|min:0
- `quotes`: nullable|integer|min:0 (alias de quotas)
- `status`: nullable|string|in:open,close,canceled,in process
- `percent`: nullable|integer|min:0|max:100
- `payments`: nullable|numeric|min:0
- `balance`: nullable|numeric|min:0

**Nota:** Si envías `tax_id` y `loan_amount` pero no `tax_amount`, el sistema calculará automáticamente el `tax_amount` basado en el porcentaje del impuesto.

**Respuesta Exitosa (201):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "loan_amount": 10000.00,
    "total_amount": 11800.00,
    "status": "open",
    "client": { ... },
    "term": { ... },
    "tax": { ... },
    ...
  },
  "message": "Préstamo creado exitosamente"
}
```

---

### GET /loans/{id}

Obtener un préstamo específico.

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "loan_amount": 10000.00,
    "client": { ... },
    "term": { ... },
    ...
  }
}
```

---

### PUT /loans/{id}

Actualizar un préstamo.

**Body:** Mismo formato que POST, pero todos los campos son opcionales.

**Nota:** Si actualizas `tax_id` o `loan_amount`, el sistema recalculará automáticamente `tax_amount` y `total_amount` si no los envías.

---

### DELETE /loans/{id}

Eliminar un préstamo.

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "message": "Préstamo eliminado exitosamente"
}
```

---

### GET /loans/search-by-client

Buscar préstamos por cliente.

**Query Parameters:**
- `client_id` (integer, required): ID del cliente

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "loan_amount": 10000.00,
      "client": { ... },
      ...
    }
  ]
}
```

---

### GET /loans/statistics

Obtener estadísticas de préstamos.

**Query Parameters:**
- `client_id` (integer): Filtrar por cliente
- `date_from` (date): Fecha desde
- `date_to` (date): Fecha hasta

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "total_loans": 10,
    "total_loan_amount": 100000.00,
    "total_tax_amount": 18000.00,
    "total_extra_tax_amount": 0.00,
    "total_amount": 118000.00,
    "average_loan_amount": 10000.00
  }
}
```

---

## Loan Details

### GET /loans-details

Listar detalles de préstamo con filtros y paginación.

**Query Parameters:**
- `loan_id` (integer): Filtrar por préstamo
- `pay_day_from` (date): Fecha de pago desde
- `pay_day_to` (date): Fecha de pago hasta
- `days_late` (integer): Filtrar por días de retraso
- `has_late` (boolean): Filtrar por pagos con retraso
- `sort_by` (string): Campo para ordenar (default: pay_day)
- `sort_order` (string): asc o desc (default: asc)
- `per_page` (integer): Resultados por página (default: 15)

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "current_page": 1,
    "data": [
      {
        "id": 1,
        "loan_id": 1,
        "line": 1,
        "pay_day": "2026-01-20T00:00:00.000000Z",
        "amount_to_pay": 2000.00,
        "image_pay": "loan-payments/xxx.jpg",
        "image_pay_url": "https://mich-loans.fullapps.us/storage/loan-payments/xxx.jpg",
        "real_pay_day": "2026-01-20T00:00:00.000000Z",
        "days_late": 0,
        "interest": 0.00,
        "earnings": 0.00,
        "pay": 2000.00,
        "real_pay": 2000.00,
        "gross_payment": 2000.00,
        "notes": null,
        "loan": {
          "id": 1,
          "loan_amount": 10000.00
        },
        "created_at": "2026-01-15T10:00:00.00000000Z",
        "updated_at": "2026-01-15T10:00:00.00000000Z"
      }
    ]
  }
}
```

---

### POST /loans-details

Crear un nuevo detalle de préstamo.

**Headers:**
```
Accept: application/json
Authorization: Bearer {token}
Content-Type: multipart/form-data (si hay imagen)
```

**Body (JSON - sin imagen):**
```json
{
  "loan_id": 1,
  "line": 1,
  "pay_day": "2026-01-20",
  "amount_to_pay": 2000.00,
  "real_pay_day": "2026-01-20",
  "days_late": 0,
  "interest": 0.00,
  "earnings": 0.00,
  "pay": 2000.00,
  "real_pay": 2000.00,
  "gross_payment": 2000.00,
  "notes": null
}
```

**Body (multipart/form-data - con imagen):**
```
loan_id: 1
line: 1
pay_day: 2026-01-20
amount_to_pay: 2000.00
real_pay_day: 2026-01-20
days_late: 0
interest: 0.00
earnings: 0.00
pay: 2000.00
real_pay: 2000.00
gross_payment: 2000.00
notes: null
image_pay: [archivo]
```

**Validación:**
- `loan_id`: required|integer|exists:loans,id
- `line`: nullable|integer|min:0
- `pay_day`: nullable|date
- `amount_to_pay`: required|numeric|min:0
- `image_pay`: nullable|image|mimes:jpg,jpeg,png,webp|max:5120
- `real_pay_day`: nullable|date
- `days_late`: nullable|integer|min:0
- `interest`: nullable|numeric|min:0
- `earnings`: nullable|numeric|min:0
- `pay`: nullable|numeric|min:0
- `real_pay`: nullable|numeric|min:0
- `gross_payment`: nullable|numeric|min:0
- `notes`: nullable|string

**Respuesta Exitosa (201):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "loan_id": 1,
    "amount_to_pay": 2000.00,
    "image_pay": "loan-payments/xxx.jpg",
    "image_pay_url": "https://mich-loans.fullapps.us/storage/loan-payments/xxx.jpg",
    "gross_payment": 2000.00,
    ...
  },
  "message": "Detalle de préstamo creado exitosamente"
}
```

**Ejemplo Flutter:**
```dart
final formData = FormData.fromMap({
  'loan_id': 1,
  'line': 1,
  'pay_day': '2026-01-20',
  'amount_to_pay': 2000.00,
  'real_pay': 2000.00,
  'real_pay_day': '2026-01-20',
  'gross_payment': 2000.00,
  if (imageFile != null) 'image_pay': await MultipartFile.fromFile(imageFile.path),
});

final response = await dio.post(
  'https://mich-loans.fullapps.us/api/v1/loans-details',
  data: formData,
  options: Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  ),
);
```

---

### GET /loans-details/{id}

Obtener un detalle de préstamo específico.

**Respuesta:** Similar a GET /loans-details pero con un solo objeto.

---

### PUT /loans-details/{id}

Actualizar un detalle de préstamo.

**Body:** Mismo formato que POST, pero todos los campos son opcionales.

**Nota:** Si envías una nueva imagen, la anterior se elimina automáticamente.

**Ejemplo Flutter (con _method para PUT):**
```dart
final formData = FormData.fromMap({
  '_method': 'PUT',
  'real_pay': 5.00,
  'real_pay_day': '2026-01-02',
  if (imageFile != null) 'image_pay': await MultipartFile.fromFile(imageFile.path),
});

final response = await dio.post(
  'https://mich-loans.fullapps.us/api/v1/loans-details/551',
  data: formData,
  options: Options(
    headers: {
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    },
  ),
);
```

---

### DELETE /loans-details/{id}

Eliminar un detalle de préstamo.

**Nota:** La imagen asociada se elimina automáticamente del storage.

---

### GET /loans-details/by-loan/{loanId}

Obtener todos los detalles de un préstamo específico.

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "loan_id": 1,
      "pay_day": "2026-01-20T00:00:00.000000Z",
      "amount_to_pay": 2000.00,
      "image_pay_url": "https://mich-loans.fullapps.us/storage/loan-payments/xxx.jpg",
      "gross_payment": 2000.00,
      ...
    }
  ],
  "message": "Detalles de préstamo obtenidos exitosamente"
}
```

**Orden:** Ordenados por `pay_day` ascendente.

---

## Companies

### GET /companies

Listar todas las empresas.

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Mi Empresa",
      "nombreComercial": "Mi Empresa S.A.C.",
      "address": "Calle 123",
      "vat": "20123456789",
      "currency_id": 1,
      "currency": {
        "id": 1,
        "codigo": "PEN",
        "name": "Sol Peruano",
        "signo": "S/"
      },
      "created_at": "2026-01-15T10:00:00.000000Z",
      "updated_at": "2026-01-15T10:00:00.000000Z"
    }
  ]
}
```

---

### POST /companies/create

Crear una nueva empresa.

**Body:**
```json
{
  "name": "Mi Empresa",
  "nombreComercial": "Mi Empresa S.A.C.",
  "address": "Calle 123",
  "vat": "20123456789",
  "currency_id": 1
}
```

---

### POST /companies/create-minimal

Crear una empresa con datos mínimos.

**Body:**
```json
{
  "name": "Mi Empresa",
  "vat": "20123456789"
}
```

---

### GET /companies/{id}

Obtener una empresa específica.

---

### PUT /companies/update/{id}

Actualizar una empresa.

---

### DELETE /companies/delete/{id}

Eliminar una empresa.

---

## Currency

### GET /currency

Listar todas las monedas.

**Respuesta Exitosa (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "codigo": "PEN",
      "name": "Sol Peruano",
      "signo": "S/",
      "created_at": "2026-01-15T10:00:00.000000Z",
      "updated_at": "2026-01-15T10:00:00.000000Z"
    }
  ]
}
```

---

### POST /currency

Crear una nueva moneda.

**Body:**
```json
{
  "codigo": "USD",
  "name": "Dólar Estadounidense",
  "signo": "$"
}
```

**Validación:**
- `codigo`: required|string|size:3|unique:currency,codigo
- `name`: required|string|max:100
- `signo`: nullable|string|max:8

---

### GET /currency/{id}

Obtener una moneda específica.

---

### PUT /currency/{id}

Actualizar una moneda.

---

### DELETE /currency/{id}

Eliminar una moneda.

**Nota:** No se puede eliminar si está asignada a una empresa y hay préstamos en el sistema.

---

### GET /currency/default/code

Obtener el código de la moneda por defecto (de la empresa).

**Respuesta Exitosa (200):**
```json
{
  "success": true,
  "data": {
    "codigo": "PEN",
    "name": "Sol Peruano",
    "signo": "S/"
  }
}
```

---

## Series

### GET /series

Listar todas las series.

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Serie A",
      "serie": "0001",
      "contador": 10,
      "document_type": "FACTURA",
      "header_pdf": null,
      "bottom_pdf": null,
      "created_at": "2026-01-15T10:00:00.000000Z",
      "updated_at": "2026-01-15T10:00:00.000000Z"
    }
  ]
}
```

---

### POST /series/create

Crear una nueva serie.

**Body:**
```json
{
  "name": "Serie A",
  "serie": "0001",
  "contador": 0,
  "document_type": "FACTURA",
  "header_pdf": null,
  "bottom_pdf": null
}
```

**Validación:**
- `name`: required|string|max:255
- `serie`: required|string|size:4|unique:series,serie
- `contador`: nullable|integer|min:0
- `document_type`: nullable|string|in:FACTURA,BOLETA,TICKET

---

### GET /series/{id}

Obtener una serie específica.

---

### PUT /series/update/{id}

Actualizar una serie.

---

### DELETE /series/delete/{id}

Eliminar una serie.

**Nota:** No se puede eliminar si hay préstamos en el sistema.

---

### POST /series/show-by-serie

Obtener una serie por código de serie.

**Body:**
```json
{
  "serie": "0001"
}
```

---

### PUT /series/update-by-serie

Actualizar una serie por código de serie.

**Body:**
```json
{
  "serie": "0001",
  "name": "Serie A Actualizada",
  "new_serie": "0002",
  "contador": 5
}
```

---

### DELETE /series/delete-by-serie

Eliminar una serie por código de serie.

**Body:**
```json
{
  "serie": "0001"
}
```

---

### POST /series/get-by-serie

Obtener información de una serie por código.

**Body:**
```json
{
  "serie": "0001"
}
```

**Respuesta:**
```json
{
  "status": true,
  "success": true,
  "data": {
    "name": "Serie A",
    "header_pdf": null,
    "bottom_pdf": null
  }
}
```

---

### POST /series/get-next-folio

Obtener el siguiente folio de una serie (incrementa el contador).

**Body:**
```json
{
  "serie": "0001"
}
```

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": {
    "serie": "0001",
    "name": "Serie A",
    "document_type": "FACTURA",
    "current_counter": 10,
    "next_folio": 11,
    "updated_at": "2026-01-15T10:00:00.000000Z"
  },
  "message": "Siguiente folio obtenido exitosamente"
}
```

---

## Terms

### GET /terms

Listar términos de pago con filtros y paginación.

**Query Parameters:**
- `name` (string): Buscar por nombre
- `days` (integer): Filtrar por días
- `sort_by` (string): Campo para ordenar (default: days)
- `sort_order` (string): asc o desc (default: asc)
- `per_page` (integer): Resultados por página (default: 15)

---

### POST /terms

Crear un nuevo término de pago.

**Body:**
```json
{
  "codigo": "CONTADO",
  "name": "Contado",
  "description": "Pago al contado",
  "days": 0,
  "discount_percentage": 0.00,
  "is_active": true
}
```

---

### GET /terms/{id}

Obtener un término de pago específico.

---

### PUT /terms/{id}

Actualizar un término de pago.

---

### DELETE /terms/{id}

Eliminar un término de pago.

**Nota:** No se puede eliminar si tiene préstamos asignados.

---

### GET /terms/search

Buscar términos de pago.

**Query Parameters:**
- `query` (string, required): Término de búsqueda (mínimo 2 caracteres)

**Límite:** Máximo 10 resultados

---

### GET /terms/get-all-for-select

Obtener todos los términos para select (formato simplificado).

**Respuesta Exitosa (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Contado",
      "days": 0
    }
  ],
  "message": "Términos de pago obtenidos exitosamente"
}
```

---

### GET /terms/get-by-codigo

Obtener un término por código.

**Query Parameters:**
- `codigo` (string, required): Código del término

---

### POST /terms/bulk-update

Actualización masiva de términos.

**Body:**
```json
{
  "terms": [
    {
      "id": 1,
      "name": "Contado Actualizado",
      "days": 0
    },
    {
      "codigo": "CREDITO",
      "name": "Crédito",
      "days": 30
    }
  ]
}
```

---

### PUT /terms/update-by-codigo

Actualizar un término por código.

**Body:**
```json
{
  "codigo": "CONTADO",
  "name": "Contado Actualizado",
  "days": 0
}
```

---

### DELETE /terms/destroy-by-codigo

Eliminar un término por código.

**Body:**
```json
{
  "codigo": "CONTADO"
}
```

---

### GET /terms/{id}/orders

Obtener órdenes asociadas a un término (si existe tabla orders).

---

## Taxes

### GET /taxes

Listar impuestos con filtros y paginación.

**Query Parameters:**
- `name` (string): Buscar por nombre
- `is_active` (boolean): Filtrar por estado activo
- `sort_by` (string): Campo para ordenar (default: name)
- `sort_order` (string): asc o desc (default: asc)
- `per_page` (integer): Resultados por página (default: 15)

---

### POST /taxes

Crear un nuevo impuesto.

**Body:**
```json
{
  "name": "IGV",
  "percentage": 18.00,
  "is_active": true
}
```

**Validación:**
- `name`: required|string|max:255
- `percentage`: required|numeric|min:0|max:100
- `is_active`: nullable|boolean

---

### GET /taxes/{id}

Obtener un impuesto específico.

---

### PUT /taxes/{id}

Actualizar un impuesto.

---

### DELETE /taxes/{id}

Eliminar un impuesto.

**Nota:** No se puede eliminar si tiene préstamos asignados.

---

### GET /taxes/search

Buscar impuestos por nombre.

**Query Parameters:**
- `q` (string, required): Término de búsqueda (mínimo 2 caracteres)

**Límite:** Máximo 10 resultados

---

### GET /taxes/active

Obtener todos los impuestos activos.

---

### GET /taxes/get-all-for-select

Obtener todos los impuestos para select (formato simplificado).

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "value": 1,
      "label": "IGV (18.00%)",
      "name": "IGV",
      "percentage": 18.00
    }
  ]
}
```

---

## Groups

### GET /groups

Listar grupos con filtros y paginación.

**Query Parameters:**
- `name` (string): Buscar por nombre
- `is_active` (boolean): Filtrar por estado activo
- `leader_id` (integer): Filtrar por líder
- `sort_by` (string): Campo para ordenar (default: name)
- `sort_order` (string): asc o desc (default: asc)
- `per_page` (integer): Resultados por página (default: 15)

**Respuesta:** Incluye relaciones `leader` y `customers`, y `customers_count`.

---

### POST /groups

Crear un nuevo grupo.

**Body:**
```json
{
  "name": "Grupo A",
  "leader_id": 1,
  "is_active": true,
  "customers": [1, 2, 3]
}
```

**Validación:**
- `name`: required|string|max:255
- `leader_id`: nullable|integer|exists:leaders,id
- `is_active`: nullable|boolean
- `customers`: nullable|array
- `customers.*`: integer|exists:customers,id

**Nota:** El campo `customers` es un array de IDs de clientes que se asignarán al grupo.

---

### GET /groups/{id}

Obtener un grupo específico.

---

### PUT /groups/{id}

Actualizar un grupo.

**Body:** Mismo formato que POST.

---

### DELETE /groups/{id}

Eliminar un grupo.

**Nota:** No se puede eliminar si tiene préstamos o clientes asignados.

---

### GET /groups/search

Buscar grupos por nombre.

**Query Parameters:**
- `q` (string, required): Término de búsqueda (mínimo 2 caracteres)

**Límite:** Máximo 10 resultados

---

### GET /groups/active

Obtener todos los grupos activos.

---

### GET /groups/get-all-for-select

Obtener todos los grupos para select (formato simplificado).

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "value": 1,
      "label": "Grupo A - Juan Líder",
      "name": "Grupo A",
      "leader_id": 1,
      "leader_name": "Juan Líder",
      "customers_count": 5
    }
  ]
}
```

---

## Leaders

### GET /leaders

Listar líderes con filtros y paginación.

**Query Parameters:**
- `name` (string): Buscar por nombre
- `is_active` (boolean): Filtrar por estado activo
- `calificacion_min` (integer): Calificación mínima
- `calificacion_max` (integer): Calificación máxima
- `sort_by` (string): Campo para ordenar (default: name)
- `sort_order` (string): asc o desc (default: asc)
- `per_page` (integer): Resultados por página (default: 15)

---

### POST /leaders

Crear un nuevo líder.

**Body:**
```json
{
  "name": "Juan Líder",
  "calificacion": 85,
  "is_active": true
}
```

**Validación:**
- `name`: required|string|max:255
- `calificacion`: required|integer|min:0|max:100
- `is_active`: nullable|boolean

---

### GET /leaders/{id}

Obtener un líder específico.

---

### PUT /leaders/{id}

Actualizar un líder.

---

### DELETE /leaders/{id}

Eliminar un líder.

**Nota:** No se puede eliminar si tiene grupos asignados (especialmente si esos grupos tienen préstamos).

---

### GET /leaders/search

Buscar líderes por nombre.

**Query Parameters:**
- `q` (string, required): Término de búsqueda (mínimo 2 caracteres)

**Límite:** Máximo 10 resultados

---

### GET /leaders/active

Obtener todos los líderes activos.

---

### GET /leaders/get-all-for-select

Obtener todos los líderes para select (formato simplificado).

**Respuesta Exitosa (200):**
```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "value": 1,
      "label": "Juan Líder (85)",
      "name": "Juan Líder",
      "calificacion": 85
    }
  ]
}
```

---

### GET /leaders/get-by-calificacion

Obtener líderes por rango de calificación.

**Query Parameters:**
- `min` (integer, required): Calificación mínima (0-100)
- `max` (integer, required): Calificación máxima (0-100)

---

## Periods

### GET /periods

Listar períodos con filtros y paginación.

**Query Parameters:**
- `name` (string): Buscar por nombre
- `days` (integer): Filtrar por días
- `sort_by` (string): Campo para ordenar (default: days)
- `sort_order` (string): asc o desc (default: asc)
- `per_page` (integer): Resultados por página (default: 15)

---

### POST /periods

Crear un nuevo período.

**Body:**
```json
{
  "name": "Mensual",
  "days": 30
}
```

**Validación:**
- `name`: required|string|max:255
- `days`: required|integer|min:1

---

### GET /periods/{id}

Obtener un período específico.

---

### PUT /periods/{id}

Actualizar un período.

---

### DELETE /periods/{id}

Eliminar un período.

---

### GET /periods/search

Buscar períodos por nombre.

**Query Parameters:**
- `query` (string, required): Término de búsqueda (mínimo 2 caracteres)

**Límite:** Máximo 10 resultados

---

### GET /periods/get-all-for-select

Obtener todos los períodos para select (formato simplificado).

**Respuesta Exitosa (200):**
```json
{
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Mensual",
      "days": 30
    }
  ],
  "message": "Periodos obtenidos exitosamente"
}
```

---

## Notas Importantes para Flutter

### 1. Manejo de Imágenes

**Subir imagen:**
```dart
final formData = FormData.fromMap({
  'campo': 'valor',
  'image': await MultipartFile.fromFile(imagePath),
});
```

**Mostrar imagen:**
```dart
Image.network(
  'https://mich-loans.fullapps.us/storage/customers/xxx.jpg',
  errorBuilder: (context, error, stackTrace) {
    return Icon(Icons.error);
  },
)
```

### 2. Manejo de Errores

```dart
try {
  final response = await dio.get(url);
  // Procesar respuesta exitosa
} on DioException catch (e) {
  if (e.response != null) {
    // Error del servidor
    final statusCode = e.response!.statusCode;
    final errorData = e.response!.data;
    
    if (statusCode == 422) {
      // Error de validación
      final errors = errorData['errors'];
      // Mostrar errores de validación
    } else if (statusCode == 409) {
      // Conflicto (ej: cliente con préstamos)
      final message = errorData['message'];
      // Mostrar mensaje
    }
  } else {
    // Error de red
    print('Error de red: ${e.message}');
  }
}
```

### 3. Autenticación

```dart
class ApiService {
  static String? _token;
  
  static Dio get dio {
    final dio = Dio(BaseOptions(
      baseUrl: 'https://mich-loans.fullapps.us/api/v1',
      headers: {
        'Accept': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      },
    ));
    
    return dio;
  }
  
  static Future<void> login(String email, String password) async {
    final response = await dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });
    
    _token = response.data['data']['token'];
    // Guardar token en SharedPreferences
  }
  
  static Future<void> logout() async {
    await dio.post('/auth/logout');
    _token = null;
    // Eliminar token de SharedPreferences
  }
}
```

### 4. Paginación

```dart
class PaginatedResponse<T> {
  final List<T> data;
  final int currentPage;
  final int lastPage;
  final int total;
  final int perPage;
  
  PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic>) fromJson,
  ) : data = (json['data']['data'] as List)
          .map((item) => fromJson(item))
          .toList(),
      currentPage = json['data']['current_page'],
      lastPage = json['data']['last_page'],
      total = json['data']['total'],
      perPage = json['data']['per_page'];
}
```

### 5. URLs de Imágenes

Las URLs de imágenes se generan automáticamente y se incluyen en las respuestas como `photo_url` o `image_pay_url`. Usa estas URLs directamente en `Image.network()` o `CachedNetworkImage`.

**Ejemplo:**
```dart
CachedNetworkImage(
  imageUrl: customer['photo_url'] ?? '',
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.person),
)
```

---

## Conclusión

Este documento cubre todos los endpoints disponibles en la API. Para cualquier duda o problema, revisa los códigos de estado HTTP y los mensajes de error que retorna el servidor.

**Importante:**
- Todos los endpoints (excepto `/public/consulta-cliente`) requieren autenticación
- Las imágenes se suben usando `multipart/form-data`
- Las URLs de imágenes se generan automáticamente en las respuestas
- Los errores de validación retornan un objeto `errors` con los campos y mensajes
- Algunas operaciones de eliminación pueden fallar si hay relaciones (ej: cliente con préstamos)
