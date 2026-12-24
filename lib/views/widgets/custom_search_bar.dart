import 'package:flutter/material.dart';
import '../../core/theme/app_tokens.dart';

/// A search field.
///
/// Fill, border, corner and padding come from `inputDecorationTheme` in
/// app_theme.dart; this widget only adds the magnifier and the clear button.
class CustomSearchBar extends StatefulWidget {
  final String hintText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onClear;

  const CustomSearchBar({
    super.key,
    required this.hintText,
    required this.onChanged,
    this.onClear,
  });

  @override
  State<CustomSearchBar> createState() => _CustomSearchBarState();
}

class _CustomSearchBarState extends State<CustomSearchBar> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    // The clear button appears and disappears with the text, so this widget
    // has to rebuild when the text changes. Without this listener the button
    // only showed up when the parent screen happened to rebuild for some
    // other reason.
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      onChanged: widget.onChanged,
      style: context.label,
      decoration: InputDecoration(
        hintText: widget.hintText,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        prefixIcon: const Icon(Icons.search_rounded, size: 20),
        suffixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        suffixIcon: _controller.text.isNotEmpty
            ? IconButton(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.clear_rounded, size: 18),
                onPressed: () {
                  _controller.clear();
                  widget.onChanged('');
                  if (widget.onClear != null) widget.onClear!();
                },
              )
            : null,
      ),
    );
  }
}
