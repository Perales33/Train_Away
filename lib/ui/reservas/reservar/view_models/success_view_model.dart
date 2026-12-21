import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';

// Restablece el formulario después de completar una reserva.
class SuccessViewModel extends ChangeNotifier {
  SuccessViewModel({required this._trainRepository});

  final TrainRepository _trainRepository;

  bool _loading = false;
  bool get loading => _loading;
  Future<void> resetForm({
    required ReservaViewModel reserva,
    required LastTrainViewModel lastTrain,
  }) async {
    _loading = true;
    notifyListeners();

    try {
      await lastTrain.charge();

      final catalogo = await _trainRepository.getCatalogo();
      final estaciones = catalogo.estaciones;

      final defaultOrigen = estaciones.first.name;
      final defaultDestino = estaciones[1].name;

      final origen = estaciones.any((s) => s.name == lastTrain.origen) ? lastTrain.origen! : defaultOrigen;
      final destino = estaciones.any((s) => s.name == lastTrain.destino) && lastTrain.destino != origen ? lastTrain.destino! : defaultDestino;
      reserva.resetReserva(origen: origen, destino: destino);
      reserva.setCategorias(catalogo.categorias.first.name);
      reserva.setOpciones({
        for(final opcion in catalogo.opciones) opcion.name: false
      });
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
