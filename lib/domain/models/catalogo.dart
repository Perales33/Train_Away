import 'package:train_away/domain/models/stations.dart';
import 'package:train_away/domain/models/travel_category.dart';
import 'package:train_away/domain/models/travel_option.dart';

class Catalogo 
{
  const Catalogo({
    required this._estaciones,
    required this._categorias,
    required this._opciones
  });

  final List<Station> _estaciones;
  final List<TravelCategory> _categorias;
  final List<TravelOption> _opciones;

  List<Station> get estaciones => _estaciones;
  List<TravelCategory> get categorias => _categorias;
  List<TravelOption> get opciones => _opciones;

  factory Catalogo.fromJson(Map<String, dynamic> json) {
    return Catalogo(
      estaciones: (json['estaciones'] as List)
        .map((item) => Station(
          id: item['id'] as String, 
          name: item['nombre'] as String)
        ).toList(), 
      categorias: (json['categorias'] as List)
        .map((item) => TravelCategory(
          id: item['id'] as String, 
          name: item['nombre'] as String)
        ).toList(),
      opciones: (json['opciones'] as List)
        .map((item) => TravelOption(
            id: item['id'] as String, 
            name: item['nombre'] as String,
          )
        ).toList(),
    );
  }

}