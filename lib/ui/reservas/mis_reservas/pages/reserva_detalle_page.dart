import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:train_away/data/repositories/reservas/reservation_local_repository.dart';
import 'package:train_away/ui/reservas/mis_reservas/view_models/reserva_detalle_view_model.dart';
import 'package:train_away/ui/reservas/mis_reservas/widgets/detalle_reserva.dart';
import 'package:train_away/ui/reservas/mis_reservas/widgets/mensaje_detalle.dart';

class ReservaDetallePage extends StatelessWidget {
  const ReservaDetallePage({
    required this.id,
    super.key,
  });

  final int? id;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ReservaDetalleViewModel(
        repository: ReservationLocalRepository.instance,
      )..cargar(id),
      child: const _ReservaDetalleContenido(),
    );
  }
}

class _ReservaDetalleContenido extends StatelessWidget {
  const _ReservaDetalleContenido();

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ReservaDetalleViewModel>();

    if (viewModel.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.error != null) {
      return MensajeDetalle(mensaje: viewModel.error!);
    }

    final reserva = viewModel.reserva;
    if (reserva == null) {
      return const MensajeDetalle(
        mensaje: 'No se encontró la reserva solicitada.',
      );
    }

    return DetalleReserva(reserva: reserva);
  }
}