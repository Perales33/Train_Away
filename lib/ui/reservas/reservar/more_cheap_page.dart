import 'package:flutter/material.dart';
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
    
    return Scaffold(
      body: Column(
        children: [
          Center(
            child: Text('Buscador de tickets'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              vm.loading 
                ? 'Buscando.. Ofertas recibidas ${vm.recive}' 
                : 'Búsqueda finalizada. Ofertas recibidas ${vm.recive}'
            ),
          ),

          if(vm.error != null) ...[
            Text(vm.error!),
            FilledButton(
              onPressed: () => vm.buscar(
                origen: args.origen,
                destino: args.destino,
                mes: args.mes
              ), 
              child: const Text('Reintentar')
            )
          ]
          else if (vm.loading && vm.ranking.isEmpty)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              )
            )
          else if(vm.finalized && vm.ranking.isEmpty)
            const Text('No hay ofertas para este trayecto y mes.')
          else
            Expanded(
              child: ListView.builder(
                itemCount: vm.ranking.length,
                itemBuilder: (context, index) {
                  final oferta = vm.ranking[index];
                  return OfertTile(oferta: oferta);
                },
              )
            )
        ],
      ),
    );
  }
}