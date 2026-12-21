import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/domain/models/reserva.dart';

// ViewModel de la pantalla de los detalles de las reservas.
// Carga una reserva concreta y expone los estados de carga y error.
class ReservaDetalleViewModel extends ChangeNotifier {
  ReservaDetalleViewModel({required this._repository});

  final ReservationRepository _repository;

  // Variables para manejar los estados
  Reserva? _reserva;
  bool _cargando = true;
  String? _error;

  // Getters
  Reserva? get reserva => _reserva;
  bool get cargando => _cargando;
  String? get error => _error;

  // Método para gestionar la carga de la reserva
  Future<void> cargar(int? id) async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      if (id == null) {
        _error = 'El identificador de la reserva no es válido';
        return;
      }

      _reserva = await _repository.selectReserva(id);
      if (_reserva == null) {
        _error = 'No se encontró la reserva solicitada.';
      }
    } catch (_) {
      _error = 'No se pudo cargar la reserva';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }
}
