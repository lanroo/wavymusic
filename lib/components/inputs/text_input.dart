import 'package:flutter/material.dart';

class AppTextInput extends StatelessWidget {
  final String hint;
  final TextEditingController? controller;

  const AppTextInput({super.key, required this.hint, this.controller});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(),
      ),
    );
  }
} 