import 'package:material_ui/material_ui.dart';

class ValueBox extends StatelessWidget
{
  const ValueBox ({
    required this.colors,
    required this.value,
    super.key
  });

  final ColorScheme colors;
  final String value;

  // Presenta una etiqueta junto al valor correspondiente.
  @override
  Widget build(BuildContext context)
  {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: colors.onSurface,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}