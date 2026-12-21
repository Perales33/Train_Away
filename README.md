# Train Away

Aplicación móvil desarrollada con Flutter para reservar viajes de tren. Permite elegir el
trayecto, los pasajeros, la categoría y los servicios adicionales, seleccionar fecha y hora,
revisar el resumen y confirmar la reserva. Las reservas confirmadas se guardan en el
dispositivo y el último trayecto se recuerda entre sesiones.

> Proyecto académico de la Actividad 4 de Desarrollo para Dispositivos Móviles. La aplicación
> consulta el catálogo y las ofertas del servicio configurado; los horarios se proporcionan
> mediante datos simulados. No compra billetes.

## Funcionalidades

- Selección de origen y destino entre las estaciones disponibles, sin repetir estación.
- Entre 1 y 8 pasajeros y categoría de 1ª o 2ª clase.
- Servicios adicionales: equipaje, restaurante y coche cama.
- Calendario en español con las fechas disponibles y selección de hora.
- Consulta de los días más baratos del mes para el trayecto elegido, ordenados por precio.
- Resumen de la reserva antes de confirmar, con diálogo de confirmación no anulable.
- Pantalla de reserva confirmada con acceso directo a «Mis reservas».
- Sección «Mis reservas» con el historial y el detalle de cada reserva.
- Persistencia de las reservas confirmadas en SQLite.
- Recuerdo del último origen y destino con `SharedPreferencesAsync`.
- Barra de navegación inferior común a todas las pantallas.
- Extra: tema claro/oscuro persistente.

## Flujo de la aplicación

```text
Formulario de reserva --> Fecha y hora --> Confirmación de reserva
                              |                       |
                              |                       +-- Confirmar --> Reserva confirmada
                              |                       +-- Cancelar --> Formulario
                              |
                              +-- Botón "Días más baratos" --> Ofertas más baratas
                                                                  |
                              +-- vuelve a Fecha y hora <---------+
                                  con la fecha y el precio elegidos

Reserva confirmada --> Mis reservas --> Detalle de reserva
```
La barra inferior está visible en todas las pantallas de ambas secciones y el botón «atrás»
del sistema respeta la pila de navegación.

## Estado compartido

`ReservaViewModel` extiende `ChangeNotifier` y guarda la reserva en curso: origen, destino,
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
| `ReservaViewModel` | Reserva en curso compartida por el formulario, la fecha y el resumen. |
| `MisReservasViewModel` | Carga y guarda reservas mediante `ReservationRepository`. |
| `LastTrainViewModel` | Último origen y destino con `SharedPreferencesAsync`. |
| `ThemeViewModel` | Tema claro/oscuro persistente (extra). |

## Carga de catálogo, horarios y ofertas

El catálogo se solicita con un `Future` a `ApiService.getCatalogo()`. `RemoteTrainRepository`
guarda el resultado en caché para reutilizar las estaciones, categorías y opciones sin volver
a descargarlo al cambiar de pantalla. `FormViewModel` marca `loading` antes de la petición,
guarda el catálogo cuando termina y expone `error` si falla. La pantalla muestra un indicador,
un mensaje con opción de reintento o el formulario según ese estado. Los horarios y la hora
predeterminada también se cargan con `Future.wait` en paralelo; `DateTimeViewModel` expone sus
estados de carga y error.

### Modelo y repositorios de ofertas

`Oferta` representa una fecha, un origen, un destino y un precio. `OfertsRepository` define
`ofertas()` como un `Stream<Oferta>`. Hay dos implementaciones: `LocalOfertsRepository`
genera 50 ofertas aleatorias a partir del catálogo local con `async*`, `yield`, `Random` y
`Future.delayed`; `RemoteOfertsRepository` obtiene la lista de `ApiService.getOfertas()`, la
mezcla y la emite una a una con pausas. En la implementación remota, la petición HTTP completa
antes de empezar a emitir el flujo.

### Transformación del Stream y estados

`MoreCheapViewModel` escucha el flujo porque el filtrado depende del trayecto y del mes que
elige el usuario. En ese ViewModel, `where` conserva ofertas válidas para esa búsqueda,
`map` normaliza la fecha al día, y `distinct` elimina ofertas idénticas consecutivas. Después,
`_procesar` mantiene en un mapa la oferta de menor precio por día; el getter `ranking` ordena
ese mapa y devuelve como máximo cinco resultados. El repositorio solo obtiene y emite datos,
por lo que estas reglas de búsqueda no se duplican entre sus implementaciones.

Antes de filtrar, el ViewModel cuenta cada oferta recibida. `timeout` cierra el flujo si pasan
tres segundos sin una nueva oferta. `loading` indica que la búsqueda sigue abierta,
`finalized` que terminó y `error` que falló. La pantalla muestra el contador y va actualizando
la lista mientras llegan resultados; al finalizar sin ofertas válidas muestra un estado vacío,
y si hay un error permite reintentar. El ViewModel cancela la suscripción anterior al iniciar
otra búsqueda y también en `dispose` para no seguir procesando eventos al abandonar la pantalla.

## Navegación con go_router

Toda la navegación se define en un único `GoRouter`, conectado con `MaterialApp.router`
mediante `routerDelegate`, `routeInformationProvider` y `routeInformationParser`. La ruta
inicial es `/reservar`. Un `ShellRoute` construye una sola vez `AppBanner` y `BottomNavBar`
para todas las pantallas.

| Ruta | Pantalla | Cómo se llega |
|---|---|---|
| `/reservar` | Formulario reserva | Ruta inicial; carga el catálogo con `Future`. |
| `/reservar/fecha` | Fecha reserva | Ruta hija; carga horarios con `Future.wait`. |
| `/reservar/fecha/mas-baratos` | Ofertas más baratas | Ruta hija; busca ofertas con `Stream<Oferta>` y devuelve la elegida. |
| `/reservar/confirmacion` | Confirmación de reserva | Ruta hija de `/reservar/fecha`, se apila con `push`. |
| `/reserva-confirmada` | Reserva confirmada | Se llega con `go` tras guardar. |
| `/mis-reservas` | Mis reservas | Pestaña «Mis reservas». |
| `/mis-reservas/:id` | Detalle de reserva | Ruta hija con el id, se apila con `push`. |
| `/ajustes?place=` | Ajustes (apariencia) | Extra; `place` indica la sección de origen. |

Se usa `context.push` para las pantallas hijas del recorrido (fecha, ofertas, confirmación, detalle y
ajustes) porque deben apilarse y permitir volver atrás. Se usa `context.go` para cambiar
entre las secciones principales, ir a «Reserva confirmada» y volver al formulario al
rechazar el diálogo, porque en esos casos no se quiere conservar la pila anterior. Los datos
no se pierden al volver porque viven en `ReservaViewModel`.

El detalle recibe únicamente el identificador desde
`GoRouterState.of(context).pathParameters['id']` y obtiene la reserva con
`MisReservasViewModel.selectReserva(id)`. No se usa `extra` para pasar la reserva completa.

El diálogo se muestra con `showDialog<bool>` y devuelve `true` al confirmar y `false` al
rechazar. Tras el `await` se comprueba `context.mounted` antes de navegar o mostrar un
`SnackBar`.

## Persistencia local

### Reservas en SQLite

`ReservationLocalRepository` es la clase que conoce SQL y el fichero de la base de datos. Crea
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
  hora TEXT NOT NULL,
  precio REAL
);
```

`Reserva.toMap()` y `Reserva.fromMap()` convierten entre el objeto Dart y la fila. Las
consultas usan siempre `?` y `whereArgs`; el historial se ordena con `orderBy: 'id DESC'`.
`MisReservasViewModel` hace de puente entre el repositorio y las pantallas de «Mis reservas».
La versión 2 de la base de datos añade la columna opcional `precio` a instalaciones existentes.

### Último trayecto y tema

`LastTrainViewModel` guarda el origen y el destino de la última reserva con
`SharedPreferencesAsync` y los recupera al abrir el formulario. La primera vez no hay
valores guardados y se usan estaciones disponibles del catálogo. `ThemeViewModel` guarda del
mismo modo la preferencia de tema claro/oscuro.

Se separan ambos mecanismos porque SQLite almacena las reservas completas y permite
consultarlas por identificador, mientras que `SharedPreferencesAsync` guarda valores simples
como el último trayecto o la apariencia.

## Estructura del proyecto

```text
lib/
├── main.dart                    # Providers y arranque de la aplicación
├── app.dart                     # MaterialApp.router, localización y temas
├── router/router.dart           # Rutas y navegación con GoRouter
├── core/theme/                  # Colores y temas claro/oscuro
├── data/
│   ├── repositories/            # Acceso a trenes, ofertas y reservas
│   └── services/                # Cliente API y servicio simulado de horarios
├── domain/models/               # Reserva, catálogo, estaciones y ofertas
└── ui/
    ├── reservas/                # Pantallas y ViewModels del flujo de reservas
    ├── settings/                # Ajustes de apariencia
    └── shared/widgets/          # Componentes reutilizables de interfaz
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

## Bibliografía

- [Futures and error handling (Dart)](https://dart.dev/libraries/async/futures-error-handling)
- [Asynchronous programming: Streams (Dart)](https://dart.dev/libraries/async/using-streams)
- [Creating streams in Dart](https://dart.dev/libraries/async/creating-streams)
- [Stream.timeout API (Dart)](https://api.dart.dev/dart-async/Stream/timeout.html)
- [go_router](https://pub.dev/packages/go_router)
- [provider](https://pub.dev/packages/provider)
- [sqflite](https://pub.dev/packages/sqflite)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [path](https://pub.dev/packages/path)
- [Navigation and routing · Flutter](https://docs.flutter.dev/ui/navigation)
- [State management · Flutter](https://docs.flutter.dev/data-and-backend/state-mgmt/simple)
- [ChangeNotifier · Flutter](https://docs.flutter.dev/learn/pathway/tutorial/change-notifier)
