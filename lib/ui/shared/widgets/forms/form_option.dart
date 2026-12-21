import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:train_away/ui/reservas/view_models/reserva_view_model.dart';

class FormOption extends StatelessWidget {
  const FormOption({
    required this.label,
    required this.selected,
    super.key,
  });

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    void actualizar(bool value) {
      context.read<ReservaViewModel>().setOpcion(label, value);
    }

    return InkWell(
      onTap: () => actualizar(!selected),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(
              width: 30,
              height: 34,
              child: Checkbox(
                value: selected,
                onChanged: (value) => actualizar(value ?? false),
                activeColor: colors.primary,
                checkColor: colors.onPrimary,
                side: BorderSide(color: colors.outline, width: 2.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: colors.onSurface,
                fontWeight: FontWeight.w600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
