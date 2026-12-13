import 'package:train_away/data/repositories/reservas/reservation_local_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/data/services/api_train_service.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:train_away/domain/models/reserva_db_dto.dart';

class ReservationOfflineFirstRepository implements ReservationRepository
{
  ReservationOfflineFirstRepository({
    required ReservationLocalRepository local,
    required ApiTrainService api,
  }): _local = local, _api = api;

  final ReservationLocalRepository _local;
  final ApiTrainService _api;

  @override
  Future<int> insertReserva(Reserva reserva) async{
    final localId = await _local.insertReserva(reserva);

    try {
      final localSave = await _local.selectReserva(localId);

      if(localSave != null)
      {
        await _api.postReserva(localSave);
        await _local.markSincronizada(localId);
      }
    } catch (_) {
      
    }

    return localId;
  }

  @override
  Future<List<Reserva>> selectReservas() {
    return _local.selectReservas();
  }

  @override
  Future<Reserva?> selectReserva(int id) {
    return _local.selectReserva(id);
  }

  Future<void> pendingSincronizar() async
  {
    final filas = await _local.selectPendientes();

    for(final fila in filas)
    {
      final reserva = ReservaDbDto.fromMap(fila).toDomain();
      final idLocal = reserva.id;

      if(idLocal == null)
      {
        continue;
      }

      try {
        await _api.postReserva(reserva);
        await _local.markSincronizada(idLocal);
      } 
      catch (_) {
        
      }
    }
  }
}