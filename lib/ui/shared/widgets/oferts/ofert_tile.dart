import 'package:material_ui/material_ui.dart';
import 'package:train_away/domain/models/oferta.dart';
import 'package:go_router/go_router.dart';

// Widget para construir las ofertas procedentes del repositorio de Ofert_repository.dart
class OfertTile extends StatelessWidget {
  const OfertTile({required this.oferta, super.key});

  final Oferta oferta;

  String get _precio =>
      '${oferta.precio.toStringAsFixed(2).replaceAll('.', ',')} € por persona';

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: CircleAvatar(child: Text('${oferta.fecha.day}')),
      title: Text('${oferta.fecha.day}/${oferta.fecha.month}/${oferta.fecha.year}'),
      subtitle: Text(_precio),
      trailing: const Icon(Icons.chevron_right),
      // Retorno de la oferta completa (Fecha, Origen, Destino y Precio).
      onTap: () => context.pop(oferta),
    );
  }
}
