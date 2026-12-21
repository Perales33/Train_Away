import 'package:train_away/ui/shared/widgets/navegation/bottom_nav_bar.dart';
import 'package:train_away/ui/shared/widgets/navegation/top_banner.dart';
import 'package:train_away/ui/reservas/reservar/pages/date_time_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/reservation_confirmed_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/success_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/form_page.dart';
import 'package:train_away/ui/settings/pages/setting_page.dart';
import 'package:train_away/ui/reservas/mis_reservas/pages/mis_reservas_page.dart';
import 'package:train_away/ui/reservas/mis_reservas/pages/reserva_detalle_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/more_cheap_page.dart';
import 'package:train_away/domain/models/busqueda_ofertas_args.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

// Define las rutas y los parámetros de navegación de la aplicación.
GoRouter crearRouter()
{
  // Configuración de las rutas de la aplicación utilizando GoRouter.
  return GoRouter(
  // Ruta inicial de la aplicación.
  initialLocation: '/reservar',
  // Definición de las rutas de la aplicación.
  routes: [
    // Controlador de la forma de las rutas, incluyendo la barra superior e inferior de navegación, junto a las rutas hijas de cada sección.
    ShellRoute(
      builder: (context, state, child) {
        final selectedPath = state.uri.path == '/ajustes'
            ? state.uri.queryParameters['place'] ?? '/reservar'
            : state.uri.path;

        return Scaffold(
          appBar: AppBanner(
            onLogoTap: () => context.go('/reservar'),
            currentPath: selectedPath,
          ),
          body: child,
          bottomNavigationBar: BottomNavBar(currentPath: selectedPath),
        );
      },
      routes: [
        // Rutas de la sección de la reserva, siendo estás: Formulario, Fecha y Confirmación.
        GoRoute(
          path: '/reservar',
          builder: (context, state) => FormPage(),
          routes: [
            GoRoute(
              path: 'fecha', 
              builder: (context, state) => DateTimePage(),
              routes: [
                GoRoute(
                  path: 'mas-baratos',
                  builder: (context, state) {
                    final parametros = state.uri.queryParameters;
                    final origen = parametros['origen'];
                    final destino = parametros['destino'];
                    final anio = int.tryParse(parametros['anio'] ?? '');
                    final mes = int.tryParse(parametros['mes'] ?? '');

                    if (origen == null ||
                        destino == null ||
                        anio == null ||
                        mes == null ||
                        mes < 1 ||
                        mes > 12) {
                      return const Scaffold(
                        body: Center(
                          child: Text(
                            'No se han indicado los datos de la búsqueda de ofertas.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return MoreCheapPage(
                      args: BusquedaOfertasArgs(
                        origen: origen,
                        destino: destino,
                        mes: DateTime(anio, mes),
                      ),
                    );
                  },
                )
              ]
            ),
            GoRoute(
              path: 'confirmacion',
              builder: (context, state) => ReservationConfirmedPage(),
            ),
          ],
        ),

        // Ruta de la sección de reserva confirmada.
        GoRoute(
          path: '/reserva-confirmada',
          builder: (context, state) => SuccessPage(),
        ),

        // Ruta de la sección de mis reservas, incluyendo la ruta hija de detalle de reserva.
        GoRoute(
          path: '/mis-reservas',
          builder: (context, state) => MisReservasPage(),
          routes: [
            GoRoute(
              path: ':id', // Se emplea el parámetro 'id' para identificar la reserva específica.
              builder: (context, state) => ReservaDetallePage(id: int.tryParse(state.pathParameters['id'] ?? '')),
            ),
          ],
        ),

        // Ruta de la sección de ajustes.
        GoRoute(path: '/ajustes', builder: (context, state) => SettingsPage()),
      ],
    ),
  ],
);
}
