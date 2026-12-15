import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

abstract class TrainRepository {
  Future<Catalogo> getCatalogo();
  Future<List<TravelSchedule>> getSchedules();
  Future<TravelSchedule> getDefaultSchedule();
}