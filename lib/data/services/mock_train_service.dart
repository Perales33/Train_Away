import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:train_away/domain/models/catalogo.dart';
import 'package:train_away/domain/models/travel_schedule.dart';

// Servicio local con datos de ejemplo para estaciones y horarios.
class MockTrainService {
  const MockTrainService();

  // Obtener el catálogo que se carga desde el archivo .json, que está descargado desde la API
  Future<Catalogo> getCatalogo() async {
    final contenido = await rootBundle.loadString('assets/catalogo.json');
    final json = jsonDecode(contenido) as Map<String, dynamic>;
    return Catalogo.fromJson(json);
  }
  
  // Obtener los calendarios
  Future<List<TravelSchedule>> getSchedules() async => const [
    TravelSchedule(id: '07-00', time: '07:00'),
    TravelSchedule(id: '09-00', time: '09:00'),
    TravelSchedule(id: '11-00', time: '11:00'),
    TravelSchedule(id: '13-00', time: '13:00'),
    TravelSchedule(id: '15-00', time: '15:00'),
    TravelSchedule(id: '17-00', time: '17:00'),
    TravelSchedule(id: '19-00', time: '19:00'),
    TravelSchedule(id: '21-00', time: '21:00'),
  ];

  // Devolver el horario por defecto
  Future<TravelSchedule> getDefaultSchedule() async {
    final horarios = await getSchedules();
    return horarios.firstWhere((horario) => horario.id == '07-00');
  }
}
