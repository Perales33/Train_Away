import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:train_away/data/repositories/ofertas/oferts_repository.dart';
import 'package:train_away/domain/models/oferta.dart';

// Busca las ofertas del trayecto y mantiene las más baratas por día.
class MoreCheapViewModel extends ChangeNotifier{
  MoreCheapViewModel(this._repository);

  final OfertsRepository _repository;
  StreamSubscription<Oferta>? _subscription;
  final Map<DateTime, Oferta> _bestOferts = {};

  String? _origen;
  String? _destino;
  DateTime? _mes;

  int _received = 0;
  bool _loading = false;
  bool _finalized = false;
  String? _error;
  int get received => _received;
  bool get loading => _loading;
  bool get finalized => _finalized;
  String? get error => _error;
  List<Oferta> get ranking{
    final lista = _bestOferts.values.toList()..sort((a, b) => a.precio.compareTo(b.precio));
    return lista.take(5).toList();
  }
  
  Future<void> buscar({
    required String origen,
    required String destino,
    required DateTime mes,
  }) async {
    // Cancela la búsqueda anterior antes de empezar una nueva.
    await _subscription?.cancel();

    _origen = origen;
    _destino = destino;
    _mes = DateTime(mes.year, mes.month);
    _bestOferts.clear();
    _received = 0;
    _loading = true;
    _finalized = false;
    _error = null;
    notifyListeners();


    final count = _repository.ofertas().transform(
      StreamTransformer<Oferta, Oferta>.fromHandlers(
        handleData: (oferta, sink) {
          _received++;
          notifyListeners();
          sink.add(oferta);
        },
        handleDone: (sink) {
          sink.close();
        }, 
      )
    );

    _subscription = count.timeout(
      const Duration(seconds: 3), 
      onTimeout: (sink) => sink.close()
    )
    .where(_esValida)
    .map((oferta) => Oferta(
      fecha: DateTime(oferta.fecha.year, oferta.fecha.month, oferta.fecha.day), 
      origen: oferta.origen, 
      destino: oferta.destino, 
      precio: oferta.precio
      )
    )
    .distinct(
      (a, b) => 
      a.fecha == b.fecha && 
      a.origen == b.origen &&
      a.destino == b.destino && 
      a.precio == b.precio
    ). listen(
      _procesar,
      onError: (_) {
        _error = 'No se pudieron cargar las ofertas. Inténtalo de nuevo.';
        _loading = false;
        notifyListeners();
      },
      onDone: () {
        _loading = false;
        _finalized = true;
        notifyListeners();
      }
    );
  }
  bool _esValida(Oferta oferta)
  {
    // Comprueba que la oferta corresponda al trayecto, mes y precio solicitados.
    final mes = _mes!;

    return oferta.precio > 0 &&
      oferta.origen == _origen &&
      oferta.destino == _destino &&
      oferta.fecha.year == mes.year &&
      oferta.fecha.month == mes.month;
  }
  void _procesar(Oferta oferta)
  {
    // Guarda la oferta solo si es la más barata de esa fecha.
    final dia = DateTime(
      oferta.fecha.year,
      oferta.fecha.month,
      oferta.fecha.day
    );

    final anterior = _bestOferts[dia];
    if(anterior == null || oferta.precio < anterior.precio) {
      _bestOferts[dia] = oferta;
    }
    notifyListeners();
  }

  @override 
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
