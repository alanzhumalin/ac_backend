import 'package:flutter/material.dart';

class CustomTextFieldMain extends StatelessWidget {
  const CustomTextFieldMain({super.key, required this.function});
  final Function() function;
  @override
  Widget build(BuildContext context) {
    return TextField(
      readOnly: true,
      onTap: function,
      cursorColor: Colors.blue,
      decoration: InputDecoration(
        fillColor: Colors.black,
        filled: true,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(14),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(14),
        ),
        contentPadding: EdgeInsets.only(left: 20),
        suffixIcon: Icon(Icons.search),
        hintText: "Electro Voice TX1152",
      ),
    );
  }
}
