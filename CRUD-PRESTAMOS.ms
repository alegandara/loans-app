# CRUD de Préstamos y Procedimientos de la Pantalla Principal

Documentación para implementar la pantalla de **Préstamos** en un frontend **Flutter**. Describe el CRUD de préstamos, la gestión de líneas de pago (detalles), la recepción y reversión de pagos, el cierre de créditos y todos los procedimientos internos usados en el frontend React actual.

---

## 1. Resumen del modelo

### Entidades

- **Préstamo (`loans`):** crédito asociado a un cliente, con monto, impuesto, período, cuotas, fechas, estado (`open`, `in process`, `close`, `canceled`), totales (`payments`, `balance`) y relación opcional con grupo (`group_id`).
- **Detalle de préstamo (`loans_details`):** cada “línea de pago” de un préstamo: fecha programada (`pay_day`), monto programado (`pay`), monto real pagado (`real_pay`), fecha real de pago (`real_pay_day`), días de atraso (`days_late`), interés, ganancia, imagen opcional, etc.

### Relaciones

- Un préstamo tiene muchos **detalles** (`loans_details.loan_id` → `loans.id`). Si se elimina el préstamo, los detalles se eliminan en cascada.
- El préstamo referencia: `client_id` (customers), `term_id` (terms), `tax_id` (taxes), `period_id` (periods), `group_id` (groups). El `group_id` se puede asignar desde el cliente al crear/actualizar.

### Base URL y headers

- **Base URL API:** `https://{subdominio}.tenancy.fullapps.us/api`
- **Préstamos:** `/v1/loans`
- **Detalles de préstamo:** `/v1/loans-details`

**Headers en todas las peticiones:**
```http
Authorization: Bearer {token}
Content-Type: application/json
Accept: application/json
```

Para envío de **imagen de pago** se usa `multipart/form-data` y `POST` con `_method=PUT` (ver sección Recibir pago).

---

## 2. Estadísticas (totales arriba de la lista)

Los totales mostrados arriba de la tabla **excluyen préstamos cerrados** (`status = 'close'` o `'closed'`).

### Opción A: Endpoint de estadísticas (si el backend filtra por status)

```http
GET /api/v1/loans/statistics
```

Query params opcionales: `client_id`, `date_from`, `date_to`.  
Respuesta típica: `total_loans`, `total_loan_amount`, `total_tax_amount`, `total_amount`, `average_loan_amount`.

### Opción B: Cálculo en frontend (como hace el React actual)

1. Obtener **todos** los préstamos paginando: `GET /v1/loans?per_page=100&page=1`, repetir hasta tener toda la lista.
2. Filtrar donde `status` no sea `'close'` ni `'closed'` (case-insensitive).
3. Calcular sobre ese conjunto:
   - `total_loans` = cantidad de préstamos
   - `total_loan_amount` = suma de `loan_amount`
   - `total_tax_amount` = suma de `tax_amount`
   - `total_amount` = suma de `total_amount`

Solo usuarios con rol **admin** suelen ver montos (Monto Total Prestado, Total Impuestos, Monto Total); el “Total de Préstamos” puede mostrarse a todos.

---

## 3. Listar préstamos (READ)

### Endpoint

```http
GET /api/v1/loans
```

### Query params (todos opcionales)

| Parámetro   | Tipo    | Descripción                          |
|------------|---------|--------------------------------------|
| `client_id`| integer | Filtrar por cliente                  |
| `term_id`  | integer | Filtrar por término de pago         |
| `tax_id`   | integer | Filtrar por impuesto                 |
| `period_id`| integer | Filtrar por período                  |
| `group_id` | integer | Filtrar por grupo                    |
| `status`   | string  | `open`, `close`, `in process`, `canceled` |
| `date_from`| string  | Fecha desde (YYYY-MM-DD)             |
| `date_to`  | string  | Fecha hasta (YYYY-MM-DD)             |
| `sort_by`  | string  | Campo orden (default: `date`)        |
| `sort_order` | string | `asc` / `desc` (default: `desc`)   |
| `per_page` | integer | Por página (default: 15)            |
| `page`     | integer | Número de página                     |

### Respuesta (200)

Estructura paginada Laravel:

```json
{
  "status": true,
  "success": true,
  "data": {
    "current_page": 1,
    "data": [
      {
        "id": 1,
        "client_id": 1,
        "term_id": 1,
        "tax_id": 5,
        "period_id": 1,
        "group_id": 1,
        "date": "2024-01-15T10:00:00.000000Z",
        "loan_amount": 500.00,
        "tax_amount": 100.00,
        "total_amount": 600.00,
        "pay_amount": 35.00,
        "quotas": 18,
        "status": "open",
        "payments": "0.00",
        "balance": "600.00",
        "client": { "id": 1, "name": "...", "email": "...", "phone": "..." },
        "term": { "id": 1, "name": "30 Días", "days": 30 },
        "tax": { "id": 5, "name": "IVA", "percentage": 20.00 },
        "period": { "id": 1, "name": "Diario", "days": 1 },
        "group": { "id": 1, "name": "Grupo Ventas" }
      }
    ],
    "last_page": 5,
    "per_page": 15,
    "total": 70,
    "from": 1,
    "to": 15
  }
}
```

### Filtro por estado en frontend

Si el backend **no** filtra por `status`, el frontend debe filtrar la lista recibida:

- Normalizar: `status` en minúsculas; tratar `'close'` y `'closed'` como equivalentes.
- Mostrar solo los ítems cuyo `status` coincida con el valor seleccionado en el filtro.

Al cambiar cualquier filtro, conviene resetear la página a 1.

---

## 4. Crear préstamo (CREATE)

### Endpoint

```http
POST /api/v1/loans
```

### Flujo en la pantalla

1. Usuario abre el formulario “Nuevo Préstamo”.
2. **Cliente (obligatorio):** se puede elegir por lista (Autocomplete) o buscar por **número de documento** (DNI/RUC/CE o ID numérico). La búsqueda por documento puede hacerse contra la lista ya cargada de clientes (`GET /v1/customers?per_page=1000&is_active=true`) o por ID con `GET /v1/customers/{id}`.
3. **Campos obligatorios:** monto del préstamo (`loan_amount`), impuesto (`tax_id`), período (`period_id`), número de cuotas (`quotas`).
4. **Cálculo previo (opcional pero recomendado):**  
   - `tax_amount = loan_amount * (tax.percentage / 100)`  
   - `total_amount = loan_amount + tax_amount`  
   - `pay_amount = total_amount / quotas`  
   Se muestran al usuario y se envían al guardar.
5. **group_id:** se obtiene del cliente seleccionado (`client.group_id`). Si existe, se envía en el body para que el préstamo quede asociado al mismo grupo que el cliente.
6. Al enviar, se envían también `payments = 0` y `balance = total_amount`.

### Body (JSON) – creación

| Campo        | Tipo    | Requerido | Descripción                                      |
|-------------|---------|-----------|--------------------------------------------------|
| `client_id` | integer | Sí        | ID del cliente                                   |
| `loan_amount` | number | Sí        | Monto del préstamo                               |
| `tax_id`    | integer | Sí        | ID del impuesto                                  |
| `period_id` | integer | Sí        | ID del período                                   |
| `quotas`    | integer | Sí        | Número de cuotas                                 |
| `tax_amount`| number  | Sí*       | Interés/impuesto (suele calcularse)              |
| `total_amount` | number | Sí*     | Total a pagar (suele calcularse)                 |
| `pay_amount`| number  | Sí*       | Pago por cuota (total_amount / quotas)           |
| `payments`  | number  | No        | 0 al crear                                       |
| `balance`   | number  | No        | total_amount al crear                            |
| `group_id`  | integer | No        | Del cliente; recomendado para consistencia      |
| `term_id`   | integer | No        | Término de pago                                  |
| `date`      | string  | No        | Fecha del préstamo (YYYY-MM-DD)                  |
| `profil_amount` | number | No     | Ganancia/impuesto (puede coincidir con tax_amount)|
| `each_pay_amount` | number | No    | Opcional                                         |

\* El backend puede calcular `tax_amount` y `total_amount` si recibe `tax_id` y `loan_amount`; aun así el frontend suele enviarlos ya calculados.

### Validaciones en frontend (antes de POST)

- `client_id` entero > 0.
- `loan_amount` > 0.
- `tax_id` y `period_id` presentes.
- `quotas` entero ≥ 1.

### Respuesta exitosa (201)

Devuelve el préstamo creado (objeto con `id`, `client_id`, `loan_amount`, `total_amount`, `status`, relaciones `client`, `tax`, `period`, etc.).

Después de crear, en el flujo actual se **cierra el diálogo** y se **no** generan aún las líneas de pago: el usuario debe **editar** el préstamo y desde ahí ejecutar “Generar líneas de pago”.

---

## 5. Editar préstamo (UPDATE)

### Endpoint

```http
PUT /api/v1/loans/{id}
```

### Flujo en la pantalla

1. Usuario hace clic en “Editar” sobre un préstamo de la tabla.
2. Se cargan los datos del préstamo en el formulario. Si se quiere mostrar `payments` y `balance` actuales, se pueden calcular desde los detalles:
   - `GET /v1/loans-details/by-loan/{loanId}` → sumar `real_pay` de cada detalle = `payments`; `balance = total_amount - payments`.
3. El formulario permite cambiar los mismos campos que en creación (cliente, montos, impuesto, período, cuotas, fecha, etc.). `group_id` se vuelve a tomar del cliente seleccionado.
4. Al guardar se envía el mismo tipo de body que en creación (incluyendo `payments` y `balance` calculados si el backend los acepta).

### Body (JSON) – actualización

Mismos campos que en creación; el backend suele aceptar solo los que cambian. Incluir al menos los necesarios para coherencia (`loan_amount`, `tax_id`, `period_id`, `quotas`, `tax_amount`, `total_amount`, `pay_amount`, `payments`, `balance`, `group_id` si aplica).

### Respuesta exitosa (200)

Préstamo actualizado con relaciones.

---

## 6. Eliminar préstamo (DELETE)

### Endpoint

```http
DELETE /api/v1/loans/{id}
```

### Flujo en la pantalla

1. Usuario hace clic en “Eliminar”.
2. **Comprobar si tiene líneas de pago:** `GET /v1/loans-details/by-loan/{id}`. Si `length > 0`, el préstamo tiene detalles.
3. Mostrar diálogo de confirmación. Si tiene detalles, se puede advertir que también se eliminarán todas las líneas de pago (cascada).
4. Si el usuario confirma, enviar `DELETE /v1/loans/{id}`.
5. Refrescar lista y estadísticas.

El backend puede rechazar el DELETE en otros casos (por ejemplo negocio); tratar códigos 4xx y mensaje de error.

---

## 7. Generar líneas de pago (detalles del préstamo)

Las “líneas de pago” son los registros en `loans_details`: una por cuota, con fecha programada y monto.

### Cuándo se ejecuta

- Solo sobre un préstamo **ya guardado** (tiene `id`).
- Desde el formulario de **edición** del préstamo, con un botón tipo “Generar líneas de pago”.
- Requiere: fecha del préstamo, `period_id`, `tax_id`, `pay_amount` > 0, `quotas` ≥ 1.

### Cálculo de fechas y montos (lógica del frontend actual)

- **Período:** se obtiene el número de días del período (`period.days`). Ej.: diario = 1, semanal = 7.
- **Fecha base:** fecha del préstamo (solo fecha, sin hora, para evitar desfases por zona horaria).
- **Regla de fechas:** para cada cuota `i` (0..quotas-1), la fecha de pago es:  
  `fecha_base + (i + 1) * periodDays` (es decir, la primera cuota es fecha_base + periodDays, etc.).
- **Saltar domingos:** si `period_id === 1` (diario), después de sumar los días se avanza la fecha hasta que no sea domingo (día 0 en JavaScript).
- **Monto por línea (`pay`):** normalmente `pay_amount` por cuota. La **última** cuota se ajusta para que la suma de todas las `pay` sea exactamente `total_amount` (para corregir redondeos). En el frontend actual cada `pay` se redondea hacia **arriba** (Math.ceil) a entero; la última línea usa el saldo restante.
- **Ganancia por línea:** `earnings = pay * (tax.percentage / 100)` (o el interés definido por el detalle).
- **interest:** se guarda el porcentaje del impuesto en cada línea (para cálculos posteriores).

### Estructura de cada línea a crear

Cada ítem se envía con:

```json
{
  "loan_id": 123,
  "line": 1,
  "pay_day": "2024-02-15 00:00:00",
  "amount_to_pay": 0,
  "pay": 35,
  "real_pay_day": null,
  "days_late": 0,
  "interest": 20.00,
  "earnings": 7.00,
  "notes": null,
  "image_pay": null
}
```

- `line`: 1, 2, 3, … hasta `quotas`.
- `pay_day`: formato `YYYY-MM-DD 00:00:00` (o el que acepte el backend).
- `amount_to_pay`: en el flujo actual se envía 0 al generar; puede actualizarse al recibir pagos.
- `pay`: monto programado (entero redondeado hacia arriba, salvo la última línea que ajusta).

### Envío al backend

- **Endpoint por línea:** `POST /api/v1/loans-details` con el body anterior.
- Crear las líneas **en secuencia** (1, 2, 3, …) para no depender de orden en backend.
- Si todas se crean bien, se recomienda **actualizar el préstamo** a estado `in process`:  
  `PUT /v1/loans/{id}` con body `{ "status": "in process" }`.
- Si alguna creación falla, se puede mostrar cuántas se crearon y cuántas fallaron; invalidar caché de lista de préstamos.

### Respuesta de creación de detalle (201)

Objeto detalle con `id`, `loan_id`, `line`, `pay_day`, `pay`, `real_pay`, etc.

---

## 8. Obtener detalles (líneas) de un préstamo

### Endpoint

```http
GET /api/v1/loans-details/by-loan/{loanId}
```

### Respuesta (200)

Array de detalles (no paginado), por ejemplo:

```json
{
  "status": true,
  "success": true,
  "data": [
    {
      "id": 101,
      "loan_id": 1,
      "line": 1,
      "pay_day": "2024-02-15T00:00:00.000000Z",
      "amount_to_pay": 0,
      "pay": "35.00",
      "real_pay": "35.00",
      "real_pay_day": "2024-02-14T00:00:00.000000Z",
      "days_late": 0,
      "interest": 20.00,
      "earnings": "7.00",
      "gross_payment": "35.00",
      "ref_pay_day": null,
      "image_pay": "loan-payments/xxx.jpg",
      "image_pay_url": "/storage/loan-payments/xxx.jpg",
      "notes": null
    }
  ]
}
```

Se usa para: mostrar la tabla de cuotas, editar detalles, recibir pago, revertir pago y recalcular `payments` y `balance` del préstamo.

---

## 9. Recibir pago (actualizar un detalle con monto real)

Corresponde a “registrar” que el cliente pagó una cuota (o parte de ella).

### Flujo en la pantalla

1. Desde la vista de “detalles / líneas” del préstamo, el usuario elige “Recibir pago” en una línea (o un botón global que seleccione la primera línea no pagada).
2. Se abre un formulario con:
   - **real_pay** (obligatorio): monto que se está recibiendo (por defecto puede ser el `pay` de la línea).
   - **real_pay_day** (obligatorio): fecha real del pago (por defecto hoy).
   - **gross_payment** (opcional): monto bruto.
   - **ref_pay_day** (opcional): fecha de referencia.
   - **image_pay** (opcional): archivo de imagen del comprobante.
   - **earnings** (opcional): ganancia; se puede calcular como `real_pay * (interest / 100)`.
3. **days_late:** se calcula en frontend: diferencia en días entre `pay_day` y `real_pay_day`; si la fecha real es posterior a la programada, son días de atraso (positivo).
4. **amount_to_pay:** tras el pago, se puede actualizar a `max(0, amount_to_pay_actual - real_pay)` (el frontend actual hace este cálculo).

### Endpoint y formato según haya imagen o no

**Sin imagen (JSON):**

```http
PUT /api/v1/loans-details/{id}
Content-Type: application/json
```

Body ejemplo:

```json
{
  "real_pay": 35.00,
  "real_pay_day": "2024-02-14 00:00:00",
  "days_late": 0,
  "amount_to_pay": 0,
  "earnings": 7.00,
  "gross_payment": 35.00,
  "ref_pay_day": "2024-02-14 00:00:00"
}
```

**Con imagen (FormData):**

Algunos backends aceptan multipart solo por POST con method spoofing:

```http
POST /api/v1/loans-details/{id}
Content-Type: multipart/form-data; boundary=...
```

Campos de formulario:

- `_method`: `PUT`
- `real_pay`: string del número
- `real_pay_day`: fecha (YYYY-MM-DD o con hora)
- `days_late`: string del entero
- `amount_to_pay`: string del número
- `earnings`: string del número
- `gross_payment`, `ref_pay_day`: opcionales
- `image_pay`: archivo (File)

No enviar `Content-Type` manualmente; dejar que el cliente HTTP lo fije con el boundary.

### Después de registrar el pago

1. Volver a cargar los detalles: `GET /v1/loans-details/by-loan/{loanId}`.
2. Calcular **payments** = suma de todos los `real_pay` de los detalles.
3. Calcular **balance** = `total_amount` del préstamo − payments.
4. Actualizar el préstamo: `PUT /v1/loans/{loanId}` con `{ "payments": payments, "balance": balance }`.
5. Cerrar el diálogo de “recibir pago” y refrescar la lista de préstamos.

---

## 10. Revertir pago

Poner en “no pagado” una línea que ya tenía `real_pay` y opcionalmente quitar la imagen.

### Flujo

1. Usuario elige “Revertir pago” en una línea que tenga `real_pay` > 0.
2. Confirmación (sí/no).
3. Enviar actualización del detalle con:
   - `real_pay`: 0  
   - `real_pay_day`: null  
   - `days_late`: 0  
   - Si el backend lo soporta: eliminar imagen (por ejemplo con un campo `delete_image_pay: 1` en FormData o un endpoint específico). Con FormData: `POST /v1/loans-details/{id}` con `_method=PUT`, `real_pay=0`, `real_pay_day=`, `days_late=0`, `delete_image_pay=1`.
4. Recalcular **payments** y **balance** del préstamo (sumando de nuevo los `real_pay` de todos los detalles) y actualizar el préstamo con `PUT /v1/loans/{id}`.
5. Refrescar detalles y lista.

---

## 11. Cerrar préstamo (marcar como pagado por completo)

### Reglas de negocio (frontend actual)

1. El préstamo no debe estar ya cerrado (`status !== 'close'` y `!== 'closed'`).
2. **Validación por líneas:** para cada detalle, considerar “pagado” si `real_pay >= pay` (o `real_pay >= amount_to_pay` si se usa). Si hay líneas con pago pendiente, se puede mostrar advertencia y preguntar si aun así desea intentar cerrar (por si el backend permite cerrar por totales).
3. **Validación por totales del préstamo:** `payments >= total_amount`. Si no se cumple, no se permite cerrar y se muestra mensaje claro.
4. Si todo es correcto, se muestra confirmación y al confirmar se envía:  
   `PUT /v1/loans/{id}` con body `{ "status": "close" }`.

### Flujo resumido

1. Usuario hace clic en “Cerrar préstamo” (desde el formulario de edición).
2. Opcional: `GET /v1/loans-details/by-loan/{id}` y comprobar líneas pendientes (real_pay < pay).
3. Comprobar `payments >= total_amount` (valores del préstamo actual).
4. Si hay líneas pendientes pero el usuario insiste, volver a comprobar `payments >= total_amount` antes de cerrar.
5. Confirmación final; luego `PUT` con `status: "close"`.
6. Refrescar lista y formulario.

---

## 12. Editar y eliminar líneas de pago (detalles)

### Actualizar un detalle (edición manual de campos)

```http
PUT /api/v1/loans-details/{id}
Content-Type: application/json
```

Body: los campos que se quieran cambiar (`pay_day`, `pay`, `real_pay`, `real_pay_day`, `days_late`, `interest`, `earnings`, `amount_to_pay`, `gross_payment`, `ref_pay_day`, `notes`, etc.). Para subir o quitar imagen, usar FormData si el backend lo requiere (como en “Recibir pago”).

### Eliminar un detalle

```http
DELETE /api/v1/loans-details/{id}
```

Confirmación previa recomendada. Después de borrar, recargar la lista de detalles del préstamo y, si aplica, recalcular y actualizar `payments` y `balance` del préstamo.

### Crear una línea manual (agregar cuota a mano)

```http
POST /api/v1/loans-details
Content-Type: application/json
```

Body mínimo: `loan_id`, `line` (siguiente número), `pay_day`, `pay`, y opcionales (`amount_to_pay`, `interest`, `earnings`, `real_pay`, `real_pay_day`, `days_late`, `notes`, etc.). Formato de fechas: `YYYY-MM-DD 00:00:00` si el backend lo espera así.

---

## 13. Búsqueda de cliente por documento (formulario de préstamo)

Para el selector de cliente al crear/editar préstamo:

1. **Por ID numérico:** si el usuario escribe solo números, llamar a `GET /v1/customers/{id}`. Si existe, usar ese cliente.
2. **Por documento (DNI/RUC/CE):**  
   - Opción 1: tener ya cargada la lista de clientes (`GET /v1/customers?per_page=1000&is_active=true`) y filtrar en frontend por `vat` o `identification_number` (coincidencia exacta o parcial).  
   - Opción 2: si el backend ofrece búsqueda por documento, usarla.
3. Evitar duplicados al asignar; un solo cliente por préstamo.

---

## 14. Cálculo previo (botón “Calcular” en el formulario)

Solo visualización / rellenado de campos antes de guardar:

- `tax_amount = loan_amount * (tax.percentage / 100)`
- `total_amount = loan_amount + tax_amount`
- `pay_amount = total_amount / quotas`

Se actualizan los campos en pantalla y esos mismos valores se envían al crear o actualizar el préstamo.

---

## 14.1. Cómo hacer los cálculos (fórmulas y algoritmos)

A continuación se detallan **todas las fórmulas y algoritmos** usados en la pantalla de préstamos, para replicarlos en Flutter o cualquier frontend.

### 1) Cálculo previo en el formulario (antes de guardar)

Solo intervienen: **loan_amount**, **tax** (porcentaje del impuesto seleccionado) y **quotas**.

```
tax_amount     = loan_amount × (tax.percentage / 100)
total_amount   = loan_amount + tax_amount
pay_amount     = total_amount / quotas
```

- **tax.percentage** se obtiene del catálogo de impuestos (tabla/campo `percentage` del tax seleccionado).
- **profil_amount** en el modelo suele ser igual a **tax_amount** (ganancia/interés del préstamo).
- Redondeo: en pantalla se pueden mostrar con 2 decimales; al enviar al API se envían como número (ej. `Number(total_amount.toFixed(2))`).

**Ejemplo:**  
loan_amount = 500, tax.percentage = 20, quotas = 24  
→ tax_amount = 100  
→ total_amount = 600  
→ pay_amount = 25  

---

### 2) Fecha de cada cuota al generar líneas

- **Fecha base:** fecha del préstamo, solo día (sin hora). En código: usar medianoche o mediodía local para evitar desfases por zona horaria (ej. `new Date(año, mes-1, día, 12, 0, 0)`).
- **Días del período:** `periodDays = period.days` (ej. 1 = diario, 7 = semanal).

Para la cuota **i** (i = 0, 1, 2, …, quotas−1):

```
fecha_cuota_i = fecha_base + (i + 1) × periodDays
```

Es decir: primera cuota = fecha_base + periodDays, segunda = fecha_base + 2×periodDays, etc.  
Formato a enviar al API: `"YYYY-MM-DD 00:00:00"` (string).

---

### 3) Saltar domingos (solo si período es diario)

Si **period_id === 1** (período diario), después de calcular la fecha de la cuota se debe **avanzar** hasta que no sea domingo.

**Algoritmo (pseudocódigo):**

```
función saltar_domingos(fecha):
  mientras día_de_la_semana(fecha) == domingo:
    fecha = fecha + 1 día
  devolver fecha
```

- En JavaScript: `getDay() === 0` es domingo.
- Aplicar esta función a la fecha ya calculada para la cuota **antes** de guardarla en la línea.

---

### 4) Monto por cuota (`pay`) al generar líneas

- **Acumulador:** antes del bucle, `totalPagado = 0`.
- **total_amount** y **quotas** vienen del préstamo; **pay_amount** = total_amount / quotas (puede tener decimales).

Para cada cuota **i** (de 0 a quotas−1):

```
saldo_restante = total_amount - totalPagado

si i == última_cuota (quotas - 1):
  pay_cuota = saldo_restante   // Última cuota: ajuste por redondeo
sino:
  pay_cuota = pay_amount

// Redondear hacia ARRIBA a entero (techo)
pay_entero = ceil(pay_cuota)

totalPagado = totalPagado + pay_entero
```

El valor que se envía en cada línea es **pay_entero** (campo `pay`). Así la suma de todos los `pay` coincide con **total_amount** (la última línea absorbe la diferencia por redondeos).

**Ejemplo:** total_amount = 600, quotas = 24 → pay_amount = 25.  
Cuotas 1–23: pay = 25. Cuota 24: saldo_restante = 600 − (23×25) = 25 → pay = 25.  
Si por redondeo en otro caso la suma fuera 599, la última sería pay = 26 para llegar a 600.

---

### 5) Ganancia por línea (`earnings`) e interés guardado

Al generar cada línea:

```
interest   = tax.percentage   // Guardar el porcentaje (ej. 20)
earnings   = pay × (interest / 100)
```

- **interest** se guarda en la línea (número, ej. 20.00) para usarlo después al “recibir pago”.
- **earnings** se redondea a 2 decimales si se desea (ej. `round(earnings, 2)`).

---

### 6) Días de atraso (`days_late`) al recibir pago

Se calcula cuando el usuario registra **real_pay_day** (fecha real del pago).

```
pay_day     = fecha programada de la línea (solo fecha)
real_pay_day = fecha en que se pagó (solo fecha)

diferencia_días = (real_pay_day - pay_day) en días

si diferencia_días > 0:
  days_late = diferencia_días   // Pagó después → atraso
sino:
  days_late = 0
```

- Ambas fechas deben compararse en “solo día” (sin hora), para no contar medias jornadas.
- En muchos lenguajes: convertir cada una a “fecha a medianoche”, restar y obtener días (p. ej. en JavaScript: `Math.ceil((realDate - payDate) / (1000*60*60*24))`; si el resultado es negativo, usar 0).

---

### 7) `amount_to_pay` después de registrar un pago

En la línea, antes del pago puede haber un **amount_to_pay** (monto pendiente a pagar en esa línea). Al registrar **real_pay**:

```
amount_to_pay_nuevo = máximo(0, amount_to_pay_actual - real_pay)
```

- Si no se usa este campo en el flujo, se puede enviar 0 al generar líneas y actualizar solo cuando se recibe un pago (como en el frontend actual).

---

### 8) Ganancias (`earnings`) al recibir pago

Al registrar un pago en una línea, la ganancia de esa línea se puede calcular así:

```
earnings = real_pay × (interest / 100)
```

- **interest** es el valor guardado en la línea (porcentaje del impuesto).  
- Si el usuario puede editar **earnings** a mano, se puede tomar ese valor; si no, calcularlo con la fórmula y enviarlo al actualizar el detalle.

---

### 9) Totales del préstamo: `payments` y `balance`

Después de **recibir un pago** o **revertir un pago**, hay que actualizar el préstamo:

```
payments = suma de real_pay de TODAS las líneas del préstamo
balance  = total_amount - payments
```

- **total_amount** es el del préstamo (tabla `loans`).
- Se obtienen las líneas con `GET /v1/loans-details/by-loan/{loanId}` y se suman los `real_pay`.  
- Luego: `PUT /v1/loans/{id}` con `{ "payments": payments, "balance": balance }` (redondeados a 2 decimales).

---

### 10) ¿Una línea está “pagada”?

Una línea se considera pagada cuando lo abonado alcanza al menos lo programado:

```
programado = pay (o amount_to_pay si se usa como referencia)
abonado    = real_pay

está_pagada = (abonado >= programado)
```

En centavos para evitar errores de redondeo (opcional):

```
programado_centavos = redondear(programado × 100)
abonado_centavos   = redondear(real_pay × 100)
pendiente          = programado_centavos - abonado_centavos
está_pagada        = (pendiente <= 0)
```

---

### 11) ¿Se puede cerrar el préstamo?

Dos condiciones (ambas deben cumplirse para permitir cerrar):

1. **Por totales del préstamo:**  
   `payments >= total_amount`  
   (payments y total_amount son los de la tabla `loans`).

2. **Opcional (validación por líneas):**  
   Todas las líneas tienen `real_pay >= pay` (o pendiente ≤ 0 en centavos). Si no se cumple, se puede advertir y aun así permitir cerrar si se cumple la condición 1.

---

### 12) Resumen rápido de fórmulas

| Concepto | Fórmula |
|----------|--------|
| tax_amount | `loan_amount × (tax.percentage / 100)` |
| total_amount | `loan_amount + tax_amount` |
| pay_amount | `total_amount / quotas` |
| Fecha cuota i | `fecha_base + (i+1) × periodDays` (luego saltar domingos si period_id=1) |
| pay por cuota | `ceil(pay_amount)`; última: `total_amount - suma_anterior` |
| earnings (línea) | `pay × (interest / 100)` |
| days_late | `max(0, días(real_pay_day - pay_day))` |
| amount_to_pay nuevo | `max(0, amount_to_pay - real_pay)` |
| earnings al recibir | `real_pay × (interest / 100)` |
| payments (préstamo) | `suma(real_pay)` de todas las líneas |
| balance | `total_amount - payments` |
| Línea pagada | `real_pay >= pay` |
| Puede cerrar | `payments >= total_amount` |

---

## 15. Imagen de pago (comprobante)

- **Al recibir pago:** si se envía archivo, usar `multipart/form-data` y el campo de archivo que espere el backend (p. ej. `image_pay`). Método POST con `_method=PUT` si el backend no acepta PUT con multipart.
- **URL de visualización:** el backend puede devolver `image_pay` (ruta) o `image_pay_url` (URL completa). La URL pública suele ser `{baseUrlSinApi}/storage/{ruta}` (ej. `https://tenant.fullapps.us/storage/loan-payments/xxx.jpg`).
- **Al revertir pago:** si el backend soporta borrar la imagen, enviar un flag (p. ej. `delete_image_pay: 1`) en el mismo request que pone `real_pay` en 0.

---

## 16. Tabla de endpoints de referencia

| Método | Ruta | Uso |
|--------|------|-----|
| GET | `/v1/loans` | Listar préstamos (filtros, paginación) |
| GET | `/v1/loans/statistics` | Estadísticas (totales) |
| GET | `/v1/loans/{id}` | Obtener un préstamo |
| POST | `/v1/loans` | Crear préstamo |
| PUT | `/v1/loans/{id}` | Actualizar préstamo (incl. status, payments, balance) |
| DELETE | `/v1/loans/{id}` | Eliminar préstamo |
| GET | `/v1/loans-details/by-loan/{loanId}` | Listar líneas del préstamo |
| POST | `/v1/loans-details` | Crear línea de pago |
| GET | `/v1/loans-details/{id}` | Obtener una línea |
| PUT | `/v1/loans-details/{id}` | Actualizar línea (pago, fechas, imagen, etc.) |
| POST | `/v1/loans-details/{id}` | Actualizar con FormData (method spoofing _method=PUT) |
| DELETE | `/v1/loans-details/{id}` | Eliminar línea |

Catálogos para formularios:

- `GET /v1/customers` (lista/clientes activos)
- `GET /v1/customers/{id}` (por ID o documento vía búsqueda)
- `GET /v1/terms` (términos de pago)
- `GET /v1/taxes` (impuestos)
- `GET /v1/periods` o endpoint “for-select” (períodos)
- `GET /v1/groups` (grupos, para mostrar o filtrar)

---

## 17. Resumen para Flutter

- **Listado:** GET `/v1/loans` con query params; paginación; filtros (cliente, término, impuesto, período, grupo, estado, fechas). Si el backend no filtra por `status`, filtrar en cliente.
- **Estadísticas:** Totales sin préstamos cerrados; ya sea con GET `/v1/loans/statistics` o paginando todos los préstamos y sumando excluyendo `status = close/closed`.
- **Crear préstamo:** POST `/v1/loans` con client_id, loan_amount, tax_id, period_id, quotas, tax_amount, total_amount, pay_amount, payments=0, balance=total_amount, group_id desde cliente.
- **Editar préstamo:** PUT `/v1/loans/{id}` con los mismos campos; group_id desde cliente.
- **Eliminar:** DELETE `/v1/loans/{id}`; opcionalmente comprobar antes detalles con GET by-loan.
- **Generar líneas:** Tras guardar el préstamo, calcular fechas (y saltar domingos si período diario), montos por cuota y última cuota ajustada; crear cada línea con POST `/v1/loans-details`; luego PUT préstamo `status: "in process"`.
- **Recibir pago:** PUT (o POST con _method=PUT y FormData si hay imagen) en `/v1/loans-details/{id}` con real_pay, real_pay_day, days_late, amount_to_pay, earnings, etc.; después recalcular payments y balance y actualizar el préstamo.
- **Revertir pago:** Actualizar detalle con real_pay=0, real_pay_day=null, days_late=0 y eliminar imagen si aplica; recalcular payments y balance del préstamo.
- **Cerrar préstamo:** Validar payments >= total_amount (y opcionalmente que no queden líneas pendientes); PUT `/v1/loans/{id}` con `{ "status": "close" }`.
- **Permisos:** Solo usuarios admin suelen ver campos de ganancias en estadísticas y en detalles; el resto del CRUD puede ser según roles del backend.

Con esta guía se puede replicar en Flutter la lógica completa de la pantalla de préstamos y sus procedimientos internos.
