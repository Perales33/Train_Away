import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:train_away/models/clases_reserva/reserva_model.dart';
import 'package:train_away/providers/last_train_provider.dart';
import 'package:train_away/mocks/mock_service.dart';

// Permite reiniciar la reserva y redirigir al usuario a la página de reserva desde donde se llama al método.
Future<void> reiniciarReserva(BuildContext context) async {
  final reserva = context.read<ReservaModel>();
  final lastTrain = context.read<LastTrainProvider>();

  await lastTrain.charge();

  if (!context.mounted) {
    return;
  }

  const mock = MockService();

  final defaultOrigen = (await mock.getDefaultOrigin()).name;
  final defaultDestino = (await mock.getDefaultDestination()).name;

  final origen = lastTrain.origen ?? defaultOrigen;
  final destinoGuardado = lastTrain.destino;

  final destino = destinoGuardado != null && destinoGuardado != origen
      ? destinoGuardado
      : defaultDestino;
  
  reserva.resetReserva(origen: origen, destino: destino);
  context.go('/reservar');
}
