import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:train_away/data/repositories/reservas/reservation_repository.dart';
import 'package:train_away/ui/reservas/mis_reservas/view_models/reserva_detalle_view_model.dart';
import 'package:train_away/ui/reservas/mis_reservas/widgets/detalle_reserva.dart';
import 'package:train_away/ui/reservas/mis_reservas/widgets/mensaje_detalle.dart';

// Carga y presenta los datos de una reserva seleccionada.
class ReservaDetallePage extends StatelessWidget {
  const ReservaDetallePage({
    required this.id,
    super.key,
  });

  final int? id;

  // ChangeNotifierProvider propio de la pantalla 'ReservaDetalle'
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (providerContext) => ReservaDetalleViewModel(
        repository: providerContext.read<ReservationRepository>(),
      )..cargar(id),
      child: const _ReservaDetalleContenido(),
    );
  }
}

// Contenido del Widget construyendo el contenido de la pantalla
class _ReservaDetalleContenido extends StatelessWidget {
  const _ReservaDetalleContenido();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ReservaDetalleViewModel>();

    // Comprobar estados de la reserva

    // Cargando datos
    if (viewModel.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    // Error de carga
    if (viewModel.error != null) {
      return MensajeDetalle(mensaje: viewModel.error!);
    }

    // Comprobación que la reserva exista
    final reserva = viewModel.reserva;
    if (reserva == null) {
      return const MensajeDetalle(
        mensaje: 'No se encontró la reserva solicitada.',
      );
    }

    // Retorna la reserva en caso de que exista en la pantalla de DetallesReserva
    return DetalleReserva(reserva: reserva);
  }
}
