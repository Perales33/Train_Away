import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'package:train_away/ui/reservas/reservar/pages/confirmation_dialog.dart';
import 'package:train_away/ui/reservas/reservar/view_models/reservation_confirmed_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/reservas/view_models/mis_reservas_view_model.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/shared/widgets/buttons/bottom_button.dart';
import 'package:train_away/ui/shared/widgets/confirmation/info_tile.dart';
import 'package:train_away/ui/shared/widgets/confirmation/value_box.dart';

// Proporciona el estado necesario para confirmar y guardar una reserva.
class ReservationConfirmedPage extends StatelessWidget {
  const ReservationConfirmedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ConfirmacionReservaViewModel(),
      child: const ReservationConfirmedContent(),
    );
  }
}

// Muestra el resumen y gestiona la confirmación final de la reserva.
class ReservationConfirmedContent extends StatelessWidget {
  const ReservationConfirmedContent({super.key});

  // Pide confirmación, guarda la reserva y abre la pantalla de éxito.
  Future<void> _confirmReserva(BuildContext context) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => const ConfirmationDialog(),
    );
    if (!context.mounted) return;

    // Si se cierra el diálogo sin elegir, permanecemos en el resumen.
    if (confirmar == null) return;
    if (!confirmar) {
      context.go('/reservar');
      return;
    }
    
    try {
      final reserva = context.read<ReservaViewModel>().crearReserva();

      final guardada = await context.read<ConfirmacionReservaViewModel>().confirmar(
        reserva: reserva,
        misReservas: context.read<MisReservasViewModel>(),
        lastTrain: context.read<LastTrainViewModel>(),
      );
      if (!context.mounted) return;
      if (guardada) {
        context.go('/reserva-confirmada');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo guardar la reserva')),
        );
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar la reserva')),
      );
    }
  }

  // Devuelve la fecha con día y mes de dos cifras.
  String _formatDate(DateTime value) =>
      '${value.day.toString().padLeft(2, '0')} / '
      '${value.month.toString().padLeft(2, '0')} / ${value.year}';

  // Widget de la pantalla
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final reserva = context.watch<ReservaViewModel>();
    final confirmacion = context.watch<ConfirmacionReservaViewModel>();

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Container(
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
                          'Resumen de la reserva',
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      InfoTile(label: 'Origen', value: reserva.origen),
                      InfoTile(label: 'Destino', value: reserva.destino),
                      Row(
                        children: [
                          Expanded(
                            child: InfoTile(
                              label: 'Fecha',
                              value: reserva.fecha == null
                                  ? 'Sin seleccionar'
                                  : _formatDate(reserva.fecha!),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InfoTile(
                              label: 'Hora',
                              value: reserva.hora ?? 'Sin seleccionar',
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: InfoTile(
                              label: 'Pasajeros',
                              value: '${reserva.pasajeros}',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: InfoTile(
                              label: 'Categoría',
                              value: reserva.categoria,
                            ),
                          ),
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
                          value: '${reserva.precio!.toStringAsFixed(2).replaceAll('.', ',')} €',
                        )
                    ],
                  ),
                ),
              ),
            ),
          ),
          AppBottomButton(
            label: confirmacion.guardando ? 'Guardando...' : 'Confirmar',
            onPressed: confirmacion.guardando ? null : () => _confirmReserva(context),
          ),
        ],
      ),
    );
  }
}
