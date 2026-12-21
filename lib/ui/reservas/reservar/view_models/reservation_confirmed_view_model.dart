// lib/ui/reservas/view_models/confirmacion_reserva_view_model.dart
import 'package:flutter/foundation.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/mis_reservas_view_model.dart';

// Guarda la reserva y actualiza el último trayecto seleccionado.
class ConfirmacionReservaViewModel extends ChangeNotifier {
  bool _guardando = false;
  String? _error;
  bool get guardando => _guardando;
  String? get error => _error;
  Future<bool> confirmar({
    required Reserva reserva,
    required MisReservasViewModel misReservas,
    required LastTrainViewModel lastTrain,
  }) async {
    _guardando = true;
    _error = null;
    notifyListeners();

    try {
      await misReservas.saveReserva(reserva);
      await lastTrain.save(
        origen: reserva.origen,
        destino: reserva.destino,
      );
      return true;
    } catch (_) {
      _error = 'No se pudo guardar la reserva';
      return false;
    } finally {
      _guardando = false;
      notifyListeners();
    }
  }
}
