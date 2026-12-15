import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

class LocalTrainRepository implements TrainRepository {
  LocalTrainRepository(this._service);

  final MockTrainService _service;

  @override
  Future<Catalogo> getCatalogo() => _service.getCatalogo();

  @override
  Future<List<TravelSchedule>> getSchedules() =>
      _service.getSchedules();

  @override
  Future<TravelSchedule> getDefaultSchedule() => _service.getDefaultSchedule();
}