import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Clase que maneja la persistencia de Origen y Destino en SharedPreferences de forma asíncrona.
// Recuerda el último origen y destino para sugerirlos en otra reserva.
class LastTrainViewModel extends ChangeNotifier {
  // Claves para almacenar los valores.
  static const String _claveOrigen = 'last_train_origen';
  static const String _claveDestino = 'last_train_destino';

  // Instancia de SharedPreferences para acceder a los datos de forma asíncrona.
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  String? _origen;
  String? _destino;

  // Getters para acceso a los datos.
  String? get origen => _origen;
  String? get destino => _destino;
  bool get lastTrain => _origen != null && _destino != null;
  
  // Método para cargar los valores de Origen y Destino en el shared_preferences.
  Future<void> charge() async {
    _origen = await _preferences.getString(_claveOrigen);
    _destino = await _preferences.getString(_claveDestino);
    notifyListeners();
  }

  // Método para guardar los datos de Origen y Destino en el shared_preferences.
  Future<void> save({
    required String origen,
    required String destino
  }) async {
    await _preferences.setString(_claveOrigen, origen);
    await _preferences.setString(_claveDestino, destino);

    _origen = origen;
    _destino = destino;
    notifyListeners();
  }
}
