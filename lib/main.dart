import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/app.dart';
import 'package:train_away/data/repositories/ofertas/oferts_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_local_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/api_service.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/mis_reservas_view_model.dart';
import 'package:train_away/ui/settings/view_models/setting_view_model.dart';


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
    child: const App(),
  ),
);


