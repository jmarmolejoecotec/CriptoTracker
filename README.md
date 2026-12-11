# Cripto Tracker

Aplicación móvil desarrollada en Flutter para consultar cotizaciones de criptomonedas en tiempo real mediante la API pública de CoinGecko, gestionar favoritas con persistencia local y registrar alertas de precio con navegación declarativa usando `go_router`.

---

## Datos del autor

| Campo | Detalle |
| --- | --- |
| **Estudiante** | Jonathan Marmolejo |
| **Usuario de GitHub** | [@jmarmolejoecotec](https://github.com/jmarmolejoecotec) |
| **Asignatura** | Programación para Dispositivos Móviles (Programación IV) |
| **Docente** | Gregorio Cruz |
| **Institución** | Universidad Ecotec |
| **Colaborador** | Luis Andrés García Mendoza |

---

## Capturas de pantalla

> Reemplaza los enlaces cuando tomes las capturas desde tu emulador o dispositivo físico (`docs/capturas/`).

| Mercado principal | Detalle (`/detalle/:id`) | Favoritas | Alertas de precio |
| :---: | :---: | :---: | :---: |
| *(Captura Mercado)* | *(Captura Detalle)* | *(Captura Favoritas)* | *(Captura Alertas)* |

---

## Funcionalidades implementadas

* **Pantallas y navegación declarativa (R1):** 4 pantallas principales (`PantallaMercado`, `PantallaDetalle`, `PantallaFavoritos` y `PantallaAlertas`) gestionadas con `go_router`, barra de navegación inferior (`StatefulShellRoute.indexedStack`), rutas con nombre, parámetros de ruta (`/detalle/:id`) y parámetros de consulta (`/alertas?simbolo=BTC`).
* **Consumo de API REST (R2):** Peticiones asíncronas (`async/await` y `Future`) con el paquete `http` contra **CoinGecko API v3** (`/coins/markets` y `/coins/{id}`), con caché en memoria de 60 segundos y manejo de errores de red, tiempo de espera y límite de peticiones (`429`).
* **Modelos de datos con Null Safety (R3):** Clases `Criptomoneda`, `DetalleCriptomoneda` y `AlertaPrecio` con métodos `fromJson` y `toJson`.
* **Listas dinámicas (R4):** Uso de `ListView.builder` con tarjetas personalizadas (`TarjetaCripto`), indicador de ranking, icono, precio formateado e insignia de variación en 24h (`InsigniaCambio`).
* **Estados de carga y error (R5):** Widgets reutilizables `VistaCarga` y `VistaError` con mensaje descriptivo y botón **Reintentar**, integrados mediante `FutureBuilder`.
* **Persistencia local (R6):** Almacenamiento en dispositivo con `shared_preferences` (`ServicioAlmacenamiento`) para conservar tanto las monedas favoritas como las alertas de precio al cerrar y reabrir la aplicación.
* **Formulario con validación (R7):** `FormularioAlerta` implementado con `Form` y `TextFormField` con 3 reglas de validación: símbolo alfanumérico (2–10 caracteres), precio objetivo numérico mayor a 0 y nota descriptiva de al menos 5 caracteres.
* **Organización modular (R8):** Separación por carpetas `models/`, `services/`, `screens/`, `widgets/`, `router/`, `theme/` y `utils/`, manteniendo todas las pantallas por debajo de 250 líneas y `flutter analyze` sin advertencias.

---

## Tecnologías y paquetes utilizados

* **Flutter 3.50.3** y **Dart 3.14.3**
* [`http`](https://pub.dev/packages/http) — Consumo de endpoints REST de CoinGecko API v3
* [`go_router`](https://pub.dev/packages/go_router) — Navegación declarativa con rutas nombradas y parámetros
* [`shared_preferences`](https://pub.dev/packages/shared_preferences) — Persistencia local de favoritas y alertas
* **CoinGecko API v3** (gratuita, sin API key): `https://api.coingecko.com/api/v3`

---

## Instrucciones para clonar y ejecutar

1. Clonar el repositorio:
   ```bash
   git clone https://github.com/jmarmolejoecotec/CriptoTracker.git
   cd CriptoTracker
   ```
2. Instalar dependencias:
   ```bash
   flutter pub get
   ```
3. Verificar análisis estático y pruebas:
   ```bash
   flutter analyze
   flutter test
   ```
4. Ejecutar en un emulador Android, dispositivo físico o navegador:
   ```bash
   flutter run
   ```
5. Generar el APK de producción:
   ```bash
   flutter build apk --release
   ```

---

## Investigación aplicada: Navegación declarativa con `go_router`

### ¿Qué problema resuelve?
La navegación imperativa tradicional con `Navigator.push` y `Navigator.pop` dificulta manejar rutas profundas (*deep links*), conservar el estado independiente de cada pestaña en una barra de navegación inferior y pasar parámetros tipados de forma centralizada. `go_router` implementa la API **Router (Navigator 2.0)** de forma declarativa, centralizando todas las rutas de la aplicación en un único archivo, permitiendo URLs legibles como `/detalle/bitcoin` y manejando rutas inexistentes mediante `errorBuilder`.

### Instalación y configuración
1. Se agregó el paquete al proyecto:
   ```bash
   flutter pub add go_router
   ```
2. Se configuró `MaterialApp.router` en `lib/main.dart` recibiendo `routerConfig: enrutador`.
3. Se definieron todas las rutas en `lib/router/rutas_app.dart` con `StatefulShellRoute.indexedStack` para mantener las 3 pestañas principales y una ruta paramétrica `/detalle/:id`.

### Fragmento de código explicado (`lib/router/rutas_app.dart`)
```dart
GoRoute(
  path: '/detalle/:id',
  name: 'detalle-moneda',
  builder: (context, state) {
    final idMoneda = state.pathParameters['id'] ?? '';
    final monedaExtra = state.extra is Criptomoneda
        ? state.extra as Criptomoneda
        : null;
    return PantallaDetalle(
      idMoneda: idMoneda,
      monedaInicial: monedaExtra,
    );
  },
),
```
* **`path: '/detalle/:id'`**: declara un segmento dinámico (`:id`) que identifica la criptomoneda (por ejemplo `/detalle/bitcoin`).
* **`state.pathParameters['id']`**: extrae el parámetro directamente desde la URL para consultar el detalle en la API incluso si se accede por enlace directo.
* **`state.extra`**: recibe opcionalmente el objeto `Criptomoneda` ya cargado en la lista para mostrar el título inmediatamente y servir de respaldo ante límites temporales de la API.
* **Invocación desde las pantallas**:
  ```dart
  context.pushNamed(
    'detalle-moneda',
    pathParameters: {'id': moneda.id},
    extra: moneda,
  );
  ```

### Dificultades encontradas y soluciones
* **Preservación del estado entre pestañas:** al usar `ShellRoute` básico, cambiar de pestaña reconstruía las pantallas y disparaba nuevas peticiones a CoinGecko. Se resolvió aplicando `StatefulShellRoute.indexedStack`, conservando el estado de desplazamiento y caché de cada rama.
* **Pruebas de widget con múltiples `Scrollable`:** al estar las ramas montadas dentro del `IndexedStack`, los selectores genéricos de desplazamiento encontraban más de un widget desplazable; se ajustaron las aserciones de prueba para validar directamente sobre la pantalla activa.

### Fuentes consultadas
1. Flutter Team. (2025). *go_router package documentation*. pub.dev. https://pub.dev/packages/go_router
2. Flutter Documentation. (2025). *Navigation and routing in Flutter*. https://docs.flutter.dev/ui/navigation
3. Flutter API Reference. (2025). *StatefulShellRoute class — go_router library*. https://pub.dev/documentation/go_router/latest/go_router/StatefulShellRoute-class.html
4. CoinGecko. (2025). *CoinGecko Public API v3 Documentation*. https://docs.coingecko.com/reference/introduction

---

## Colaboración (Pull Requests recibidos)

| PR | Autor | Tipo de mejora | Descripción | Estado |
| --- | --- | --- | --- | --- |
| *(Pendiente)* | Luis Andrés García Mendoza | Funcional / Calidad | *(Por completar tras revisión y merge)* | Pendiente |

---

## Uso de IA

| Campo | Respuesta del estudiante |
| --- | --- |
| **Nombre del estudiante** | Jonathan Marmolejo |
| **¿Usó IA en esta actividad?** | Sí |
| **Herramienta(s) y versión** | Codex |
| **Partes del trabajo en que la usó** | Código / Investigación / README |
| **Para qué la usó** | Consulta de documentación de Flutter y `go_router`, estructura de modelos `fromJson`/`toJson`, manejo de errores HTTP con CoinGecko API, diseño de pruebas unitarias/widget y apoyo para resolver problemas de compilación del SDK/NDK de Android. |
| **2 o 3 instrucciones (prompts) principales que escribió** | 1. *"¿Cómo estructurar los modelos `Criptomoneda`, `DetalleCriptomoneda` y `AlertaPrecio` con `fromJson`, `toJson` y null safety en Dart para la API pública de CoinGecko?"*<br>2. *"¿Cómo configurar navegación declarativa en Flutter con `go_router` usando `StatefulShellRoute.indexedStack` y la ruta `/detalle/:id`?"*<br>3. *"¿Cómo manejar errores de red y límites de peticiones (código 429) al consumir CoinGecko con el paquete `http` y mostrar un botón de reintento?"* |
| **Qué modificó, corrigió o descartó de lo que generó la IA** | Se ajustó `PantallaDetalle` extrayendo `EncabezadoDetalle` para mantener todas las pantallas por debajo de 250 líneas; se migraron las importaciones a `package:material_ui/material_ui.dart` para dejar `flutter analyze` en 0 advertencias; se corrigió el selector en `widget_test.dart` para `IndexedStack` y se verificó todo en dispositivo físico Android. |
| **Archivos o commits donde hay código asistido por IA** | `lib/models/criptomoneda.dart`, `lib/models/detalle_criptomoneda.dart`, `lib/models/alerta_precio.dart`, `lib/services/servicio_coingecko.dart`, `lib/services/servicio_almacenamiento.dart`, `lib/router/rutas_app.dart`, `test/modelos_test.dart`, `test/widget_test.dart` (commits `c410e2e` a `6c9440c`). |

> Declaro que la información anterior es verdadera, que entiendo y puedo explicar todo el código y contenido que entrego, y que el trabajo refleja mi propio aprendizaje. Acepto que el docente verifique mi autoría.

---

## Enlaces de entrega

* **Repositorio:** https://github.com/jmarmolejoecotec/CriptoTracker
* **APK (GitHub Releases):** https://github.com/jmarmolejoecotec/CriptoTracker/releases/tag/v1.0.0
