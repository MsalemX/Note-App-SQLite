import 'package:flutter/material.dart';

class customTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isMultiline;

  const customTextField({
    super.key,
    required this.controller,
    required this.hintText,
    this.isMultiline = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: isMultiline ? TextInputType.multiline : TextInputType.text,
      maxLines: isMultiline ? null : 1,
      decoration: InputDecoration(
        hintText: hintText,
        // Use theme's InputDecorationTheme for style (filled, padding, border)
      ),
    );
  }
}
