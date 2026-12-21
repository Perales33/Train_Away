// Definimos la clase para poder seleccionar los elementos checkbox (Coche cama, Equipaje y Servicio restaurante)
class TravelOption {
  const TravelOption({required this.id, required this.name});

  final String id;
  final String name;
  // Devuelve si la opcion ha sido seleccionada o no
  bool get selected => false;
}
