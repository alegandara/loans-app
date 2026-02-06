# MIGO-DOC.md – Búsqueda de RUC y DNI por API

Documentación detallada para implementar la búsqueda de datos fiscales (RUC y DNI) mediante la API del backend, pensada para uso en modo base de datos local o en cualquier proyecto Flutter que necesite consultar SUNAT/Perú.

---

## Índice

1. [Resumen](#1-resumen)
2. [Requisitos previos](#2-requisitos-previos)
3. [Configuración de la URL base](#3-configuración-de-la-url-base)
4. [Autenticación (obtener token)](#4-autenticación-obtener-token)
5. [Endpoints de búsqueda](#5-endpoints-de-búsqueda)
6. [Estructura de respuestas](#6-estructura-de-respuestas)
7. [Código completo en Dart/Flutter](#7-código-completo-en-dartflutter)
8. [Flujo recomendado (modo local)](#8-flujo-recomendado-modo-local)
9. [Manejo de errores](#9-manejo-de-errores)
10. [Validaciones de formato](#10-validaciones-de-formato)

---

## 1. Resumen

La API permite consultar:

- **RUC** (11 dígitos): razón social, dirección fiscal, estado, condición.
- **DNI** (8 dígitos): nombres, apellidos, dirección (según lo que exponga el backend).

Los endpoints son **GET** y requieren **token JWT** en el header `Authorization: Bearer {token}`.

| Tipo   | Dígitos | Endpoint relativo     | Ejemplo URL completa (base `https://test.fullapps.us/`) |
|--------|---------|------------------------|----------------------------------------------------------|
| RUC    | 11      | `api/v1/vat/lookup/{ruc}`  | `https://test.fullapps.us/api/v1/vat/lookup/20123456789` |
| DNI    | 8       | `api/v1/dni/lookup/{dni}`  | `https://test.fullapps.us/api/v1/dni/lookup/07510752`   |

La **URL base** del backend es configurable (por defecto `https://test.fullapps.us/`). La ruta de la API es: `{urlBase}api/v1`.

---

## 2. Requisitos previos

- Tener **URL del backend** configurada (ej: `https://test.fullapps.us/`).
- Tener un **token JWT** válido (obtenido por login).
- En modo “solo local”, si no hay token, se debe hacer **login automático** con un usuario del backend antes de llamar a la búsqueda.

---

## 3. Configuración de la URL base

La URL completa de la API se forma así:

```dart
// Ejemplo: guardar y leer desde GetStorage (o SharedPreferences)
import 'package:get_storage/get_storage.dart';

final GetStorage _storage = GetStorage();
const String _storageKey = 'backend_url';

String get apiUrl {
  final String? baseUrl = _storage.read(_storageKey);
  final String url = (baseUrl != null && baseUrl.isNotEmpty)
      ? baseUrl
      : 'https://test.fullapps.us/';
  // Asegurar que termine en /
  final String normalized = url.endsWith('/') ? url : '$url/';
  return '${normalized}api/v1';
}

// Ejemplo de uso
void main() {
  print(apiUrl); // https://test.fullapps.us/api/v1
}
```

---

## 4. Autenticación (obtener token)

Todas las búsquedas RUC/DNI requieren **Authorization: Bearer {token}**. El token se obtiene con el **login** del backend.

### 4.1 Endpoint de login

- **Método:** `POST`
- **URL:** `{apiUrl}/login`
- **Body (JSON):** `{ "email": "usuario@ejemplo.com", "password": "clave" }`
- **Headers:** `Content-Type: application/json`, `Accept: application/json`

### 4.2 Respuesta de login

Ejemplo de respuesta exitosa:

```json
{
  "success": true,
  "message": "Login exitoso",
  "data": {
    "id": 1,
    "name": "Usuario",
    "email": "usuario@ejemplo.com",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

El **token** está en `data.token`. Debe guardarse (por ejemplo en GetStorage con clave `_token`) y usarse en todas las peticiones a `vat/lookup` y `dni/lookup`.

### 4.3 Código: login y guardar token

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

Future<String?> loginAndGetToken(String baseApiUrl, String email, String password) async {
  final url = Uri.parse('$baseApiUrl/login');
  final body = json.encode({'email': email, 'password': password});
  final response = await http.post(
    url,
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    body: body,
  );

  if (response.statusCode != 200) {
    print('Login falló: ${response.statusCode}');
    return null;
  }

  final Map<String, dynamic> jsonResponse = json.decode(response.body);
  if (jsonResponse['success'] != true || jsonResponse['data'] == null) {
    return null;
  }

  final data = jsonResponse['data'] as Map<String, dynamic>;
  final String? token = data['token'] as String?;
  if (token != null && token.isNotEmpty) {
    GetStorage().write('_token', token);
    return token;
  }
  return null;
}
```

---

## 5. Endpoints de búsqueda

### 5.1 Búsqueda por RUC

- **Método:** `GET`
- **URL:** `{apiUrl}/vat/lookup/{ruc}`
- **Parámetro:** `ruc` = 11 dígitos (string).
- **Headers:**  
  `Authorization: Bearer {token}`  
  `Content-Type: application/json`  
  `Accept: application/json`

Ejemplo: `GET https://test.fullapps.us/api/v1/vat/lookup/20123456789`

### 5.2 Búsqueda por DNI

- **Método:** `GET`
- **URL:** `{apiUrl}/dni/lookup/{dni}`
- **Parámetro:** `dni` = 8 dígitos (string).
- **Headers:** mismos que RUC.

Ejemplo: `GET https://test.fullapps.us/api/v1/dni/lookup/07510752`

---

## 6. Estructura de respuestas

Las respuestas suelen venir envueltas en un objeto con `success`, `message` y `data`. Los campos reales pueden variar según el backend; aquí se documentan los que usa este proyecto.

### 6.1 Respuesta RUC (ejemplo)

```json
{
  "success": true,
  "message": "Datos obtenidos",
  "data": {
    "nombre_o_razon_social": "EMPRESA DEMO S.A.C.",
    "razon_social": "EMPRESA DEMO S.A.C.",
    "ruc": "20123456789",
    "direccion": "AV. PRINCIPAL 123, LIMA",
    "direccion_simple": "AV. PRINCIPAL 123",
    "domicilio_fiscal": "AV. PRINCIPAL 123, LIMA",
    "estado": "ACTIVO",
    "condicion": "HABIDO"
  }
}
```

Campos útiles para mostrar/rellenar formularios:

- Nombre/razón social: `nombre_o_razon_social` o `razon_social` o `nombre`.
- Dirección: `direccion` o `domicilio_fiscal` o `direccion_fiscal`.

### 6.2 Respuesta DNI (ejemplo)

```json
{
  "success": true,
  "message": "Datos obtenidos",
  "data": {
    "nombre": "JUAN CARLOS",
    "nombres": "JUAN CARLOS",
    "apellidos": "PEREZ GARCIA",
    "dni": "07510752",
    "direccion": "JR. SECUNDARIA 456, LIMA",
    "domicilio": "JR. SECUNDARIA 456"
  }
}
```

Campos útiles:

- Nombre: `nombre` o `nombres` + `apellidos` o `nombre_completo`.
- Dirección: `direccion` o `domicilio`.

---

## 7. Código completo en Dart/Flutter

A continuación se muestra una implementación reutilizable que puedes copiar a tu proyecto (ajustando dependencias si usas `http` en lugar de GetConnect).

### 7.1 Servicio de búsqueda (clase única)

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:get_storage/get_storage.dart';

/// Servicio para buscar datos fiscales por RUC o DNI en la API del backend.
class FiscalSearchService {
  final String baseApiUrl;
  final GetStorage _storage = GetStorage();

  FiscalSearchService({required this.baseApiUrl});

  String? get _token => _storage.read('_token') as String?;

  /// Indica si el token actual es válido para llamar a la API (no es token local).
  bool get hasValidApiToken {
    final t = _token;
    return t != null && t.isNotEmpty && t != 'local_token';
  }

  /// Construye la URL de búsqueda según el tipo de documento.
  String _buildSearchUrl(String documentNumber, String identificationType) {
    if (identificationType == 'RUC' && documentNumber.length == 11) {
      return '$baseApiUrl/vat/lookup/$documentNumber';
    }
    if (identificationType == 'DNI' && documentNumber.length == 8) {
      return '$baseApiUrl/dni/lookup/$documentNumber';
    }
    throw ArgumentError(
      'Formato inválido: $identificationType con ${documentNumber.length} dígitos. '
      'RUC debe tener 11 dígitos, DNI 8 dígitos.',
    );
  }

  /// Headers comunes para todas las peticiones a la API.
  Map<String, String> get _headers => {
        'Authorization': 'Bearer $_token',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  /// Busca datos por RUC o DNI. Retorna el Map completo de la respuesta (body parseado).
  /// Lanza si no hay token o si la petición falla.
  Future<Map<String, dynamic>> searchByVat(
    String documentNumber,
    String identificationType,
  ) async {
    if (!hasValidApiToken) {
      throw Exception(
        'Token de autenticación no encontrado o no válido para API. '
        'Realiza login con el backend antes de buscar.',
      );
    }

    final url = _buildSearchUrl(documentNumber, identificationType);
    final response = await http.get(Uri.parse(url), headers: _headers);

    if (response.statusCode == 401) {
      throw Exception(
        'No autorizado. El token pudo haber expirado. Vuelve a iniciar sesión.',
      );
    }
    if (response.statusCode != 200) {
      throw Exception(
        'Error al buscar: ${response.statusCode}. ${response.body}',
      );
    }

    if (response.body.isEmpty) {
      throw Exception('Respuesta vacía del servidor');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    return data;
  }

  /// Extrae el Map de datos útiles (dentro de "data") si existe.
  /// Si la API devuelve { success: true, data: { ... } }, retorna data; si no, retorna null.
  static Map<String, dynamic>? extractData(Map<String, dynamic> response) {
    if (response['success'] != true) return null;
    final data = response['data'];
    if (data is Map) return Map<String, dynamic>.from(data as Map);
    return null;
  }

  /// Obtiene nombre para RUC (razón social).
  static String getRucName(Map<String, dynamic> data) {
    return (data['razon_social'] ??
            data['nombre_o_razon_social'] ??
            data['nombre'] ??
            data['empresa'] ??
            '') as String;
  }

  /// Obtiene dirección para RUC.
  static String getRucAddress(Map<String, dynamic> data) {
    return (data['direccion'] ??
            data['domicilio_fiscal'] ??
            data['direccion_fiscal'] ??
            data['direccion_simple'] ??
            '') as String;
  }

  /// Obtiene nombre para DNI (puede ser nombre completo o nombres + apellidos).
  static String getDniName(Map<String, dynamic> data) {
    final nombre = data['nombre'] ?? data['nombres'] ?? data['nombre_completo'];
    if (nombre != null && nombre.toString().isNotEmpty) return nombre.toString();
    final nombres = data['nombres']?.toString() ?? '';
    final apellidos = data['apellidos']?.toString() ?? '';
    return '$nombres $apellidos'.trim();
  }

  /// Obtiene dirección para DNI.
  static String getDniAddress(Map<String, dynamic> data) {
    return (data['direccion'] ?? data['domicilio'] ?? '') as String;
  }
}
```

### 7.2 Uso del servicio desde un controlador o pantalla

```dart
// Suponiendo que apiUrl ya está definido (ej: https://test.fullapps.us/api/v1)
final service = FiscalSearchService(baseApiUrl: apiUrl);

try {
  // Ejemplo: buscar RUC de 11 dígitos
  final response = await service.searchByVat('20123456789', 'RUC');
  final data = FiscalSearchService.extractData(response);
  if (data != null) {
    final name = FiscalSearchService.getRucName(data);
    final address = FiscalSearchService.getRucAddress(data);
    print('Razón social: $name');
    print('Dirección: $address');
    // Asignar a controladores de texto, etc.
  }
} catch (e) {
  print('Error: $e');
}

// Ejemplo: buscar DNI de 8 dígitos
try {
  final response = await service.searchByVat('07510752', 'DNI');
  final data = FiscalSearchService.extractData(response);
  if (data != null) {
    final name = FiscalSearchService.getDniName(data);
    final address = FiscalSearchService.getDniAddress(data);
    print('Nombre: $name');
    print('Dirección: $address');
  }
} catch (e) {
  print('Error: $e');
}
```

### 7.3 Ejemplo con http GET “a mano” (sin clase)

```dart
Future<Map<String, dynamic>?> searchRuc(String apiUrl, String token, String ruc) async {
  if (ruc.length != 11) return null;
  final url = Uri.parse('$apiUrl/vat/lookup/$ruc');
  final response = await http.get(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );
  if (response.statusCode != 200) return null;
  return json.decode(response.body) as Map<String, dynamic>;
}

Future<Map<String, dynamic>?> searchDni(String apiUrl, String token, String dni) async {
  if (dni.length != 8) return null;
  final url = Uri.parse('$apiUrl/dni/lookup/$dni');
  final response = await http.get(
    url,
    headers: {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );
  if (response.statusCode != 200) return null;
  return json.decode(response.body) as Map<String, dynamic>;
}
```

---

## 8. Flujo recomendado (modo local)

Cuando la app trabaja en “modo local” (sin sesión previa en el backend), el flujo típico es:

1. Usuario ingresa RUC o DNI y pulsa “Buscar”.
2. Si no hay token válido (`_token` null, vacío o `"local_token"`):
   - Hacer **login automático** con un usuario del backend (email/contraseña fijos o configurados).
   - Guardar el token en `GetStorage().write('_token', token)`.
3. Llamar al endpoint correspondiente:
   - RUC 11 dígitos → `GET {apiUrl}/vat/lookup/{ruc}`.
   - DNI 8 dígitos → `GET {apiUrl}/dni/lookup/{dni}`.
4. Parsear la respuesta, extraer `data` y rellenar nombre y dirección en el formulario.

Ejemplo de flujo completo en pseudocódigo:

```dart
Future<void> onSearchFiscalData(String documentNumber, String type) async {
  final apiUrl = getApiUrl(); // tu función que retorna base API
  final storage = GetStorage();
  String? token = storage.read('_token');

  if (token == null || token.isEmpty || token == 'local_token') {
    final loginToken = await loginAndGetToken(
      apiUrl,
      'movil@gmail.com',   // usuario de ejemplo para modo local
      'movil278389',
    );
    if (loginToken == null) {
      // Mostrar: "No se pudo autenticar. Revisa conexión."
      return;
    }
    token = loginToken;
  }

  final service = FiscalSearchService(baseApiUrl: apiUrl);
  try {
    final response = await service.searchByVat(documentNumber, type);
    final data = FiscalSearchService.extractData(response);
    if (data == null) {
      // Mostrar: "No se encontraron datos"
      return;
    }
    if (type == 'RUC') {
      nameController.text = FiscalSearchService.getRucName(data);
      addressController.text = FiscalSearchService.getRucAddress(data);
    } else {
      nameController.text = FiscalSearchService.getDniName(data);
      addressController.text = FiscalSearchService.getDniAddress(data);
    }
  } catch (e) {
    // Mostrar error (ej. Snackbar)
  }
}
```

---

## 9. Manejo de errores

| Código HTTP / Situación | Acción recomendada |
|-------------------------|---------------------|
| 200                     | Parsear body y usar `data`. |
| 401                     | Token inválido o expirado; pedir login de nuevo. |
| 4xx / 5xx               | Mostrar mensaje genérico y opcionalmente `response.body`. |
| Timeout / red           | Mensaje tipo "Revisa tu conexión a internet". |
| Body vacío              | Considerar como "sin datos" o error de servidor. |

Ejemplo:

```dart
try {
  final response = await service.searchByVat(doc, type);
  final data = FiscalSearchService.extractData(response);
  if (data != null) {
    // Éxito
  } else {
    // success != true o data null
  }
} on Exception catch (e) {
  if (e.toString().contains('401')) {
    // Pedir login de nuevo
  } else {
    // Error genérico
  }
}
```

---

## 10. Validaciones de formato

Antes de llamar a la API:

- **RUC:** exactamente 11 caracteres numéricos.
- **DNI:** exactamente 8 caracteres numéricos.

Ejemplo en Dart:

```dart
bool isValidRuc(String value) {
  return value.length == 11 && value.contains(RegExp(r'^\d{11}$'));
}

bool isValidDni(String value) {
  return value.length == 8 && value.contains(RegExp(r'^\d{8}$'));
}

void search() {
  final doc = documentController.text.trim();
  if (doc.length == 11) {
    await searchByVat(doc, 'RUC');
  } else if (doc.length == 8) {
    await searchByVat(doc, 'DNI');
  } else {
    // Mostrar: "Ingresa 8 dígitos (DNI) o 11 dígitos (RUC)"
  }
}
```

---

## Resumen de URLs y métodos

| Acción   | Método | URL                                      | Headers                          |
|----------|--------|------------------------------------------|----------------------------------|
| Login    | POST   | `{apiUrl}/login`                         | Content-Type, Accept             |
| RUC      | GET    | `{apiUrl}/vat/lookup/{ruc}` (11 dígitos) | Authorization: Bearer, Content-Type, Accept |
| DNI      | GET    | `{apiUrl}/dni/lookup/{dni}` (8 dígitos)  | Authorization: Bearer, Content-Type, Accept |

Con esta guía y el código anterior puedes integrar la búsqueda de RUC y DNI por API en tu proyecto Flutter, incluido el modo “base de datos local” con login automático previo.
