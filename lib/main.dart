import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';

import 'package:train_away/data/repositories/ofertas/oferts_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_local_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/api_service.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/ui/reservas/mis_reservas/pages/mis_reservas_page.dart';
import 'package:train_away/ui/reservas/mis_reservas/pages/reserva_detalle_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/more_cheap_page.dart';
import 'package:train_away/domain/models/busqueda_ofertas_args.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/reservas/reservar/pages/date_time_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/reservation_confirmed_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/success_page.dart';
import 'package:train_away/ui/reservas/reservar/pages/form_page.dart';
import 'package:train_away/ui/settings/pages/setting_page.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/mis_reservas_view_model.dart';
import 'package:train_away/ui/settings/view_models/setting_view_model.dart';
import 'package:train_away/ui/shared/widgets/navegation/bottom_nav_bar.dart';
import 'package:train_away/ui/shared/widgets/navegation/top_banner.dart';
import 'package:train_away/core/theme/app_theme.dart';

// Servicio simulado
// import 'package:train_away/data/repositories/ofertas/local_ofertas_repository.dart';
// import 'package:train_away/data/repositories/trenes/local_train_repository.dart';

// Servicio remoto
import 'package:train_away/data/repositories/trenes/remote_train_repository.dart';
import 'package:train_away/data/repositories/ofertas/remote_oferts_repository.dart';


// Inicia la aplicación Train Away.
void main() => runApp(
  // Providers de la aplicación.
  MultiProvider(
    providers: [
        // Servicio API
        Provider<ApiService>(
          create: (_) => ApiService(),
        ),

        // Reservas locales y su interfaz
        Provider<ReservationLocalRepository>(
          create: (_) => ReservationLocalRepository.instance,
        ),

        Provider<ReservationRepository>(
          create: (context) => context.read<ReservationLocalRepository>() 
        ),
        
        // Catálogo y horarios
        Provider<TrainRepository>(
          // Servicio con API.
          create: (context) => RemoteTrainRepository(
            api: context.read<ApiService>(), 
            horarios: const MockTrainService()
          ),

          // Servicio simulado.
          // create: (_) => LocalTrainRepository(const MockTrainService()),
        ),
        
        // Ofertas
        Provider<OfertsRepository>(
          // Servidor remoto.
          create: (context) => RemoteOfertsRepository(context.read<ApiService>()),

          // Servicio simulado.
          // create: (context) => LocalOfertsRepository(context.read<TrainRepository>())
        ),


        // Estado de la aplicación
        ChangeNotifierProvider(
          create: (_) => ReservaViewModel()
        ),
        
        ChangeNotifierProvider(
          create: (_) => LastTrainViewModel()
        ),
        
        ChangeNotifierProvider(
          create: (context) => MisReservasViewModel(context.read<ReservationRepository>())..chargeReservas(),
        ),
        
        ChangeNotifierProvider(
          create: (_) => ThemeViewModel()..loadTheme()
        ),
],
    child: const TrainAwayApp(),
  ),
);

// Configuración de las rutas de la aplicación utilizando GoRouter.
final _router = GoRouter(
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
                  builder: (context, state) => MoreCheapPage(args: state.extra! as BusquedaOfertasArgs),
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

class TrainAwayApp extends StatelessWidget {
  const TrainAwayApp({super.key});

  // Widget de la aplicación
  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<ThemeViewModel>().themeMode;
    return MaterialApp.router(
      title: 'Train Away',
      debugShowCheckedModeBanner: false,

      // Configuración del enrutador de la aplicación.
      routerDelegate: _router.routerDelegate,
      routeInformationProvider: _router.routeInformationProvider,
      routeInformationParser: _router.routeInformationParser,

      // Configuración de la localización de la aplicación.
      supportedLocales: const [Locale('en'), Locale('es')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        SfGlobalLocalizations.delegate,
      ],

      // Configuración del tema de la aplicación.
      themeMode: themeMode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
    );
  }
}
