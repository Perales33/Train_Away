class BusquedaOfertasArgs {
  const BusquedaOfertasArgs({
    required this.origen,
    required this.destino,
    required this.mes,
  });

  final String origen;
  final String destino;
  final DateTime mes;
}