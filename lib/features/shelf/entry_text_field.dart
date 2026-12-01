import 'package:flutter/material.dart';

String? validatePages(String? value) {
  final pages = int.tryParse(value?.trim() ?? '');
  return pages == null || pages < 0
      ? 'Enter a non-negative whole number'
      : null;
}

class EntryTextField extends StatelessWidget {
  const EntryTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.enabled,
    this.number = false,
    this.last = false,
    this.validator,
  });
  final TextEditingController controller;
  final String label;
  final bool enabled, number, last;
  final FormFieldValidator<String>? validator;
  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    enabled: enabled,
    validator: validator,
    decoration: InputDecoration(labelText: label),
    keyboardType: number ? TextInputType.number : TextInputType.text,
    textInputAction: last ? TextInputAction.done : TextInputAction.next,
    onTapOutside: (_) => FocusScope.of(context).unfocus(),
  );
}
