import 'package:flutter/material.dart';

class CustomCartButton extends StatelessWidget {
  const CustomCartButton(
      {super.key,
      required this.function,
      required this.title,
      required this.color});

  final Function()? function;
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: function,
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
          if (states.contains(WidgetState.disabled)) {
            return const Color.fromARGB(255, 120, 120, 120);
          }
          return color;
        }),
        textStyle: WidgetStateProperty.all<TextStyle>(
          const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 15,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
