import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';
import 'package:train_away/data/repositories/reservas/reservation_local_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_offline_first_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/data/repositories/trenes/local_train_repository.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/api_train_service.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/ui/reservas/mis_reservas/mis_reservas_page.dart';
import 'package:train_away/ui/reservas/mis_reservas/reserva_detalle_page.dart';

import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/reservas/reservar/date_time_page.dart';
import 'package:train_away/ui/reservas/reservar/reservation_confirmed_page.dart';
import 'package:train_away/ui/reservas/reservar/success_page.dart';
import 'package:train_away/ui/reservas/reservar/form_page.dart';
import 'package:train_away/ui/settings/setting_page.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/mis_reservas_view_model.dart';
import 'package:train_away/ui/settings/view_models/setting_view_model.dart';
import 'package:train_away/ui/shared/widgets/navegation/bottom_nav_bar.dart';
import 'package:train_away/ui/shared/widgets/navegation/top_banner.dart';
import 'package:train_away/core/theme/app_theme.dart';

// Inicia la aplicación Train Away.
void main() => runApp(
  // Providers de la aplciación.
  MultiProvider(
    providers: [
        // Datos de trenes        
        Provider<TrainRepository>(
          create: (_) => LocalTrainRepository(const MockTrainService()),
        ),

        // Fuentes para las reservas
        Provider<ApiTrainService>(
          create: (_) => ApiTrainService(),
        ),
        
        Provider<ReservationLocalRepository>(
          create: (_) => ReservationLocalRepository.instance,
        ),
        
        Provider<ReservationOfflineFirstRepository>(
          create: (context) {
            final repository = ReservationOfflineFirstRepository(
              local: context.read<ReservationLocalRepository>(),
              api: context.read<ApiTrainService>(),
            );

            repository.pendingSincronizar();
            return repository;
          },
        ),
        
        Provider<ReservationRepository>(
          create: (context) =>
              context.read<ReservationOfflineFirstRepository>(),
        ),

        // Estado de la aplicación
        ChangeNotifierProvider(create: (_) => ReservaViewModel()),
        
        ChangeNotifierProvider(create: (_) => LastTrainViewModel()),
        
        ChangeNotifierProvider(
          create: (context) =>
              MisReservasViewModel(context.read<ReservationRepository>())
                ..chargeReservas(),
        ),
        
        ChangeNotifierProvider(create: (_) => ThemeViewModel()..loadTheme()),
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
              builder: (context, state) => DateTimePage()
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
