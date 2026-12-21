import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

// Repositorio de trenes que utiliza el servicio local simulado.
class LocalTrainRepository implements TrainRepository {
  LocalTrainRepository(this._service);

  final MockTrainService _service;

  // Devolvemos el catálogo, los horarios y el horario por defecto
  @override
  Future<Catalogo> getCatalogo() => _service.getCatalogo();

  @override
  Future<List<TravelSchedule>> getSchedules() => _service.getSchedules();

  @override
  Future<TravelSchedule> getDefaultSchedule() => _service.getDefaultSchedule();
}
