import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

/// Password input with a "Show" / "Hide" link.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? hint;
  final String? Function(String?) validator;
  final VoidCallback onSubmitted;
  final double marginTop;
  const PasswordField({
    super.key,
    required this.controller,
    this.label = 'Password',
    this.hint,
    required this.validator,
    required this.onSubmitted,
    this.marginTop = 17,
  });

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return LabeledField(
      widget.label,
      marginTop: widget.marginTop,
      child: TextFormField(
        key: const Key('password'),
        controller: widget.controller,
        obscureText: !_visible,
        onFieldSubmitted: (_) => widget.onSubmitted(),
        style: inter(14.5, spacing: _visible ? 0 : 3),
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: inter(14.5, color: AppColors.faint),
          suffixIconConstraints: const BoxConstraints(),
          suffixIcon: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: TextLink(
              _visible ? 'Hide' : 'Show',
              onTap: () => setState(() => _visible = !_visible),
            ),
          ),
        ),
        validator: widget.validator,
      ),
    );
  }
}
