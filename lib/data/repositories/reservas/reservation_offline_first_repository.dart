import 'package:train_away/data/repositories/reservas/reservation_local_repository.dart';
import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/data/services/api_train_service.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:train_away/domain/models/reserva_db_dto.dart';

class ReservationOfflineFirstRepository implements ReservationRepository {
  ReservationOfflineFirstRepository({
    required ReservationLocalRepository local,
    required ApiTrainService api,
  })  : _local = local, _api = api;

  final ReservationLocalRepository _local;
  final ApiTrainService _api;

  @override
  Future<int> insertReserva(Reserva reserva) async {
    final localId = await _local.insertReserva(reserva);

    try {
      final localSave = await _local.selectReserva(localId);

      if (localSave != null) {
        final respuestaApi = await _api.postReserva(localSave);
        final serverId = respuestaApi.id;

        if (serverId != null) {
          await _local.markSincronizada(localId, serverId);
        }
      }
    } catch (_) {
      // Si falla la API, permanece pendiente en SQLite.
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

  Future<void> pendingSincronizar() async {
    final filas = await _local.selectPendientes();

    for (final fila in filas) {
      final reserva = ReservaDbDto.fromMap(fila).toDomain();
      final localId = reserva.id;

      if (localId == null) continue;

      try {
        final respuestaApi = await _api.postReserva(reserva);
        final serverId = respuestaApi.id;

        if (serverId != null) {
          await _local.markSincronizada(localId, serverId);
        }
      } catch (_) {
        // Si falla, continúa pendiente para el próximo intento.
      }
    }
  }

  Future<List<Reserva>> chargeReservas() async
  {
    final locals = await _local.selectReservas();

    try {
      final remotas = await _api.getReserva();
      await _local.saveRemotas(remotas);
      return await _local.selectReservas();
    } catch (_) {
      return locals;
    }
  }
}