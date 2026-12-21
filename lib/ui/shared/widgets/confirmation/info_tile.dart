import 'package:material_ui/material_ui.dart';
import 'package:train_away/ui/shared/widgets/confirmation/value_box.dart';

class InfoTile extends StatelessWidget
{
  const InfoTile ({
    required this.label,
    required this.value,
    super.key
  });

  final String label;
  final String value;

  // Presenta una etiqueta junto al valor correspondiente.
  @override
  Widget build(BuildContext context)
  {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          ValueBox(colors: colors, value: value),
        ],
      ),
    );
  }
}
