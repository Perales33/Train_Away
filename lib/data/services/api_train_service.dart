import 'dart:convert';

import 'package:train_away/domain/models/reserva_api_dto.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:http/http.dart' as http;

class ApiTrainService 
{
  ApiTrainService({ http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _base = 'API_URL';

  Future<List<Reserva>> getReserva() async 
  {
    final r = await _client.get(Uri.parse('$_base/ruta'));

    if(r.statusCode != 200)
    {
      throw Exception('HTTP Error: ${r.statusCode}');
    }

    final List<dynamic> datos = jsonDecode(r.body);

    return datos.map((e) => ReservaApiDto.fromJson(e as Map<String, dynamic>).toDomain()).toList();
  }

  Future<Reserva> postReserva(Reserva reserva) async
  {
    final datos = ReservaApiDto.fromDomain(reserva).toJson()..remove('id');

    final r = await _client.post(
      Uri.parse('$_base/todos'),
      headers: {  'Content-Type': 'application/json; charset=UTF-8' },
      body: jsonEncode(datos)
    );

    if(r.statusCode != 201)
    {
      throw Exception('HTTP Error: ${r.statusCode}');
    }

    return ReservaApiDto.fromJson(jsonDecode(r.body) as Map<String, dynamic>).toDomain();
  }
}