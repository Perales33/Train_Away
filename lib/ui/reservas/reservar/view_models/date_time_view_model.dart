import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/domain/models/travel_schedule.dart';


class DateTimeViewModel extends ChangeNotifier {
  DateTimeViewModel({required TrainRepository trainRepository}) : _trainRepository = trainRepository;

  final TrainRepository _trainRepository;

  List<TravelSchedule> _schedules = [];
  TravelSchedule? _defaultSchedule;
  DateTime _visibleMonth = DateTime.now();
  bool _loading = false;
  String? _error;

  List<TravelSchedule> get schedules => List.unmodifiable(_schedules);
  DateTime get visibleMonth => _visibleMonth;
  bool get loading => _loading;
  String? get error => _error;

  String? get defaultHour => _defaultSchedule?.time;

  void setVisibleMonth(DateTime fecha) {
    final mes = DateTime(fecha.year, fecha.month);

    if(_visibleMonth.year == mes.year && _visibleMonth.month == mes.month)
    {
      return;
    }

    _visibleMonth = mes;
    notifyListeners();
  }

  Future<void> loadSchedules() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _trainRepository.getSchedules(),
        _trainRepository.getDefaultSchedule(),
      ]);

      _schedules = results[0] as List<TravelSchedule>;
      _defaultSchedule = results[1] as TravelSchedule;
    } catch (_) {
      _error = 'No se pudieron cargar los horarios';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}