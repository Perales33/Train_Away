import 'dart:math';

import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/domain/models/oferta.dart';
import 'package:train_away/data/repositories/ofertas/oferts_repository.dart';

// Repositorio de ofertas generado con datos locales.
class LocalOfertsRepository implements OfertsRepository{
  // Crea una instancia de LocalOfertsRepository con los datos proporcionados.
  LocalOfertsRepository(this._trains);

  final TrainRepository _trains;
  final Random _random = Random();

  // Retornamos como resultado un Stream de ofertas
  @override
  Stream<Oferta> ofertas() async* {
    final catalogo = await _trains.getCatalogo();
    final estaciones = catalogo.estaciones;

    // Sin al menos dos estaciones no hay trayectos posibles.
    if (estaciones.length < 2) return;

    // Creamos 50 ofertas creadas al azar
    for(var i = 0; i < 50; i++) {
      final origen = estaciones[_random.nextInt(estaciones.length)];
      var destino = estaciones[_random.nextInt(estaciones.length)];

      while(destino.id == origen.id) {
        destino = estaciones[_random.nextInt(estaciones.length)];
      }

      final mes = 1 + _random.nextInt(3);
      final dia = 1 + _random.nextInt(28);

      final precio = _random.nextInt(10) == 0 ? -_random.nextDouble() * 20 : 10 + _random.nextDouble() * 100;

      // Emitir la Oferta con yield (Stream)
      yield Oferta(
        fecha: DateTime(2027, mes, dia), 
        origen: origen.id, 
        destino: destino.id, 
        precio: precio
      );

      await Future.delayed(Duration(milliseconds: 200 + _random.nextInt(1001)));
    }
  }
}
