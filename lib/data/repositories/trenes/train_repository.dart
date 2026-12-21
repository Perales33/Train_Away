import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

// Contrato para consultar el catálogo y los horarios de trenes.
abstract class TrainRepository {
  Future<Catalogo> getCatalogo();
  Future<List<TravelSchedule>> getSchedules();
  Future<TravelSchedule> getDefaultSchedule();
}
