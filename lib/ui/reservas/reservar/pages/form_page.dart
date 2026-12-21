import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:train_away/ui/reservas/reservar/view_models/form_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/reservas/view_models/last_train_view_model.dart';
import 'package:train_away/ui/shared/widgets/buttons/bottom_button.dart';
import 'package:train_away/ui/shared/widgets/forms/form_dropdown.dart';
import 'package:train_away/ui/shared/widgets/forms/form_field_label.dart';
import 'package:train_away/ui/shared/widgets/forms/form_option.dart';
import 'package:train_away/ui/shared/widgets/forms/form_select_field.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';

// Proporciona el ViewModel que necesita el formulario de reserva.
class FormPage extends StatelessWidget
{
  const FormPage({ super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (providerContext) => FormViewModel(
        trainRepository: providerContext.read<TrainRepository>()
      ),
      child: const FormPageContent(),
    );
  }
}

// Formulario para elegir trayecto, pasajeros, categoría y opciones.
class FormPageContent extends StatefulWidget {
  const FormPageContent({super.key});

  // Estado de la pantalla
  @override
  State<FormPageContent> createState() => _FormPageContentState();
}
class _FormPageContentState extends State<FormPageContent> {
  
  // Estado inicial del formulario y 
  // esperar a que se carguen todos los datos para poder construir la pantalla
  @override
  void initState() {
    super.initState();

    // Carga el catálogo cuando el árbol ya tiene disponibles sus providers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FormViewModel>().loadData(
        reserva: context.read<ReservaViewModel>(),
        lastTrain: context.read<LastTrainViewModel>(),
      );
    });
  }

  // Construye los campos de trayecto, pasajeros, clase y opciones adicionales.
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final form = context.watch<FormViewModel>();
    final reserva = context.watch<ReservaViewModel>();
    
    // Espera a que se carguen los datos
    if (form.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    // En caso de error, devuelve un botón para reintentar
    if(form.error != null)
    {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: 
          [
            Text(form.error!),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => context.read<FormViewModel>().loadData(
                reserva: context.read<ReservaViewModel>(), 
                lastTrain: context.read<LastTrainViewModel>()
              ), 
              child: const Text('Reintentar'))
          ],
        ),
      );
    }
    // En caso de que estén vacíos los datos, se muestra el mensaje
    if (form.stations.isEmpty || form.categories.isEmpty) {
      return const Center(child: Text('No hay datos disponibles'));
    }

    final stationNames = form.stations.map((station) => station.name).toList();
    final categoryNames = form.categories.map((category) => category.name).toList();

    final origen = stationNames.contains(reserva.origen) ? reserva.origen : stationNames.first;
    final destino = stationNames.contains(reserva.destino) && reserva.destino != origen ? reserva.destino : stationNames.firstWhere((name) => name != origen);
    final categoria = categoryNames.contains(reserva.categoria) ? reserva.categoria : categoryNames.first;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: Text(
              'Formulario de Reserva',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 26,
                fontWeight: FontWeight.bold 
              )
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const FormFieldLabel('Origen'),
                  FormDropdown<String>(
                    // Con value definimos el valor por defecto que se cargará tanto para el Origen, el Destino, la Categoría y el número de pasajeros, aunque cada uno en su elemento, 
                    // y con values definimos los valores que emplearán los dropdowns. En este caso, como solo hace falta leer una vez el valor, no se emplea un watch, 
                    // sino un read, ya que no necesitamos que se reconstruya el widget cada vez que cambie el valor.
                    value: origen,
                    values: stationNames.where((name) => name != destino).toList(),
                    onChanged: (value) {
                      if (value != null) context.read<ReservaViewModel>().setOrigen(value);
                    },
                  ),
                  const SizedBox(height: 12),
                  const FormFieldLabel('Destino'),
                  FormDropdown<String>(
                    value: destino,
                    values: stationNames.where((name) => name != origen).toList(),
                    onChanged: (value) {
                      if (value != null) context.read<ReservaViewModel>().setDestino(value);
                    },
                  ),
                  const SizedBox(height: 42),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: FormSelectField(
                          label: 'Pasajeros',
                          child: FormDropdown<int>(
                            value: reserva.pasajeros,
                            values: List.generate(8, (index) => index + 1),
                            onChanged: (value) {
                              if (value != null) context.read<ReservaViewModel>().setPasajeros(value);
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 28),
                      Expanded(
                        child: FormSelectField(
                          label: 'Categoría',
                          child: FormDropdown<String>(
                            value: categoria,
                            values: categoryNames,
                            onChanged: (value) {
                              if (value != null) context.read<ReservaViewModel>().setCategorias(value);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 42),
                  const FormFieldLabel('Opciones de viaje'),
                  const SizedBox(height: 8),
                  // Mediante el operador de propagación '...' insertamos todos los elementos dentro del mapa de opciones extras
                  ...form.options.map(
                    (option) => FormOption(
                      label: option.name,
                      selected: reserva.opciones[option.name] ?? false,
                    ),
                  ),
                ],
              )
            ),
          ),
          AppBottomButton(
            label: 'Reservar',
            onPressed: () => context.push('/reservar/fecha')
          )
        ],
      ),
    );
  }
}
