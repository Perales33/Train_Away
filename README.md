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
- Precio por persona de la oferta elegida guardado en la reserva y visible en el resumen, la confirmación y el detalle (mejora opcional).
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

No todo vive en el estado compartido: el catálogo y su indicador de carga en el formulario,
los horarios disponibles, las ofertas de «Días más baratos» y la consulta del detalle se
gestionan con ViewModels locales porque solo se usan en su pantalla.

| Provider | Responsabilidad |
|---|---|
| `ReservaViewModel` | Reserva en curso compartida por el formulario, la fecha y el resumen. |
| `MisReservasViewModel` | Carga y guarda reservas mediante `ReservationRepository`. |
| `LastTrainViewModel` | Último origen y destino con `SharedPreferencesAsync`. |
| `ThemeViewModel` | Tema claro/oscuro persistente (extra). |

## Carga de catálogo, horarios y ofertas

El catálogo se solicita con `http.get` a `ApiService.getCatalogo()`. La petición aplica un
`timeout`, comprueba que el código de estado sea `200`, decodifica el cuerpo como UTF-8 con
`utf8.decode(response.bodyBytes)` y lo convierte con `jsonDecode`; cada modelo se construye con
su `fromJson`. `RemoteTrainRepository` guarda el resultado en caché para reutilizar las
estaciones, categorías y opciones sin volver a descargarlo al cambiar de pantalla.
`FormViewModel` marca `loading` antes de la petición, guarda el catálogo cuando termina y expone
`error` si falla. La pantalla muestra un indicador, un mensaje con opción de reintento o el
formulario según ese estado. Los horarios y la hora predeterminada también se cargan con
`Future.wait` en paralelo; `DateTimeViewModel` expone sus estados de carga y error.

En `main.dart`, la constante `usarServiciosRemotos` decide si se inyectan las implementaciones
remotas o las simuladas de `TrainRepository` y `OfertsRepository`; cambiar esa única línea
alterna entre ambos servicios.

### Modelo y repositorios de ofertas

`Oferta` representa una fecha, un origen, un destino y un precio. `OfertsRepository` define
`ofertas()` como un `Stream<Oferta>`. Hay dos implementaciones: `LocalOfertsRepository`
genera 50 ofertas aleatorias a partir del catálogo local con `async*`, `yield`, `Random` y
`Future.delayed`; `RemoteOfertsRepository` obtiene la lista de `ApiService.getOfertas()` con una
única petición HTTP, la mezcla y la emite una a una con pausas aleatorias de entre 200 y
1200 ms. En la implementación remota, la petición HTTP completa antes de empezar a emitir el
flujo.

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

La ruta `/reservar/fecha/mas-baratos` recibe `origen`, `destino`, `anio` y `mes` como
parámetros de consulta y devuelve la oferta elegida con `context.pop(oferta)`.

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
## Compilación de la APK

```bash
fvm flutter build apk --release
```

El proyecto usa `applicationId = "com.trainaway.grupo7"` y la etiqueta visible «Train Away G7».
La APK de entrega (`TrainAway_Grupo7.apk`) solicita el permiso `INTERNET` y está firmada con
la clave de depuración de Android, por lo que se instala en un dispositivo o emulador con
`adb install -r TrainAway_Grupo7.apk`.

## Capturas de la aplicación

Las capturas de la carpeta [`docs/capturas`](docs/capturas) se generaron con los servicios
simulados y datos de ejemplo:

| | |
|---|---|
| **Formulario de reserva**<br><img src="docs/capturas/01_formulario.png" alt="Formulario" width="260"> | **Fecha y hora**<br><img src="docs/capturas/02_fecha_hora.png" alt="Fecha y hora" width="260"> |
| **Ofertas: buscando**<br><img src="docs/capturas/03_ofertas_buscando.png" alt="Ofertas buscando" width="260"> | **Ofertas: finalizada**<br><img src="docs/capturas/04_ofertas_resultados.png" alt="Ofertas finalizada" width="260"> |
| **Ofertas: sin resultados**<br><img src="docs/capturas/05_ofertas_vacio.png" alt="Ofertas sin resultados" width="260"> | **Ofertas: error**<br><img src="docs/capturas/06_ofertas_error.png" alt="Ofertas error" width="260"> |
| **Resumen de la reserva**<br><img src="docs/capturas/07_resumen.png" alt="Resumen" width="260"> | **Reserva confirmada**<br><img src="docs/capturas/08_reserva_confirmada.png" alt="Reserva confirmada" width="260"> |
| **Mis reservas**<br><img src="docs/capturas/09_mis_reservas.png" alt="Mis reservas" width="260"> | **Detalle de la reserva**<br><img src="docs/capturas/10_detalle.png" alt="Detalle de reserva" width="260"> |
| **Ajustes**<br><img src="docs/capturas/11_ajustes.png" alt="Ajustes" width="260"> | **Modo oscuro**<br><img src="docs/capturas/12_modo_oscuro.png" alt="Modo oscuro" width="260"> |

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

- `http`: peticiones HTTP al catálogo y a las ofertas.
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
