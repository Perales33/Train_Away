import 'package:flutter/foundation.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';

class SuccessViewModel extends ChangeNotifier {
  SuccessViewModel({required MockTrainService trainService}) : _trainService = trainService;

  final MockTrainService _trainService;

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

      final defaultOrigin = (await _trainService.getDefaultOrigin()).name;
      final defaultDestination =
          (await _trainService.getDefaultDestination()).name;

      final origin = lastTrain.origen ?? defaultOrigin;
      final savedDestination = lastTrain.destino;
      final destination =
          savedDestination != null && savedDestination != origin
              ? savedDestination
              : defaultDestination;

      reserva.resetReserva(origen: origin, destino: destination);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}