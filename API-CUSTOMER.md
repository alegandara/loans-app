# API de Clientes (Customers)

Documentación completa de los endpoints para la gestión de clientes en el sistema multi-tenant.

**Base URL:** `https://{subdomain}.fullapps.us/api/v1`

**Autenticación:** La mayoría de endpoints requieren autenticación mediante Bearer Token (Sanctum). El endpoint de consulta pública no requiere autenticación.

---

## Tabla de Contenidos

1. [Listar Clientes](#1-listar-clientes)
2. [Crear Cliente](#2-crear-cliente)
3. [Mostrar Cliente Específico](#3-mostrar-cliente-específico)
4. [Actualizar Cliente](#4-actualizar-cliente)
5. [Eliminar Cliente](#5-eliminar-cliente)
6. [Buscar Clientes](#6-buscar-clientes)
7. [Buscar Clientes por Nombre](#7-buscar-clientes-por-nombre)
8. [Estadísticas del Cliente](#8-estadísticas-del-cliente)
9. [Consulta Pública de Cliente](#9-consulta-pública-de-cliente)
10. [Clientes por Mensajero](#10-clientes-por-mensajero)

---

## 1. Listar Clientes

Obtiene una lista paginada de clientes con opciones de filtrado y ordenamiento.

### Endpoint

```
GET /api/v1/customers
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Query

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `group_id` | integer | No | Filtrar por ID de grupo |
| `messenger_id` | integer | No | Filtrar por ID de mensajero |
| `name` | string | No | Buscar por nombre (búsqueda parcial, case-insensitive) |
| `identification_type` | string | No | Filtrar por tipo de identificación (`dni`, `ruc`, `ce`) |
| `vat` | string | No | Buscar por VAT (búsqueda parcial, case-insensitive) |
| `rfc` | string | No | Buscar por RFC (búsqueda parcial, case-insensitive) |
| `curp` | string | No | Buscar por CURP (búsqueda parcial, case-insensitive) |
| `email` | string | No | Buscar por email (búsqueda parcial, case-insensitive) |
| `is_active` | boolean | No | Filtrar por estado activo/inactivo |
| `sort_by` | string | No | Campo para ordenar (default: `created_at`) |
| `sort_order` | string | No | Orden (`asc` o `desc`, default: `desc`) |
| `per_page` | integer | No | Resultados por página (default: 15) |

### Ejemplo de Petición

#### cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers?name=Juan&is_active=true&per_page=10' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers?name=Juan&is_active=true&per_page=10', {
  method: 'GET',
  headers: {
    'Accept': 'application/json',
    'Authorization': 'Bearer YOUR_TOKEN_HERE'
  }
});

const data = await response.json();
console.log(data);
```

#### React (Axios)

```javascript
import axios from 'axios';

const getCustomers = async (filters = {}) => {
  try {
    const response = await axios.get('https://mich-loans.fullapps.us/api/v1/customers', {
      params: filters,
      headers: {
        'Accept': 'application/json',
        'Authorization': `Bearer ${localStorage.getItem('token')}`
      }
    });
    return response.data;
  } catch (error) {
    console.error('Error al obtener clientes:', error.response?.data);
    throw error;
  }
};

// Uso
const customers = await getCustomers({
  name: 'Juan',
  is_active: true,
  per_page: 10
});
```

### Respuesta Exitosa (200 OK)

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
        "phone": "+1234567890",
        "address": "Calle Principal 123",
        "city": "Ciudad",
        "state": "Estado",
        "country": "País",
        "postal_code": "12345",
        "latitude": -12.34,
        "longitude": -76.54,
        "rfc": "PERJ123456ABC",
        "curp": "PERJ800101HDFRNS01",
        "identification_type": "dni",
        "identification_number": "12345678",
        "birth_date": "1980-01-01",
        "gender": "male",
        "occupation": "Ingeniero",
        "notes": "Cliente preferencial",
        "photo": "customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
        "photo_url": "https://mich-loans.fullapps.us/storage/customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
        "is_active": true,
        "group_id": 1,
        "group": {
          "id": 1,
          "name": "Grupo A"
        },
        "messenger_id": 1,
        "messenger": {
          "id": 1,
          "code": "M01",
          "name": "Juan Mensajero"
        },
        "created_at": "2026-01-06T10:00:00.000000Z",
        "updated_at": "2026-01-06T10:00:00.000000Z"
      }
    ],
    "first_page_url": "https://mich-loans.fullapps.us/api/v1/customers?page=1",
    "from": 1,
    "last_page": 5,
    "last_page_url": "https://mich-loans.fullapps.us/api/v1/customers?page=5",
    "links": [
      {
        "url": null,
        "label": "&laquo; Previous",
        "active": false
      },
      {
        "url": "https://mich-loans.fullapps.us/api/v1/customers?page=1",
        "label": "1",
        "active": true
      }
    ],
    "next_page_url": "https://mich-loans.fullapps.us/api/v1/customers?page=2",
    "path": "https://mich-loans.fullapps.us/api/v1/customers",
    "per_page": 10,
    "prev_page_url": null,
    "to": 10,
    "total": 50
  }
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 422 Validation Error

```json
{
  "status": false,
  "success": false,
  "message": "Error de validación",
  "errors": {
    "is_active": [
      "El campo is active debe ser verdadero o falso."
    ]
  }
}
```

---

## 2. Crear Cliente

Crea un nuevo cliente en el sistema.

### Endpoint

```
POST /api/v1/customers
```

### Autenticación

✅ Requerida (Bearer Token)

### Content-Type

`multipart/form-data` (si se envía foto) o `application/json` (sin foto)

### Parámetros del Body

| Parámetro | Tipo | Requerido | Validación | Descripción |
|-----------|------|-----------|------------|-------------|
| `name` | string | ✅ Sí | max:255 | Nombre completo del cliente |
| `vat` | string | No | max:255, unique | Número de identificación fiscal (VAT) |
| `email` | string | No | email, max:255 | Correo electrónico |
| `phone` | string | No | max:20 | Teléfono |
| `address` | string | No | max:1000 | Dirección |
| `city` | string | No | max:100 | Ciudad |
| `state` | string | No | max:100 | Estado/Provincia |
| `country` | string | No | max:100 | País |
| `postal_code` | string | No | max:10 | Código postal |
| `latitude` | double | No | numeric, between:-90,90 | Latitud (coordenadas) |
| `longitude` | double | No | numeric, between:-180,180 | Longitud (coordenadas) |
| `rfc` | string | No | max:13, unique | RFC (México) |
| `curp` | string | No | max:18, unique | CURP (México) |
| `identification_type` | string | No | in:dni,ruc,ce | Tipo de identificación |
| `identification_number` | string | No | - | Número de identificación |
| `birth_date` | date | No | date | Fecha de nacimiento (YYYY-MM-DD) |
| `gender` | string | No | in:male,female,other | Género |
| `occupation` | string | No | max:100 | Ocupación |
| `notes` | string | No | - | Notas adicionales |
| `photo` | file | No | image, mimes:jpg,jpeg,png,webp, max:5120 | Foto del cliente (máx. 5MB) |
| `is_active` | boolean | No | boolean | Estado activo/inactivo |
| `group_id` | integer | No | exists:groups,id | ID del grupo al que pertenece |
| `messenger_id` | integer | No | exists:messengers,id | ID del mensajero asignado al cliente |

### Ejemplo de Petición

#### cURL (con foto)

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE' \
--form 'name="Juan Pérez"' \
--form 'vat="12345678"' \
--form 'email="juan@example.com"' \
--form 'phone="+1234567890"' \
--form 'address="Calle Principal 123"' \
--form 'city="Ciudad"' \
--form 'state="Estado"' \
--form 'country="México"' \
--form 'postal_code="12345"' \
--form 'rfc="PERJ123456ABC"' \
--form 'curp="PERJ800101HDFRNS01"' \
--form 'identification_type="dni"' \
--form 'identification_number="12345678"' \
--form 'birth_date="1980-01-01"' \
--form 'gender="male"' \
--form 'occupation="Ingeniero"' \
--form 'notes="Cliente preferencial"' \
--form 'is_active="true"' \
--form 'group_id="1"' \
--form 'photo=@"/path/to/photo.jpg"'
```

#### cURL (sin foto)

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE' \
--header 'Content-Type: application/json' \
--data '{
  "name": "Juan Pérez",
  "vat": "12345678",
  "email": "juan@example.com",
  "phone": "+1234567890",
  "address": "Calle Principal 123",
  "city": "Ciudad",
  "state": "Estado",
  "country": "México",
  "postal_code": "12345",
  "latitude": -12.34,
  "longitude": -76.54,
  "rfc": "PERJ123456ABC",
  "curp": "PERJ800101HDFRNS01",
  "identification_type": "dni",
  "identification_number": "12345678",
  "birth_date": "1980-01-01",
  "gender": "male",
  "occupation": "Ingeniero",
  "notes": "Cliente preferencial",
  "is_active": true,
  "group_id": 1,
  "messenger_id": 1
}'
```

#### JavaScript (Fetch con FormData)

```javascript
const formData = new FormData();
formData.append('name', 'Juan Pérez');
formData.append('vat', '12345678');
formData.append('email', 'juan@example.com');
formData.append('phone', '+1234567890');
formData.append('address', 'Calle Principal 123');
formData.append('city', 'Ciudad');
formData.append('state', 'Estado');
formData.append('country', 'México');
formData.append('postal_code', '12345');
formData.append('latitude', '-12.34');
formData.append('longitude', '-76.54');
formData.append('rfc', 'PERJ123456ABC');
formData.append('curp', 'PERJ800101HDFRNS01');
formData.append('identification_type', 'dni');
formData.append('identification_number', '12345678');
formData.append('birth_date', '1980-01-01');
formData.append('gender', 'male');
formData.append('occupation', 'Ingeniero');
formData.append('notes', 'Cliente preferencial');
formData.append('is_active', 'true');
formData.append('group_id', '1');

// Si hay foto
const photoInput = document.querySelector('input[type="file"]');
if (photoInput.files[0]) {
  formData.append('photo', photoInput.files[0]);
}

const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers', {
  method: 'POST',
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  },
  body: formData
});

const data = await response.json();
console.log(data);
```

#### React (Axios con FormData)

```javascript
import axios from 'axios';

const createCustomer = async (customerData, photoFile = null) => {
  const formData = new FormData();
  
  // Agregar todos los campos
  Object.keys(customerData).forEach(key => {
    if (customerData[key] !== null && customerData[key] !== undefined) {
      formData.append(key, customerData[key]);
    }
  });
  
  // Agregar foto si existe
  if (photoFile) {
    formData.append('photo', photoFile);
  }
  
  try {
    const response = await axios.post(
      'https://mich-loans.fullapps.us/api/v1/customers',
      formData,
      {
        headers: {
          'Accept': 'application/json',
          'Authorization': `Bearer ${localStorage.getItem('token')}`,
          'Content-Type': 'multipart/form-data'
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error al crear cliente:', error.response?.data);
    throw error;
  }
};

// Uso
const newCustomer = await createCustomer({
  name: 'Juan Pérez',
  vat: '12345678',
  email: 'juan@example.com',
  phone: '+1234567890',
  is_active: true,
  group_id: 1
}, photoFile);
```

### Respuesta Exitosa (201 Created)

```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "vat": "12345678",
    "email": "juan@example.com",
    "phone": "+1234567890",
    "address": "Calle Principal 123",
    "city": "Ciudad",
    "state": "Estado",
    "country": "México",
    "postal_code": "12345",
    "latitude": -12.34,
    "longitude": -76.54,
    "rfc": "PERJ123456ABC",
    "curp": "PERJ800101HDFRNS01",
    "identification_type": "dni",
    "identification_number": "12345678",
    "birth_date": "1980-01-01",
    "gender": "male",
    "occupation": "Ingeniero",
    "notes": "Cliente preferencial",
    "photo": "customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
    "photo_url": "https://mich-loans.fullapps.us/storage/customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
    "is_active": true,
    "group_id": 1,
    "group": {
      "id": 1,
      "name": "Grupo A"
    },
    "created_at": "2026-01-06T10:00:00.000000Z",
    "updated_at": "2026-01-06T10:00:00.000000Z"
  },
  "message": "Cliente creado exitosamente"
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 422 Validation Error

```json
{
  "status": false,
  "success": false,
  "message": "Error de validación",
  "errors": {
    "name": [
      "El campo name es obligatorio."
    ],
    "vat": [
      "El vat ya ha sido registrado."
    ],
    "email": [
      "El campo email debe ser una dirección de correo válida."
    ],
    "photo": [
      "El campo photo debe ser una imagen.",
      "El campo photo debe ser un archivo de tipo: jpg, jpeg, png, webp.",
      "El campo photo no debe ser mayor a 5120 kilobytes."
    ]
  }
}
```

---

## 3. Mostrar Cliente Específico

Obtiene la información detallada de un cliente específico.

### Endpoint

```
GET /api/v1/customers/{customer}
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Ruta

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `customer` | integer | ✅ Sí | ID del cliente |

### Ejemplo de Petición

#### cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/1' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/1', {
  method: 'GET',
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  }
});

const data = await response.json();
console.log(data);
```

#### React (Axios)

```javascript
import axios from 'axios';

const getCustomer = async (customerId) => {
  try {
    const response = await axios.get(
      `https://mich-loans.fullapps.us/api/v1/customers/${customerId}`,
      {
        headers: {
          'Accept': 'application/json',
          'Authorization': `Bearer ${localStorage.getItem('token')}`
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error al obtener cliente:', error.response?.data);
    throw error;
  }
};

// Uso
const customer = await getCustomer(1);
```

### Respuesta Exitosa (200 OK)

```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez",
    "vat": "12345678",
    "email": "juan@example.com",
    "phone": "+1234567890",
    "address": "Calle Principal 123",
    "city": "Ciudad",
    "state": "Estado",
    "country": "México",
    "postal_code": "12345",
    "latitude": -12.34,
    "longitude": -76.54,
    "rfc": "PERJ123456ABC",
    "curp": "PERJ800101HDFRNS01",
    "identification_type": "dni",
    "identification_number": "12345678",
    "birth_date": "1980-01-01",
    "gender": "male",
    "occupation": "Ingeniero",
    "notes": "Cliente preferencial",
    "photo": "customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
    "photo_url": "https://mich-loans.fullapps.us/storage/customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
    "is_active": true,
    "group_id": 1,
    "group": {
      "id": 1,
      "name": "Grupo A"
    },
    "created_at": "2026-01-06T10:00:00.000000Z",
    "updated_at": "2026-01-06T10:00:00.000000Z"
  }
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 404 Not Found

```json
{
  "status": false,
  "success": false,
  "message": "No query results for model [App\\Models\\Customer] 999"
}
```

---

## 4. Actualizar Cliente

Actualiza la información de un cliente existente.

### Endpoint

```
PUT /api/v1/customers/{customer}
PATCH /api/v1/customers/{customer}
```

### Autenticación

✅ Requerida (Bearer Token)

### Content-Type

`multipart/form-data` (si se envía foto) o `application/json` (sin foto)

### Parámetros de Ruta

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `customer` | integer | ✅ Sí | ID del cliente |

### Parámetros del Body

Todos los parámetros son opcionales (usar `sometimes`). Ver [Crear Cliente](#2-crear-cliente) para la lista completa de campos y validaciones.

**Nota:** Si se envía una nueva foto, la foto anterior será eliminada automáticamente del storage.

### Ejemplo de Petición

#### cURL (con foto)

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/1' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE' \
--form '_method="PUT"' \
--form 'name="Juan Pérez Actualizado"' \
--form 'email="juan.nuevo@example.com"' \
--form 'phone="+9876543210"' \
--form 'photo=@"/path/to/new-photo.jpg"'
```

#### cURL (sin foto)

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/1' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE' \
--header 'Content-Type: application/json' \
--data '{
  "name": "Juan Pérez Actualizado",
  "email": "juan.nuevo@example.com",
  "phone": "+9876543210",
  "is_active": false,
  "messenger_id": 2
}'
```

Para quitar el mensajero del cliente, enviar `"messenger_id": null`.

#### JavaScript (Fetch con FormData)

```javascript
const formData = new FormData();
formData.append('_method', 'PUT');
formData.append('name', 'Juan Pérez Actualizado');
formData.append('email', 'juan.nuevo@example.com');
formData.append('phone', '+9876543210');

// Si hay nueva foto
const photoInput = document.querySelector('input[type="file"]');
if (photoInput.files[0]) {
  formData.append('photo', photoInput.files[0]);
}

const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/1', {
  method: 'POST', // Laravel usa POST con _method=PUT para multipart
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  },
  body: formData
});

const data = await response.json();
console.log(data);
```

#### React (Axios con FormData)

```javascript
import axios from 'axios';

const updateCustomer = async (customerId, customerData, photoFile = null) => {
  const formData = new FormData();
  
  // Agregar todos los campos
  Object.keys(customerData).forEach(key => {
    if (customerData[key] !== null && customerData[key] !== undefined) {
      formData.append(key, customerData[key]);
    }
  });
  
  // Agregar nueva foto si existe
  if (photoFile) {
    formData.append('photo', photoFile);
  }
  
  try {
    const response = await axios.post(
      `https://mich-loans.fullapps.us/api/v1/customers/${customerId}`,
      formData,
      {
        headers: {
          'Accept': 'application/json',
          'Authorization': `Bearer ${localStorage.getItem('token')}`,
          'Content-Type': 'multipart/form-data'
        },
        params: {
          '_method': 'PUT'
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error al actualizar cliente:', error.response?.data);
    throw error;
  }
};

// Uso
const updatedCustomer = await updateCustomer(1, {
  name: 'Juan Pérez Actualizado',
  email: 'juan.nuevo@example.com',
  phone: '+9876543210'
}, newPhotoFile);
```

### Respuesta Exitosa (200 OK)

```json
{
  "status": true,
  "success": true,
  "data": {
    "id": 1,
    "name": "Juan Pérez Actualizado",
    "vat": "12345678",
    "email": "juan.nuevo@example.com",
    "phone": "+9876543210",
    "address": "Calle Principal 123",
    "city": "Ciudad",
    "state": "Estado",
    "country": "México",
    "postal_code": "12345",
    "latitude": -12.34,
    "longitude": -76.54,
    "rfc": "PERJ123456ABC",
    "curp": "PERJ800101HDFRNS01",
    "identification_type": "dni",
    "identification_number": "12345678",
    "birth_date": "1980-01-01",
    "gender": "male",
    "occupation": "Ingeniero",
    "notes": "Cliente preferencial",
    "photo": "customers/nEwPhOtO123XyZ456DeF789GhI012JkL345.jpeg",
    "photo_url": "https://mich-loans.fullapps.us/storage/customers/nEwPhOtO123XyZ456DeF789GhI012JkL345.jpeg",
    "is_active": true,
    "group_id": 1,
    "group": {
      "id": 1,
      "name": "Grupo A"
    },
    "created_at": "2026-01-06T10:00:00.000000Z",
    "updated_at": "2026-01-06T10:30:00.000000Z"
  },
  "message": "Cliente actualizado exitosamente"
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 404 Not Found

```json
{
  "status": false,
  "success": false,
  "message": "No query results for model [App\\Models\\Customer] 999"
}
```

#### 422 Validation Error

```json
{
  "status": false,
  "success": false,
  "message": "Error de validación",
  "errors": {
    "vat": [
      "El vat ya ha sido registrado."
    ],
    "photo": [
      "El campo photo debe ser una imagen."
    ]
  }
}
```

---

## 5. Eliminar Cliente

Elimina un cliente del sistema.

**Regla:** **No se puede eliminar un cliente si tiene préstamos asignados.**  
Si el cliente tiene al menos un préstamo, el endpoint responderá con **409 Conflict**.

**Nota:** Si se elimina correctamente, la foto asociada será eliminada automáticamente del storage.

### Endpoint

```
DELETE /api/v1/customers/{customer}
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Ruta

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `customer` | integer | ✅ Sí | ID del cliente |

### Ejemplo de Petición

#### cURL

```bash
curl --location --request DELETE 'https://mich-loans.fullapps.us/api/v1/customers/1' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/1', {
  method: 'DELETE',
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  }
});

const data = await response.json();
console.log(data);
```

#### React (Axios)

```javascript
import axios from 'axios';

const deleteCustomer = async (customerId) => {
  try {
    const response = await axios.delete(
      `https://mich-loans.fullapps.us/api/v1/customers/${customerId}`,
      {
        headers: {
          'Accept': 'application/json',
          'Authorization': `Bearer ${localStorage.getItem('token')}`
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error al eliminar cliente:', error.response?.data);
    throw error;
  }
};

// Uso
await deleteCustomer(1);
```

### Respuesta Exitosa (200 OK)

```json
{
  "status": true,
  "success": true,
  "message": "Cliente eliminado exitosamente"
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 409 Conflict (Cliente con préstamos asignados)

```json
{
  "status": false,
  "success": false,
  "message": "No se puede eliminar el cliente porque tiene préstamos asignados."
}
```

#### 404 Not Found

```json
{
  "status": false,
  "success": false,
  "message": "No query results for model [App\\Models\\Customer] 999"
}
```

---

## 6. Buscar Clientes

Realiza una búsqueda rápida de clientes por nombre, VAT, RFC, CURP o email. Retorna máximo 10 resultados.

### Endpoint

```
GET /api/v1/customers/search
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Query

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `query` | string | ✅ Sí | Término de búsqueda (busca en name, vat, rfc, curp, email) |

### Ejemplo de Petición

#### cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/search?query=Juan' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/search?query=Juan', {
  method: 'GET',
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  }
});

const data = await response.json();
console.log(data);
```

#### React (Axios)

```javascript
import axios from 'axios';

const searchCustomers = async (searchQuery) => {
  try {
    const response = await axios.get(
      'https://mich-loans.fullapps.us/api/v1/customers/search',
      {
        params: { query: searchQuery },
        headers: {
          'Accept': 'application/json',
          'Authorization': `Bearer ${localStorage.getItem('token')}`
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error al buscar clientes:', error.response?.data);
    throw error;
  }
};

// Uso
const results = await searchCustomers('Juan');
```

### Respuesta Exitosa (200 OK)

```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Juan Pérez",
      "vat": "12345678",
      "rfc": "PERJ123456ABC",
      "curp": "PERJ800101HDFRNS01",
      "phone": "+1234567890",
      "email": "juan@example.com",
      "photo": "customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
      "photo_url": "https://mich-loans.fullapps.us/storage/customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg"
    },
    {
      "id": 5,
      "name": "Juan Carlos",
      "vat": "87654321",
      "rfc": null,
      "curp": null,
      "phone": "+9876543210",
      "email": "juancarlos@example.com",
      "photo": null,
      "photo_url": null
    }
  ]
}
```

### Respuesta cuando query está vacío (200 OK)

```json
{
  "status": true,
  "success": true,
  "data": []
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

---

## 7. Buscar Clientes por Nombre

Realiza una búsqueda específica de clientes únicamente por nombre. Retorna resultados con información completa incluyendo grupo.

### Endpoint

```
GET /api/v1/customers/search/by-name
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Query

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `name` | string | ✅ Sí | Nombre del cliente a buscar (búsqueda parcial, case-insensitive) |
| `limit` | integer | No | Límite de resultados (default: 20, máximo recomendado: 50) |

### Ejemplo de Petición

#### cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/search/by-name?name=Juan&limit=10' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/search/by-name?name=Juan&limit=10', {
  method: 'GET',
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  }
});

const data = await response.json();
console.log(data);
```

#### React (Axios)

```javascript
import axios from 'axios';

const searchCustomersByName = async (name, limit = 20) => {
  try {
    const response = await axios.get(
      'https://mich-loans.fullapps.us/api/v1/customers/search/by-name',
      {
        params: { name, limit },
        headers: {
          'Accept': 'application/json',
          'Authorization': `Bearer ${localStorage.getItem('token')}`
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error al buscar clientes por nombre:', error.response?.data);
    throw error;
  }
};

// Uso
const results = await searchCustomersByName('Juan', 10);
```

### Respuesta Exitosa (200 OK)

```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 1,
      "name": "Juan Pérez",
      "vat": "12345678",
      "rfc": "PERJ123456ABC",
      "curp": "PERJ800101HDFRNS01",
      "phone": "+1234567890",
      "email": "juan@example.com",
      "address": "Calle Principal 123",
      "city": "Ciudad",
      "state": "Estado",
      "photo": "customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
      "photo_url": "https://mich-loans.fullapps.us/storage/customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
      "is_active": true,
      "group_id": 1,
      "group": {
        "id": 1,
        "name": "Grupo A"
      }
    },
    {
      "id": 5,
      "name": "Juan Carlos",
      "vat": "87654321",
      "rfc": null,
      "curp": null,
      "phone": "+9876543210",
      "email": "juancarlos@example.com",
      "address": "Avenida Secundaria 456",
      "city": "Otra Ciudad",
      "state": "Otro Estado",
      "photo": null,
      "photo_url": null,
      "is_active": true,
      "group_id": 2,
      "group": {
        "id": 2,
        "name": "Grupo B"
      }
    }
  ],
  "count": 2
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 422 Validation Error

```json
{
  "status": false,
  "success": false,
  "message": "Error de validación",
  "errors": {
    "name": [
      "El campo name es obligatorio."
    ]
  }
}
```

---

## 8. Estadísticas del Cliente

Obtiene estadísticas de un cliente específico (actualmente retorna datos mock).

### Endpoint

```
GET /api/v1/customers/{customer}/statistics
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Ruta

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `customer` | integer | ✅ Sí | ID del cliente |

### Ejemplo de Petición

#### cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/1/statistics' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/1/statistics', {
  method: 'GET',
  headers: {
    'Accept': 'application/json',
    'Authorization': `Bearer ${localStorage.getItem('token')}`
  }
});

const data = await response.json();
console.log(data);
```

### Respuesta Exitosa (200 OK)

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

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 404 Not Found

```json
{
  "status": false,
  "success": false,
  "message": "No query results for model [App\\Models\\Customer] 999"
}
```

---

## 9. Consulta Pública de Cliente

Consulta pública que permite obtener información de un cliente y sus préstamos mediante identificación o VAT. **No requiere autenticación.**

### Endpoint

```
GET /api/v1/public/consulta-cliente
```

### Autenticación

❌ No requerida (Endpoint público)

### Parámetros de Query

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `identification_number` | string | ✅ Sí* | Número de identificación del cliente |
| `vat` | string | ✅ Sí* | VAT del cliente |

\* Se requiere al menos uno de los dos parámetros.

### Ejemplo de Petición

#### cURL (por identification_number)

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/public/consulta-cliente?identification_number=12345678' \
--header 'Accept: application/json'
```

#### cURL (por vat)

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/public/consulta-cliente?vat=12345678' \
--header 'Accept: application/json'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/public/consulta-cliente?identification_number=12345678', {
  method: 'GET',
  headers: {
    'Accept': 'application/json'
  }
});

const data = await response.json();
console.log(data);
```

#### React (Axios)

```javascript
import axios from 'axios';

const publicConsult = async (identificationNumber = null, vat = null) => {
  try {
    const params = {};
    if (identificationNumber) params.identification_number = identificationNumber;
    if (vat) params.vat = vat;
    
    const response = await axios.get(
      'https://mich-loans.fullapps.us/api/v1/public/consulta-cliente',
      {
        params,
        headers: {
          'Accept': 'application/json'
        }
      }
    );
    return response.data;
  } catch (error) {
    console.error('Error en consulta pública:', error.response?.data);
    throw error;
  }
};

// Uso
const result = await publicConsult('12345678', null);
```

### Respuesta Exitosa (200 OK)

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
      "phone": "+1234567890",
      "address": "Calle Principal 123",
      "city": "Ciudad",
      "state": "Estado",
      "country": "México",
      "postal_code": "12345",
      "rfc": "PERJ123456ABC",
      "curp": "PERJ800101HDFRNS01",
      "identification_type": "dni",
      "identification_number": "12345678",
      "birth_date": "1980-01-01",
      "gender": "male",
      "occupation": "Ingeniero",
      "notes": "Cliente preferencial",
      "photo": "customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
      "photo_url": "https://mich-loans.fullapps.us/storage/customers/aBc123XyZ456DeF789GhI012JkL345MnO.jpeg",
      "is_active": true,
      "group_id": 1,
      "group": {
        "id": 1,
        "name": "Grupo A"
      },
      "created_at": "2026-01-06T10:00:00.000000Z",
      "updated_at": "2026-01-06T10:00:00.000000Z"
    },
    "loans": [
      {
        "id": 1,
        "client_id": 1,
        "loan_amount": 10000.00,
        "payments": 5000.00,
        "balance": 5000.00,
        "date": "2026-01-01",
        "status": "open",
        "loan_details": [
          {
            "id": 1,
            "loan_id": 1,
            "pay_day": "2026-01-15",
            "pay_amount": 1000.00,
            "real_pay": 1000.00,
            "real_pay_day": "2026-01-15",
            "image_pay": "loan-payments/lsHut2lEyAwUPMYzm0nHHoZA0YR7Vgwd.jpeg",
            "image_pay_url": "https://mich-loans.fullapps.us/storage/loan-payments/lsHut2lEyAwUPMYzm0nHHoZA0YR7Vgwd.jpeg",
            "pay": true,
            "line": 1,
            "created_at": "2026-01-06T10:00:00.000000Z",
            "updated_at": "2026-01-06T10:00:00.000000Z"
          },
          {
            "id": 2,
            "loan_id": 1,
            "pay_day": "2026-02-15",
            "pay_amount": 1000.00,
            "real_pay": null,
            "real_pay_day": null,
            "image_pay": null,
            "image_pay_url": null,
            "pay": false,
            "line": 2,
            "created_at": "2026-01-06T10:00:00.000000Z",
            "updated_at": "2026-01-06T10:00:00.000000Z"
          }
        ],
        "created_at": "2026-01-01T10:00:00.000000Z",
        "updated_at": "2026-01-06T10:00:00.000000Z"
      }
    ],
    "summary": {
      "total_loans": 1,
      "active_loans": 1,
      "closed_loans": 0,
      "total_loan_amount": 10000.00,
      "total_paid": 5000.00,
      "total_balance": 5000.00
    }
  },
  "message": "Consulta realizada exitosamente"
}
```

### Respuesta de Error

#### 404 Not Found (Cliente no encontrado)

```json
{
  "status": false,
  "success": false,
  "message": "Cliente no encontrado"
}
```

#### 422 Validation Error

```json
{
  "status": false,
  "success": false,
  "message": "Error de validación",
  "errors": {
    "identification_number": [
      "El número de identificación o VAT es requerido."
    ],
    "vat": [
      "El VAT o número de identificación es requerido."
    ]
  }
}
```

#### 500 Internal Server Error

```json
{
  "status": false,
  "success": false,
  "message": "Error al realizar la consulta: [mensaje de error]"
}
```

---

## 10. Clientes por Mensajero

Obtiene los clientes asignados a un mensajero específico usando el campo `messenger_id`.

### Endpoint

```
GET /api/v1/customers/by-messenger/{messengerId}
```

### Autenticación

✅ Requerida (Bearer Token)

### Parámetros de Ruta

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `messengerId` | integer | Sí | ID del mensajero del que se desean obtener los clientes |

### Parámetros de Query

| Parámetro | Tipo | Requerido | Descripción |
|-----------|------|-----------|-------------|
| `per_page` | integer | No | Cantidad de resultados por página (default: 15, máximo: 100) |

### Ejemplo de Petición

#### cURL

```bash
curl --location 'https://mich-loans.fullapps.us/api/v1/customers/by-messenger/2?per_page=20' \
--header 'Accept: application/json' \
--header 'Authorization: Bearer YOUR_TOKEN_HERE'
```

#### JavaScript (Fetch)

```javascript
const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers/by-messenger/2?per_page=20', {
  method: 'GET',
  headers: {
    'Accept': 'application/json',
    'Authorization': 'Bearer YOUR_TOKEN_HERE'
  }
});

const data = await response.json();
console.log(data);
```

### Respuesta Exitosa (200 OK)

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
    "customers": {
      "current_page": 1,
      "data": [
        {
          "id": 15,
          "name": "Ana López",
          "vat": "12345678",
          "email": "ana@example.com",
          "phone": "+529991112233",
          "address": "Calle 10 #25",
          "city": "Mérida",
          "state": "Yucatán",
          "country": "México",
          "postal_code": "97000",
          "latitude": 20.967,
          "longitude": -89.623,
          "photo": "customers/abc123def456ghi789jkl012mno345pq.jpg",
          "photo_url": "https://mich-loans.fullapps.us/storage/customers/abc123def456ghi789jkl012mno345pq.jpg",
          "is_active": true,
          "group_id": 1,
          "group": {
            "id": 1,
            "name": "Grupo A"
          },
          "messenger_id": 2,
          "messenger": {
            "id": 2,
            "code": "M02",
            "name": "Pedro Mensajero"
          },
          "created_at": "2026-01-06T10:00:00.000000Z",
          "updated_at": "2026-01-06T10:00:00.000000Z"
        }
      ],
      "first_page_url": "https://mich-loans.fullapps.us/api/v1/customers/by-messenger/2?page=1",
      "from": 1,
      "last_page": 1,
      "last_page_url": "https://mich-loans.fullapps.us/api/v1/customers/by-messenger/2?page=1",
      "next_page_url": null,
      "path": "https://mich-loans.fullapps.us/api/v1/customers/by-messenger/2",
      "per_page": 20,
      "prev_page_url": null,
      "to": 1,
      "total": 1
    }
  },
  "message": "Clientes del mensajero obtenidos exitosamente"
}
```

### Respuesta de Error

#### 401 Unauthorized

```json
{
  "message": "Unauthenticated."
}
```

#### 404 Not Found

```json
{
  "status": false,
  "success": false,
  "message": "Mensajero no encontrado"
}
```

---

## Manejo de Fotos de Clientes

### Campo `photo`

El campo `photo` almacena la ruta relativa de la imagen en el storage multi-tenant. Las imágenes se almacenan en:
```
storage/tenant{id}/app/public/customers/{random_name}.{extension}
```

### Campo `photo_url`

El campo `photo_url` es generado automáticamente en todas las respuestas y contiene la URL completa para acceder a la imagen:

```
https://{subdomain}.fullapps.us/storage/customers/{filename}
```

### Validaciones de Foto

- **Tipo:** Imagen (jpg, jpeg, png, webp)
- **Tamaño máximo:** 5MB (5120 kilobytes)
- **Opcional:** El campo puede ser `null`

### Almacenamiento Multi-Tenant

Cada tenant tiene su propio directorio de storage aislado. Las imágenes se almacenan de forma segura y solo son accesibles desde el dominio del tenant correspondiente.

### Eliminación Automática

- Al **actualizar** un cliente con una nueva foto, la foto anterior se elimina automáticamente.
- Al **eliminar** un cliente, su foto se elimina automáticamente del storage.

### Ejemplo de Envío de Foto

#### HTML Form

```html
<form id="customerForm">
  <input type="text" name="name" required>
  <input type="email" name="email">
  <input type="file" name="photo" accept="image/jpeg,image/png,image/webp">
  <button type="submit">Crear Cliente</button>
</form>

<script>
document.getElementById('customerForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const formData = new FormData(e.target);
  
  const response = await fetch('https://mich-loans.fullapps.us/api/v1/customers', {
    method: 'POST',
    headers: {
      'Accept': 'application/json',
      'Authorization': `Bearer ${localStorage.getItem('token')}`
    },
    body: formData
  });
  
  const data = await response.json();
  console.log(data);
});
</script>
```

---

## Códigos de Estado HTTP

| Código | Descripción |
|--------|-------------|
| 200 | OK - Operación exitosa |
| 201 | Created - Recurso creado exitosamente |
| 401 | Unauthorized - No autenticado |
| 404 | Not Found - Recurso no encontrado |
| 422 | Unprocessable Entity - Error de validación |
| 500 | Internal Server Error - Error del servidor |

---

## Notas Importantes

1. **Multi-Tenancy:** Todos los endpoints operan dentro del contexto del tenant actual (identificado por el subdominio).

2. **Autenticación:** Excepto el endpoint de consulta pública, todos requieren un Bearer Token válido obtenido mediante Sanctum.

3. **Fotos:** Las fotos se almacenan de forma aislada por tenant. La URL generada (`photo_url`) es accesible públicamente pero solo desde el dominio del tenant correspondiente.

4. **Búsqueda Case-Insensitive:** Las búsquedas por texto (name, vat, rfc, curp, email) son case-insensitive usando `LOWER(col) LIKE LOWER('%valor%')` (compatible con MySQL y PostgreSQL).

5. **Relaciones:** El endpoint de listar y mostrar incluye la relación `group` con información básica (id, name).

6. **Paginación:** El endpoint de listar usa paginación de Laravel. Los resultados incluyen metadatos de paginación estándar.

---

## Soporte

Para más información o soporte, contactar al equipo de desarrollo.

**Última actualización:** 2026-03-28
