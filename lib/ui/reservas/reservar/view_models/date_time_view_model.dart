import 'package:flutter/foundation.dart';
import 'package:train_away/data/services/mock_train_service.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

class DateTimeViewModel extends ChangeNotifier {
  DateTimeViewModel({required MockTrainService trainService})
      : _trainService = trainService;

  final MockTrainService _trainService;

  List<TravelSchedule> _schedules = [];
  bool _loading = false;
  String? _error;

  List<TravelSchedule> get schedules => List.unmodifiable(_schedules);
  bool get loading => _loading;
  String? get error => _error;

  String? get defaultHour {
    for (final schedule in _schedules) {
      if (schedule.id == MockTrainService.defaultScheduleId) {
        return schedule.time;
      }
    }
    return _schedules.isEmpty ? null : _schedules.first.time;
  }

  Future<void> loadSchedules() async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      _schedules = await _trainService.getSchedules();
    } catch (_) {
      _error = 'No se pudieron cargar los horarios';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}