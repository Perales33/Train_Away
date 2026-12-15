# Train Away

Aplicación móvil desarrollada con Flutter para reservar viajes de tren. Permite elegir el
trayecto, los pasajeros, la categoría y los servicios adicionales, seleccionar fecha y hora,
revisar el resumen y confirmar la reserva. Las reservas confirmadas se guardan en el
dispositivo y el último trayecto se recuerda entre sesiones.

> Proyecto académico de la Actividad 3 de Desarrollo para Dispositivos Móviles. La aplicación
> simula el proceso de reserva: no conecta con un servicio real ni compra billetes. Los
> catálogos (estaciones, categorías, opciones y horarios) se cargan desde
> `lib/mocks/mock_service.dart`.

## Funcionalidades

- Selección de origen y destino entre las estaciones disponibles, sin repetir estación.
- Entre 1 y 8 pasajeros y categoría de 1ª o 2ª clase.
- Servicios adicionales: equipaje, restaurante y coche cama.
- Calendario en español con las fechas disponibles y selección de hora.
- Resumen de la reserva antes de confirmar, con diálogo de confirmación no anulable.
- Pantalla de reserva confirmada con acceso directo a «Mis reservas».
- Sección «Mis reservas» con el historial y el detalle de cada reserva.
- Persistencia de las reservas confirmadas en SQLite.
- Recuerdo del último origen y destino con `SharedPreferencesAsync`.
- Barra de navegación inferior común a todas las pantallas.
- Extra: tema claro/oscuro persistente.

## Flujo de la aplicación

```text
Formulario reserva ──> Fecha reserva ──> Confirmación de reserva
        ↑                                        │
        │                                   (diálogo)
        │                              Sí ───────┴────── No
        │                               │                │
        │                               ▼                │
        │                      Reserva confirmada        │
        │                               │                │
        └─────────────── Mis reservas <─┘                │
                        └──> Detalle de reserva          │
                                                         ▼
                                              Formulario reserva
                                             (datos conservados)
```

La barra inferior está visible en todas las pantallas de ambas secciones y el botón «atrás»
del sistema respeta la pila de navegación.

## Estado compartido

`ReservaModel` extiende `ChangeNotifier` y guarda la reserva en curso: origen, destino,
número de pasajeros, categoría, opciones de viaje, fecha y hora. Se registra con
`ChangeNotifierProvider` dentro del `MultiProvider` de `main.dart`.

- Los datos son privados y se modifican mediante métodos que llaman a `notifyListeners()`.
- Las pantallas usan `context.watch` en `build()` para mostrar los datos y `context.read` en
  los callbacks para modificarlos.
- `crearReserva()` valida los datos y construye el objeto `Reserva` que se guarda en SQLite.

No todo vive en el estado compartido: los catálogos del mock y su indicador de carga, los
horarios disponibles y la consulta del detalle se gestionan de forma local porque solo se
usan en su pantalla.

| Provider | Responsabilidad |
|---|---|
| `ReservaModel` | Reserva en curso compartida por el formulario, la fecha y el resumen. |
| `ReservasProvider` | Puente entre `ReservationDatabase` y las pantallas de «Mis reservas». |
| `LastTrainProvider` | Último origen y destino con `SharedPreferencesAsync`. |
| `ThemeProvider` | Tema claro/oscuro persistente (extra). |

## Navegación con go_router

Toda la navegación se define en un único `GoRouter`, conectado con `MaterialApp.router`
mediante `routerDelegate`, `routeInformationProvider` y `routeInformationParser`. La ruta
inicial es `/reservar`. Un `ShellRoute` construye una sola vez `AppBanner` y `BottomNavBar`
para todas las pantallas.

| Ruta | Pantalla | Cómo se llega |
|---|---|---|
| `/reservar` | Formulario reserva | Ruta inicial y pestaña «Reservar». |
| `/reservar/fecha` | Fecha reserva | Ruta hija de `/reservar`, se apila con `push`. |
| `/reservar/confirmacion` | Confirmación de reserva | Ruta hija de `/reservar/fecha`, se apila con `push`. |
| `/reserva-confirmada` | Reserva confirmada | Se llega con `go` tras guardar. |
| `/mis-reservas` | Mis reservas | Pestaña «Mis reservas». |
| `/mis-reservas/:id` | Detalle de reserva | Ruta hija con el id, se apila con `push`. |
| `/ajustes?place=` | Ajustes (apariencia) | Extra; `place` indica la sección de origen. |

Se usa `context.push` para las pantallas hijas del recorrido (fecha, confirmación, detalle y
ajustes) porque deben apilarse y permitir volver atrás. Se usa `context.go` para cambiar
entre las secciones principales, ir a «Reserva confirmada» y volver al formulario al
rechazar el diálogo, porque en esos casos no se quiere conservar la pila anterior. Los datos
no se pierden al volver porque viven en `ReservaModel`.

El detalle recibe únicamente el identificador desde
`GoRouterState.of(context).pathParameters['id']` y obtiene la reserva con
`ReservasProvider.selectReserva(id)`. No se usa `extra` para pasar la reserva completa.

El diálogo se muestra con `showDialog<bool>` y devuelve `true` al confirmar y `false` al
rechazar. Tras el `await` se comprueba `context.mounted` antes de navegar o mostrar un
`SnackBar`.

## Persistencia local

### Reservas en SQLite

`ReservationDatabase` es la única clase que conoce SQL y el fichero de la base de datos. Crea
`train_away.db` la primera vez y la tabla `reservas`:

```sql
CREATE TABLE reservas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  origen TEXT NOT NULL,
  destino TEXT NOT NULL,
  pasajeros INTEGER NOT NULL,
  categoria TEXT NOT NULL,
  opciones TEXT NOT NULL,
  fecha TEXT NOT NULL,
  hora TEXT NOT NULL
);
```

`Reserva.toMap()` y `Reserva.fromMap()` convierten entre el objeto Dart y la fila. Las
consultas usan siempre `?` y `whereArgs`; el historial se ordena con `orderBy: 'id DESC'`.
`ReservasProvider` hace de puente con las pantallas de «Mis reservas».

### Último trayecto y tema

`LastTrainProvider` guarda el origen y el destino de la última reserva con
`SharedPreferencesAsync` y los recupera al abrir el formulario. La primera vez no hay
valores guardados y se usan las estaciones por defecto del mock. `ThemeProvider` guarda del
mismo modo la preferencia de tema claro/oscuro.

Se separan ambos mecanismos porque SQLite almacena las reservas completas y permite
consultarlas por identificador, mientras que `SharedPreferencesAsync` guarda valores simples
como el último trayecto o la apariencia.

## Estructura del proyecto

```text
lib/
├── main.dart                    # MultiProvider, GoRouter y MaterialApp.router
├── core/configs/app_theme.dart  # Temas claro y oscuro
├── data/
│   └── reservation_database.dart # Acceso a SQLite (train_away.db)
├── mocks/
│   └── mock_service.dart        # Datos simulados de estaciones, categorías y horarios
├── models/
│   ├── clases_mock/             # Station, TravelCategory, TravelOption, TravelSchedule
│   └── clases_reserva/          # Reserva y ReservaModel
├── navigation/
│   └── reserva_reinicio.dart    # Reinicio del flujo de reserva
├── pages/
│   ├── reservar_pages/          # Formulario, fecha, confirmación, éxito y diálogo
│   ├── mis_reservas_pages/      # Lista, detalle y widgets de reserva
│   └── settings_pages/          # Ajustes de apariencia
├── providers/
│   ├── reservas_provider.dart
│   ├── last_train_provider.dart
│   └── theme_provider.dart
├── theme/app_colors.dart
└── widgets/
    ├── elements_styles/         # Botones, campos y etiquetas
    ├── hour_selector/           # Selector de hora
    └── navegation/              # AppBanner y BottomNavBar
```

## Versión de Flutter (fvm)

El proyecto está fijado a **Flutter 3.50.2** con [fvm](https://fvm.app/). La versión se
declara en `.fvmrc` y la carpeta `.fvm/` está ignorada en Git.

```bash
dart pub global activate fvm
fvm install 3.50.2
fvm use 3.50.2
fvm flutter pub get
```

A partir de ahí, antepón `fvm` a cualquier comando de Flutter:

```bash
fvm flutter analyze
fvm flutter run
fvm flutter build apk --release
```

## Requisitos

- Flutter 3.50.2 gestionado con fvm (`fvm flutter doctor`).
- Un emulador Android o un dispositivo físico. `sqflite` no está disponible en Flutter web.

## Ejecutar

```bash
fvm flutter pub get
fvm flutter run
```

Para elegir un dispositivo:

```bash
fvm flutter devices
fvm flutter run -d <device>
```

## Comprobaciones

```bash
dart analyze lib
flutter test
```

Prueba manual recomendada: completar una reserva, cancelar en el diálogo, cerrar la app por
completo, volver a abrirla y comprobar que la reserva sigue en «Mis reservas», que el
formulario trae el último trayecto y que la barra inferior marca la sección correcta.

## Dependencias principales

- `provider`: estado compartido con `ChangeNotifier`.
- `go_router`: navegación declarativa, rutas hijas y `ShellRoute`.
- `sqflite`: base de datos SQLite local para las reservas.
- `path`: construcción de la ruta del fichero de base de datos.
- `shared_preferences`: último trayecto y tema con `SharedPreferencesAsync`.
- `syncfusion_flutter_datepicker` y `syncfusion_localizations`: calendario en español.
- `flutter_localizations`: localización de los componentes de Flutter.

## Configuración del icono

El proyecto configura `flutter_launcher_icons` en `pubspec.yaml`. Para regenerar los iconos
de Android e iOS tras cambiar la imagen:

```bash
dart run flutter_launcher_icons
```

## Notas de desarrollo

- `onCreate` solo se ejecuta la primera vez que se crea la base de datos. Si cambia la
  estructura de la tabla, desinstala la app del emulador o borra sus datos antes de probar.
- `sqflite` requiere emulador Android o dispositivo físico; no funciona en web.
- Las reservas no se pueden anular, por lo que no se implementan modificación ni borrado.

## Entrega

El ZIP debe incluir `lib/`, `assets/`, `android/`, `ios/`, `pubspec.yaml`, `pubspec.lock`,
`analysis_options.yaml` y `README.md`. Excluye `build/`, `.dart_tool/`, `.idea/`, `.gradle/`
(dentro de `android/`), `Pods/` (dentro de `ios/`) y cualquier carpeta exclusiva del IDE.

## Bibliografía

- [go_router](https://pub.dev/packages/go_router)
- [provider](https://pub.dev/packages/provider)
- [sqflite](https://pub.dev/packages/sqflite)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [path](https://pub.dev/packages/path)
- [Navigation and routing · Flutter](https://docs.flutter.dev/ui/navigation)
- [State management · Flutter](https://docs.flutter.dev/data-and-backend/state-mgmt/simple)
- [ChangeNotifier · Flutter](https://docs.flutter.dev/learn/pathway/tutorial/change-notifier)
