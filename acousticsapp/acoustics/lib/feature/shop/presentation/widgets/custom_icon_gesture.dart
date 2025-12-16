import 'package:flutter/material.dart';

class CustomIconGesture extends StatelessWidget {
  const CustomIconGesture(
      {super.key, required this.function, required this.icon});

  final Function() function;
  final Icon icon;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: function,
      child: icon,
    );
  }
}
