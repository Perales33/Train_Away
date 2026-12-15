import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/api_service.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

class RemoteTrainRepository implements TrainRepository {
  RemoteTrainRepository({
    required this._api,
    required this._horarios,
  });

  final ApiService _api;
  final MockTrainService _horarios;

  // Evita descargar el catálogo otra vez al volver al formulario o desde las ofertas.
  Catalogo? _cache;

  @override
  Future<Catalogo> getCatalogo() async => _cache ??= await _api.getCatalogo();

  @override
  Future<List<TravelSchedule>> getSchedules() =>
      _horarios.getSchedules();

  @override
  Future<TravelSchedule> getDefaultSchedule() =>
      _horarios.getDefaultSchedule();
}