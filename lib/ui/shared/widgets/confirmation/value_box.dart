import 'package:material_ui/material_ui.dart';

class ValueBox extends StatelessWidget {
  const ValueBox({
    required this.colors,
    required this.value,
    this.isSelected,
    super.key,
  });

  final ColorScheme colors;
  final String value;
  final bool? isSelected;

  @override
  Widget build(BuildContext context) {
    final selected = isSelected;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      margin: const EdgeInsets.only(bottom: 7),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: selected == null
          ? Text(
              value,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            )
          : Row(
              children: [
                Icon(
                  selected ? Icons.check : Icons.close,
                  color: colors.onSurface,
                ),
                const SizedBox(width: 8),
                Text(
                  value,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    );
  }
}
