// Clase para poder hacer el filtrado de datos para las ofertas
class BusquedaOfertasArgs {
  // Constructor de clase
  const BusquedaOfertasArgs({
    required this.origen,
    required this.destino,
    required this.mes,
  });

  final String origen;
  final String destino;
  final DateTime mes;
}
