import 'package:train_away/core/theme/app_theme.dart';
import 'package:syncfusion_localizations/syncfusion_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalMaterialLocalizations, GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/ui/settings/view_models/setting_view_model.dart';
import 'package:train_away/router/router.dart';

// Clase de configuración de la aplicación
class App extends StatelessWidget {
  const App({super.key});

  // Widget de la aplicación
  @override
  Widget build(BuildContext context) {
    // Tema y Sistema de rutas de la aplicación
    final themeMode = context.watch<ThemeViewModel>().themeMode;
    final router = crearRouter();
    
    return MaterialApp.router(
      title: 'Train Away',
      debugShowCheckedModeBanner: false,

      // Configuración del enrutador de la aplicación.
      routerDelegate: router.routerDelegate,
      routeInformationProvider: router.routeInformationProvider,
      routeInformationParser: router.routeInformationParser,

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
