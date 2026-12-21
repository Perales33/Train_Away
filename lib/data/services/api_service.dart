import 'dart:convert';

import 'package:train_away/domain/models/oferta.dart';
import 'package:http/http.dart' as http;
import 'package:train_away/domain/models/catalogo.dart';

// Servicio que centraliza las peticiones HTTP de trenes y ofertas.
class ApiService 
{
  // Crea una instancia de ApiService con el cliente actual o crear un cliente por defecto.
  ApiService({ http.Client? client}) : _client = client ?? http.Client();

  // Variables para definir la ruta de la API y el cliente que se conecta
  final http.Client _client;
  static const _base = 'https://mazarredos.com/cursos/train_away';

  // Descargar el catálogo de la API
  Future<Catalogo> getCatalogo() async 
  {
    final r = await _client.get(Uri.parse('$_base/catalogo.json')).timeout(const Duration(seconds: 10));
    if(r.statusCode != 200)
    {
      throw Exception('HTTP Error: ${r.statusCode}');
    }

    final json = jsonDecode(utf8.decode(r.bodyBytes));

    return Catalogo.fromJson(json);
  }

  // Descargar la lista de ofertas
  Future<List<Oferta>> getOfertas() async
  {
    final r = await _client.get(Uri.parse('$_base/ofertas.json')).timeout(const Duration(seconds: 10));
    if(r.statusCode != 200)
    {
      throw Exception('HTTP Error: ${r.statusCode}');
    }

    final json = jsonDecode(utf8.decode(r.bodyBytes)) as List;

    return json.map((item) => Oferta.fromJson(item as Map<String, dynamic>)).toList();
  }
}
