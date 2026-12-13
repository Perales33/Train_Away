import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/data/services/api_train_service.dart';
import 'package:train_away/domain/models/reserva.dart';

class ReservationApiRepository implements ReservationRepository
{
  ReservationApiRepository(this._apiTrainService);

  final ApiTrainService _apiTrainService;

  @override 
  Future<int> insertReserva(Reserva reserva) async
  {
    final reservaCreada = await _apiTrainService.postReserva(reserva);
    final id = reservaCreada.id;

    if(id == null)
    {
      throw Exception('La API o devolvió el ID de la reserva');
    }

    return id;
  }

  @override
  Future<List<Reserva>> selectReservas()
  {
    return _apiTrainService.getReserva();
  }

  @override
  Future<Reserva?> selectReserva(int id) async {
    final reservas = await _apiTrainService.getReserva();

    for(final reserva in reservas)
    {
      if(reserva.id == id)
      {
        return reserva;
      }
    }
    return null;
  }
}