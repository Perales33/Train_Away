import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/domain/models/stations.dart';
import 'package:train_away/domain/models/travel_category.dart';
import 'package:train_away/domain/models/travel_option.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';

// Carga los datos del catálogo y prepara los valores iniciales del formulario.
class FormViewModel extends ChangeNotifier {
  FormViewModel({required this._trainRepository});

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
    // Recupera selecciones válidas o establece valores iniciales del catálogo.
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final catalogo = await _trainRepository.getCatalogo();

      _stations = catalogo.estaciones;
      _categories = catalogo.categorias;
      _options = catalogo.opciones;
      if(_stations.length < 2 || _categories.isEmpty)
      {
        throw StateError('El catálogo no tiene los suficientes datos');
      }

      await lastTrain.charge();

      final defaultOrigen = _stations.first.name;
      final defaultDestino = _stations[1].name;

      final origenSaved = reserva.origen.isNotEmpty ? reserva.origen : lastTrain.origen;
      final destinoSaved = reserva.destino.isNotEmpty ? reserva.destino : lastTrain.destino;

      final origen = _stations.any((s) => s.name == origenSaved)
        ? origenSaved! : defaultOrigen;

      final destination = _stations.any((s) => s.name == destinoSaved) && destinoSaved != origen
        ? destinoSaved! : defaultDestino;

      reserva.setTrayecto(origen: origen, destino: destination);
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
