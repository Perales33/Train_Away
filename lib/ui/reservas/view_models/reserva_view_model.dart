import 'package:flutter/foundation.dart';

import 'package:train_away/domain/models/reserva.dart';

// Estado del borrador de reserva compartido entre las pantallas del flujo.
class ReservaViewModel extends ChangeNotifier
{
  // Variables con valores por defecto de la reserva.
  String _origen = '';
  String _destino = '';
  int _pasajeros = 1;
  String _categoria = '';
  Map<String, bool> _extras = {};
  DateTime? _fecha;
  String? _hora;
  double? _precio;

  // Getters para el acceso a los datos.
  String get origen => _origen;
  String get destino => _destino;
  int get pasajeros => _pasajeros;
  String get categoria => _categoria;
  Map<String, bool> get opciones => Map.unmodifiable(_extras);
  DateTime? get fecha => _fecha;
  String? get hora => _hora;
  double? get precio => _precio;

  // Setters para actualizar datos y notificar de los cambios.
  void setTrayecto({
    required String origen,
    required String destino
  }) {
      _origen = origen;
      _destino = destino;
      notifyListeners();
  }

  void setOrigen(String origen) {
    _origen = origen;
    notifyListeners();
  }

  void setDestino (String destino) {
    _destino = destino;
    notifyListeners();
  }

  void setPasajeros(int pasajeros) { 
    _pasajeros = pasajeros;
    notifyListeners();
  }

  void setCategorias(String categoria) {
    _categoria = categoria;
    notifyListeners();
  }

  void setOpcion(String nombre, bool opcion) {
    _extras = {
      ..._extras,
      nombre: opcion,
    };
    notifyListeners();
  }

  void setOpciones(Map<String, bool> opciones) {
    _extras = Map<String, bool>.from(opciones);
    notifyListeners();
  }

  void setFecha(DateTime? fecha) {
    _fecha = fecha;
    _precio = null;
    notifyListeners();
  } 

  void setHora(String? hora) {
    _hora = hora;
    notifyListeners();
  }

  void setPrecio(double? precio)
  {
    _precio = precio;
    notifyListeners();
  }

  // Método que permite crear la reserva a partir de los datos.
  Reserva crearReserva()
  {
    // Comprueba los campos obligatorios antes de crear la reserva definitiva.
    final fechaSel = _fecha;
    final horaSel = _hora;
    if(_origen.isEmpty || _destino.isEmpty || _categoria.isEmpty || fechaSel == null || horaSel == null) {
      throw StateError('Faltan datos para la reserva');
    }

    // Deuelve la reserva
    return Reserva(
      origen: _origen, 
      destino: _destino, 
      pasajeros: _pasajeros, 
      categoria: _categoria, 
      opciones: Map<String, bool>.from(_extras), 
      fecha: fechaSel, 
      hora: horaSel,
      precio: _precio
    );
  }

  // Método para resetear la reserva manteniendo los valores por defecto.
  void resetReserva({
    required String origen,
    required String destino
  }) {
    // Limpia las selecciones y conserva el trayecto indicado como inicio.
    _origen = origen;
    _destino = destino;
    _pasajeros = 1;
    _categoria = '1ª Clase';
    _extras = { for (final nombre in _extras.keys) nombre: false };
    _fecha = null;
    _hora = null;
    _precio = null;
    notifyListeners();
  }
}
