import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:train_away/domain/models/reserva.dart';
import 'package:train_away/ui/shared/widgets/buttons/bottom_button.dart';
import 'package:train_away/ui/shared/widgets/confirmation/info_tile.dart';
import 'package:train_away/ui/shared/widgets/confirmation/value_box.dart';

class DetalleReserva extends StatelessWidget {
  final Reserva reserva;
  const DetalleReserva({super.key, required this.reserva});

  String _formatDateDetail(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.outline),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Text(
                      'Detalle de la reserva',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      'Reserva #${reserva.id ?? '-'}',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  InfoTile(label: 'Origen', value: reserva.origen),
                  InfoTile(label: 'Destino', value: reserva.destino),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(label: 'Fecha', value: _formatDateDetail(reserva.fecha)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: InfoTile(label: 'Hora', value: reserva.hora)),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: InfoTile(label: 'Pasajeros', value: '${reserva.pasajeros}'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: InfoTile(label: 'Categoría', value: reserva.categoria)),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Text(
                    'Opciones de viaje',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),

                  if (reserva.opciones.isEmpty)
                    ValueBox(colors: colors, value: 'Sin opciones seleccionadas')
                  else
                    ...reserva.opciones.entries.map(
                      (entry) => ValueBox(
                        colors: colors,
                        value: entry.key,
                        isSelected: entry.value,
                      ),
                    ),
                  if(reserva.precio != null)
                        InfoTile(
                          label: 'Precio por persona',
                          value:
                              '${reserva.precio!.toStringAsFixed(2).replaceAll('.', ',')} €',
                        )
                ],
              ),
            ),
          ),
        ),

        AppBottomButton(
          label: 'Volver',
          outlined: true,
          onPressed: () => context.pop(),
        ),
      ],
    );
  }
}
