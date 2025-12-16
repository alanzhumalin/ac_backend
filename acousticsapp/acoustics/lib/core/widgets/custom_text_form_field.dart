import 'package:flutter/material.dart';

class CustomTextFormField extends StatelessWidget {
  const CustomTextFormField(
      {super.key,
      required this.controller,
      required this.title,
      required this.validator});

  final TextEditingController controller;
  final String title;
  final String? Function(String?)? validator;
  @override
  Widget build(BuildContext context) {
    return TextFormField(
        controller: controller,
        cursorErrorColor: Colors.blue,
        cursorColor: Colors.blue,
        style: TextStyle(color: Colors.white),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 14, horizontal: 18),
          hintText: title,
        ),
        validator: validator);
  }
}
