import 'package:flutter/foundation.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';

// Mantiene las reservas guardadas y coordina su consulta y persistencia.
class MisReservasViewModel extends ChangeNotifier {
  // Constructor de la base de datos.
  MisReservasViewModel(this._repository);

  // Instancia de la base de datos.
  final ReservationRepository _repository;

  List<Reserva> _reservas = [];
  bool _cargando = false;
  String? _error;

  // Getters para acceder a los datos, ver el estado y obtener los errores.
  List<Reserva> get reservas => List.unmodifiable(_reservas);
  bool get cargando => _cargando;
  String? get error => _error;

  // Método para cargar las reservas desde la base de datos.
  Future<void> chargeReservas() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      _reservas = await _repository.selectReservas();
    } catch (e) {
      _error = 'No se pudieron cargar las reservas';
    } finally {
      _cargando = false;
      notifyListeners();
    }
  }

  // Método para guardar en la base de datos una reserva y actualizar las resevas en memoria.
  Future<Reserva> saveReserva(Reserva reserva) async {
    final id = await _repository.insertReserva(reserva);
    final savedReserva = Reserva(
      id: id,
      origen: reserva.origen,
      destino: reserva.destino,
      pasajeros: reserva.pasajeros,
      categoria: reserva.categoria,
      opciones: reserva.opciones,
      fecha: reserva.fecha,
      hora: reserva.hora,
      precio: reserva.precio
    );

    _reservas = [savedReserva, ..._reservas];
    notifyListeners();

    return savedReserva;
  }

  // Método que permite seleccionar una reserva dado su id.
  Future<Reserva?> selectReserva(int id) {
    return _repository.selectReserva(id);
  }
}
