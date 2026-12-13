import 'package:train_away/domain/models/reserva.dart';
import 'dart:convert';

class ReservaDbDto extends Reserva
{
  ReservaDbDto({
    super.id,
    required super.origen,
    required super.destino,
    required super.pasajeros,
    required super.categoria,
    required super.opciones,
    required super.fecha,
    required super.hora
  });

  factory ReservaDbDto.fromDomain(Reserva reserva) => ReservaDbDto(
    id: reserva.id,
    origen: reserva.origen,
    destino: reserva.destino,
    pasajeros: reserva.pasajeros,
    categoria: reserva.categoria,
    opciones: reserva.opciones,
    fecha: reserva.fecha,
    hora: reserva.hora,
  );

  Reserva toDomain() => Reserva(
    id: id,
    origen: origen,
    destino: destino,
    pasajeros: pasajeros,
    categoria: categoria,
    opciones: opciones,
    fecha: fecha,
    hora: hora,
  );


  // Método que convierte la reserva en un mapa, para su almacenamiento o recuperación desde la API con JSON.
  Map<String, Object?> toMap() => {
    'id': id,
    'origen': origen,
    'destino': destino,
    'pasajeros': pasajeros,
    'categoria': categoria,
    'opciones': jsonEncode(opciones),
    'fecha': fecha.toIso8601String(),
    'hora': hora,
  };

  // Método que crea la reserva a partir del mapa, para su almacenamiento o recuperación desde la API con JSON.
  factory ReservaDbDto.fromMap(Map<String, Object?> map) {
    final opcionesJson = map['opciones'] as String? ?? '{}';
    final opcionesDecoded = jsonDecode(opcionesJson) as Map<String, dynamic>;

    return ReservaDbDto(
      id: map['id'] as int?,
      origen: map['origen'] as String,
      destino: map['destino'] as String,
      pasajeros: map['pasajeros'] as int,
      categoria: map['categoria'] as String,
      opciones: opcionesDecoded.map(
        (key, value) => MapEntry(key, value as bool),
      ),
      fecha: DateTime.parse(map['fecha'] as String),
      hora: map['hora'] as String,
    );
  }
}