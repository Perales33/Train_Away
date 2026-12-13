import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/domain/models/stations.dart';
import 'package:train_away/domain/models/travel_category.dart';
import 'package:train_away/domain/models/travel_option.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';

class FormViewModel extends ChangeNotifier {
  FormViewModel({required TrainRepository trainRepository}) : _trainRepository = trainRepository;

  final TrainRepository _trainRepository;

  List<Station> _stations = [];
  List<TravelCategory> _categories = [];
  List<TravelOption> _options = [];
  bool _loading = true;
  String? _error;

  List<Station> get stations => List.unmodifiable(_stations);
  List<TravelCategory> get categories => List.unmodifiable(_categories);
  List<TravelOption> get options => List.unmodifiable(_options);
  bool get loading => _loading;
  String? get error => _error;

  Future<void> loadData({
    required ReservaViewModel reserva,
    required LastTrainViewModel lastTrain,
  }) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _trainRepository.getStations(),
        _trainRepository.getCategories(),
        _trainRepository.getTravelOptions(),
      ]);

      _stations = results[0] as List<Station>;
      _categories = results[1] as List<TravelCategory>;
      _options = results[2] as List<TravelOption>;

      await lastTrain.charge();

      final defaultOrigin = (await _trainRepository.getDefaultOrigin()).name;
      final defaultDestination =
          (await _trainRepository.getDefaultDestination()).name;

      final origin = reserva.origen.isNotEmpty
          ? reserva.origen
          : lastTrain.origen ?? defaultOrigin;

      final destination = reserva.destino.isNotEmpty
          ? reserva.destino
          : lastTrain.destino ?? defaultDestination;

      reserva.setTrayecto(origen: origin, destino: destination);

      if (reserva.categoria.isEmpty && _categories.isNotEmpty) {
        reserva.setCategorias(_categories.first.name);
      }

      if (reserva.opciones.isEmpty) {
        reserva.setOpciones({
          for (final option in _options) option.name: false,
        });
      }
    } catch (_) {
      _error = 'No se pudieron cargar los datos del formulario';
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}