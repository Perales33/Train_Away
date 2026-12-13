import 'package:train_away/domain/models/reserva.dart';

class ReservaApiDto extends Reserva
{
  ReservaApiDto({
    super.id,
    required super.origen,
    required super.destino,
    required super.pasajeros,
    required super.categoria,
    required super.opciones,
    required super.fecha,
    required super.hora
  });

  factory ReservaApiDto.fromDomain(Reserva reserva) => ReservaApiDto(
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


  // Método que convierte la reserva en un mapa, para su almacenamiento o recuperación desde SQLite.
  Map<String, Object?> toJson() => {
    'id': id,
    'origen': origen,
    'destino': destino,
    'pasajeros': pasajeros,
    'categoria': categoria,
    'opciones': opciones,
    'fecha': fecha.toIso8601String(),
    'hora': hora,
  };

  // Método que crea la reserva a partir del mapa, para su almacenamiento o recuperación desde SQLite.
  factory ReservaApiDto.fromJson(Map<String, Object?> json) {
    return ReservaApiDto(
      id: json['id'] as int?,
      origen: json['origen'] as String,
      destino: json['destino'] as String,
      pasajeros: json['pasajeros'] as int,
      categoria: json['categoria'] as String,
      opciones: Map<String, bool>.from(json['opciones'] as Map),
      fecha: DateTime.parse(json['fecha'] as String),
      hora: json['hora'] as String,
    );
  }
}