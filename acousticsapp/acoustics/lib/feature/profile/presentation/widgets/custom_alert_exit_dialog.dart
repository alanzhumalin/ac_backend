import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

class CustomAlertExitDialog extends StatelessWidget {
  const CustomAlertExitDialog(
      {super.key,
      required this.title,
      required this.content,
      required this.context,
      required this.function});
  final Function() function;
  final String title;
  final String content;
  final BuildContext context;
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color.fromARGB(255, 36, 36, 36),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(
        content,
        style: TextStyle(fontWeight: FontWeight.w400, fontSize: 15),
      ),
      actions: [
        TextButton(
          onPressed: function,
          child: const Text(
            'Да',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ),
        TextButton(
          onPressed: () => context.router.pop(),
          child: const Text(
            'Нет',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ),
      ],
    );
  }
}
