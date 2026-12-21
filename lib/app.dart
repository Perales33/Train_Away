import 'package:train_away/core/theme/app_theme.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/ui/settings/view_models/setting_view_model.dart';
import 'package:train_away/router/router.dart';

// Clase de configuración de la aplicación
class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  // Se crea una única vez para que un rebuild (por ejemplo, al cambiar el tema)
  // no reinicie la navegación a la ruta inicial.
  final GoRouter _router = crearRouter();

  // Widget de la aplicación
  @override
  Widget build(BuildContext context) {
    // Tema de la aplicación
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
