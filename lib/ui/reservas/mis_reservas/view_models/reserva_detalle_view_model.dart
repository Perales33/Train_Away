import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/domain/models/reserva.dart';

class ReservaDetalleViewModel extends ChangeNotifier {
  ReservaDetalleViewModel({required ReservationRepository repository}) : _repository = repository;

  final ReservationRepository _repository;

  Reserva? _reserva;
  bool _cargando = true;
  String? _error;

  Reserva? get reserva => _reserva;
  bool get cargando => _cargando;
  String? get error => _error;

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