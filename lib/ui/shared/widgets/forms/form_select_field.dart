import 'package:material_ui/material_ui.dart';
import 'package:train_away/ui/shared/widgets/forms/form_field_label.dart';

class FormSelectField extends StatelessWidget {
  const FormSelectField({
    required this.label,
    required this.child,
    super.key,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FormFieldLabel(label),
        child,
      ],
    );
  }
}
