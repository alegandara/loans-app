# Sistema de Préstamos (Flutter)

App Flutter para gestión de préstamos.

## Características

- Autenticación JWT
- CRUD de Clientes (incluye consulta fiscal DNI/RUC vía Migo API)
- CRUD de Impuestos, Términos, Períodos y Grupos
- CRUD de Préstamos + cuotas (líneas) + recibir/revertir pagos + cierre
- Configuración dinámica de URL backend y token Migo (guardado localmente)

## Instalación

```bash
flutter pub get
flutter run
```

## Configuración

En la pantalla **Configuración** puedes:

- Cambiar la **URL del backend**
- Guardar el **Token de Migo API** (necesario para “Buscar Datos” en Clientes)
