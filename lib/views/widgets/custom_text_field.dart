import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// A labelled text field.
///
/// Fill, border, corner, padding, hint and error styling all come from
/// `inputDecorationTheme` in app_theme.dart. This widget only adds the label
/// above the field and the show/hide password toggle.
class CustomTextField extends StatefulWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final IconData prefixIcon;
  final bool isPassword;
  final bool enabled;
  final void Function(String)? onChanged;
  final void Function(String)? onSubmitted;
  final FocusNode? focusNode;
  final bool isCompact;

  const CustomTextField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.next,
    required this.prefixIcon,
    this.isPassword = false,
    this.enabled = true,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
    this.isCompact = false,
  });

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.label, style: context.label),
        SizedBox(height: widget.isCompact ? 2 : 6),
        TextFormField(
          controller: widget.controller,
          focusNode: widget.focusNode,
          validator: widget.validator,
          obscureText: widget.isPassword ? _obscureText : false,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          enabled: widget.enabled,
          onChanged: widget.onChanged,
          onFieldSubmitted: widget.onSubmitted,
          style: context.body,
          decoration: InputDecoration(
            hintText: widget.hint,
            isDense: true,
            contentPadding: widget.isCompact
                ? const EdgeInsets.symmetric(horizontal: 10, vertical: 8)
                : null,
            prefixIconConstraints: widget.isCompact
                ? const BoxConstraints(minWidth: 36, minHeight: 36)
                : const BoxConstraints(minWidth: 40, minHeight: 42),
            suffixIconConstraints: widget.isCompact
                ? const BoxConstraints(minWidth: 36, minHeight: 36)
                : const BoxConstraints(minWidth: 40, minHeight: 42),
            // The leading icon keeps the brand blue. It was the one piece of
            // colour on every form field, and letting it fall back to the
            // grey iconTheme made login and sign-up look unbranded.
            prefixIcon: Icon(
              widget.prefixIcon,
              size: 18,
              color: context.colors.primary,
            ),
            suffixIcon: widget.isPassword
                ? IconButton(
                    icon: Icon(
                      _obscureText
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscureText = !_obscureText;
                      });
                    },
                    tooltip: _obscureText ? 'Show password' : 'Hide password',
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
