import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/data/repositories/ofertas/oferts_repository.dart';
import 'package:train_away/domain/models/busqueda_ofertas_args.dart';
import 'package:train_away/ui/reservas/reservar/view_models/more_cheap_view_model.dart';
import 'package:train_away/ui/shared/widgets/oferts/ofert_tile.dart';

class MoreCheapPage extends StatelessWidget
{
  const MoreCheapPage({ required this.args, super.key});

  final BusquedaOfertasArgs args;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MoreCheapViewModel(
          context.read<OfertsRepository>(),
      )..buscar(
          origen: args.origen, 
          destino: args.destino, 
          mes: args.mes
        ),
      child: _MoreCheapContent(args: args),
    );
  }
}

class _MoreCheapContent extends StatelessWidget {
  const _MoreCheapContent({ required this.args});

  final BusquedaOfertasArgs args;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MoreCheapViewModel>();
    final colors = Theme.of(context).colorScheme;

    final String cabecera;
    if (vm.error != null) {
      cabecera = 'No se pudieron cargar las ofertas';
    } else if (vm.loading) {
      cabecera = 'Buscando ofertas... Recibidas ${vm.received}';
    } else {
      cabecera = 'Búsqueda finalizada. Ofertas recibidas ${vm.received}';
    }

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              cabecera,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          if (vm.error != null)
            Expanded(
              child: _Estado(
                icono: Icons.wifi_off,
                mensaje: vm.error!,
                accion: FilledButton(
                  onPressed: vm.loading
                      ? null
                      : () => vm.buscar(
                            origen: args.origen,
                            destino: args.destino,
                            mes: args.mes,
                          ),
                  child: const Text('Reintentar'),
                ),
              ),
            )
          else if (vm.loading && vm.ranking.isEmpty)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (vm.finalized && vm.ranking.isEmpty)
            const Expanded(
              child: _Estado(
                icono: Icons.search_off,
                mensaje: 'No hay ofertas para este trayecto y mes.',
              ),
            )
          else
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: vm.ranking.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final oferta = vm.ranking[index];
                  return OfertTile(oferta: oferta);
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _Estado extends StatelessWidget {
  const _Estado({required this.icono, required this.mensaje, this.accion});

  final IconData icono;
  final String mensaje;
  final Widget? accion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icono, size: 44),
            const SizedBox(height: 12),
            Text(mensaje, textAlign: TextAlign.center),
            if (accion != null) ...[
              const SizedBox(height: 16),
              accion!,
            ],
          ],
        ),
      ),
    );
  }
}