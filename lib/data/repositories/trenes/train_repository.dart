import 'package:train_away/domain/models/stations.dart';
import 'package:train_away/domain/models/travel_category.dart';
import 'package:train_away/domain/models/travel_option.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

abstract class TrainRepository {
  Future<List<Station>> getStations();
  Future<List<TravelCategory>> getCategories();
  Future<List<TravelOption>> getTravelOptions();
  Future<List<TravelSchedule>> getSchedules();

  Future<Station> getDefaultOrigin();
  Future<Station> getDefaultDestination();
  Future<TravelCategory> getDefaultCategory();
  Future<TravelSchedule> getDefaultSchedule();
}