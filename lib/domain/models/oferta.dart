// Clase oferta para poder recuperar los datos desde la API o de la implementación local
class Oferta 
{
  // Constructor de clase
  const Oferta({
    required this.fecha,
    required this.origen,
    required this.destino,
    required this.precio
  });

  final DateTime fecha;
  final String origen;
  final String destino;
  final double precio;

  // Convertir la oferta en un mapa desde un json para cargarlos datos en dart
  factory Oferta.fromJson(Map<String, dynamic> json)
  {
    return Oferta(
      fecha: DateTime.parse(json['fecha'] as String), 
      origen: json['origen'] as String, 
      destino: json['destino'] as String, 
      precio: (json['precio'] as num).toDouble()
    );
  }
}
