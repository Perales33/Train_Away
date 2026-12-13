import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';

class SuccessViewModel extends ChangeNotifier {
  SuccessViewModel({required TrainRepository trainRepository}) : _trainRepository = trainRepository;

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

      final defaultOrigin = (await _trainRepository.getDefaultOrigin()).name;
      final defaultDestination =
          (await _trainRepository.getDefaultDestination()).name;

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