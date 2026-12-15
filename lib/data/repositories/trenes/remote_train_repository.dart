import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/api_catalogo_service.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

class RemoteTrainRepository implements TrainRepository {
  RemoteTrainRepository({
    required ApiTrainService api,
    required MockTrainService horarios,
  })  : _api = api, _horarios = horarios;

  final ApiTrainService _api;
  final MockTrainService _horarios;

  @override
  Future<Catalogo> getCatalogo() => _api.getCatalogo();

  @override
  Future<List<TravelSchedule>> getSchedules() =>
      _horarios.getSchedules();

  @override
  Future<TravelSchedule> getDefaultSchedule() =>
      _horarios.getDefaultSchedule();
}