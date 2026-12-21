import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/reservas/reservar/view_models/success_view_model.dart';
import 'package:train_away/ui/shared/widgets/buttons/bottom_button.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';

// Prepara las dependencias de la pantalla de reserva completada.
class SuccessPage extends StatelessWidget {
  const SuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (providerContext) => SuccessViewModel(
        trainRepository: providerContext.read<TrainRepository>()
      ),
      child: const SuccessPageContent(),
    );
  }
}

// Informa del resultado y ofrece volver a reservar o ver las reservas.
class SuccessPageContent extends StatelessWidget {
  const SuccessPageContent({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      size: 30,
                      color: colors.primary,
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'La reserva se ha realizado exitosamente.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 23,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            // Botones de acción que permiten redirigirse a la página de inicio o a la de mis reserva.
            children: [
              Expanded(
                child: AppBottomButton(
                  label: 'Entendido',
                  outlined: true,
                  onPressed: () async {
                    await context.read<SuccessViewModel>().resetForm(
                      reserva: context.read<ReservaViewModel>(), 
                      lastTrain: context.read<LastTrainViewModel>() 
                    );
                    if(context.mounted)
                    {
                      context.go('/reservar');
                    }
                  }
                ), 
              ),
              Expanded(
                child: AppBottomButton(
                  label: 'Mis reservas ',
                  outlined: false,
                  onPressed: () => context.go('/mis-reservas'),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
