import 'dart:math';

import 'package:train_away/data/services/api_service.dart';
import 'package:train_away/domain/models/oferta.dart';
import 'package:train_away/data/repositories/ofertas/oferts_repository.dart';

// Repositorio que obtiene ofertas de la API y las emite progresivamente.
class RemoteOfertsRepository implements OfertsRepository{
  RemoteOfertsRepository(this._api);

  final ApiService _api;
  final Random _random = Random();

  @override
  Stream<Oferta> ofertas() async* {
    final lista = (await _api.getOfertas())..shuffle(_random);

    for(final oferta in lista) {
      yield oferta;
      await Future.delayed(
        Duration(
          milliseconds: 200 + _random.nextInt(1001)
        )
      );
    }
  }
}
