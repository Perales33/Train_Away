import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/domain/models/stations.dart';
import 'package:train_away/domain/models/travel_category.dart';
import 'package:train_away/domain/models/travel_option.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

class LocalTrainRepository implements TrainRepository {
  LocalTrainRepository(this._service);

  final MockTrainService _service;

  @override
  Future<List<Station>> getStations() => _service.getStations();

  @override
  Future<List<TravelCategory>> getCategories() => _service.getCategories();

  @override
  Future<List<TravelOption>> getTravelOptions() => _service.getTravelOptions();

  @override
  Future<List<TravelSchedule>> getSchedules() => _service.getSchedules();

  @override
  Future<Station> getDefaultOrigin() => _service.getDefaultOrigin();

  @override
  Future<Station> getDefaultDestination() => _service.getDefaultDestination();

  @override
  Future<TravelCategory> getDefaultCategory() => _service.getDefaultCategory();

  @override
  Future<TravelSchedule> getDefaultSchedule() => _service.getDefaultSchedule();
}