import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:train_away/data/repositories/trenes/train_repository.dart';
import 'package:train_away/ui/reservas/reservar/widgets/hour_selection.dart';
import 'package:train_away/ui/reservas/reservar/view_models/date_time_view_model.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';
import 'package:train_away/ui/shared/widgets/buttons/bottom_button.dart';

class DateTimePage extends StatelessWidget {
  const DateTimePage({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (providerContext) => DateTimeViewModel(trainRepository: providerContext.read<TrainRepository>())..loadSchedules(),
      child: const DateTimePageContent(),
    );
  }
}

class DateTimePageContent extends StatelessWidget {
  const DateTimePageContent({super.key});

  static final DateTime _now = DateTime.now();
  static final DateTime _firstDay = DateTime(_now.year, _now.month, 1);
  static final DateTime _lastDay = DateTime(_now.year, _now.month + 1, 0);

  void _confirmSelection(BuildContext context, ReservaViewModel reserva) {
    if (reserva.fecha == null || reserva.hora == null) return;
    context.push('/reservar/confirmacion');
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dateTime = context.watch<DateTimeViewModel>();
    final reserva = context.watch<ReservaViewModel>();

    final selectedDate = reserva.fecha;
    final selectedHour = reserva.hora;
    final reserveButtonActive = selectedDate != null && selectedHour != null;

    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Text(
                    'Fecha de salida',
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 35,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Center(
                    child: SizedBox(
                      width: 800,
                      child: Divider(
                        thickness: 2,
                        color: Colors.black.withAlpha(120),
                        indent: 50,
                        endIndent: 50,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Container(
                      width: 700,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: colors.onSurface,
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(40),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Localizations.override(
                          context: context,
                          locale: const Locale('es', 'ES'),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: SfDateRangePicker(
                              initialSelectedDate: selectedDate,
                              selectionMode:
                                  DateRangePickerSelectionMode.single,
                              selectionColor: colors.inversePrimary,
                              todayHighlightColor: colors.inversePrimary,
                              monthCellStyle: DateRangePickerMonthCellStyle(
                                todayTextStyle: TextStyle(
                                  color: colors.inversePrimary,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              onSelectionChanged: (args) {
                                if (args.value is DateTime) {
                                  reserva.setFecha(args.value as DateTime);
                                  reserva.setHora(dateTime.defaultHour);
                                }
                              },
                              monthViewSettings:
                                  const DateRangePickerMonthViewSettings(
                                showTrailingAndLeadingDates: false,
                                firstDayOfWeek: DateTime.monday,
                              ),
                              backgroundColor: colors.surface,
                              headerHeight: 60,
                              headerStyle: DateRangePickerHeaderStyle(
                                textAlign: TextAlign.center,
                                textStyle: TextStyle(
                                  color: colors.onSurface,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                ),
                                backgroundColor: colors.surface,
                              ),
                              minDate: _firstDay,
                              maxDate: _lastDay,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Horas disponibles para la fecha seleccionada',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: colors.inverseSurface,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 100,
                      vertical: 4,
                    ),
                    child: selectedDate == null
                      ? const Text('Seleccione una fecha')
                      : dateTime.loading
                          ? const CircularProgressIndicator()
                          : dateTime.error != null
                              ? Text(dateTime.error!)
                              : dateTime.schedules.isEmpty
                                  ? const Text('No hay horarios disponibles')
                                  : HourSelection(
                                      hours: dateTime.schedules
                                          .map((schedule) => schedule.time)
                                          .toList(),
                                      selectedHour: selectedHour,
                                      onChanged: reserva.setHora,
                                    ),
                  ),
                ],
              ),
            ),
          ),
          AppBottomButton(
            label: 'Reservar',
            outlined: !reserveButtonActive,
            onPressed: () => _confirmSelection(context, reserva),
          ),
        ],
      ),
    );
  }
}