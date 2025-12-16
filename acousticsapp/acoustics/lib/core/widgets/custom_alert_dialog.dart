import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

class CustomAlertDialog extends StatelessWidget {
  const CustomAlertDialog(
      {super.key,
      required this.contextOf,
      required this.message,
      required this.title});
  final BuildContext contextOf;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color.fromARGB(255, 36, 36, 36),
      title: Text(
        title,
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: Text(
        message,
        style: TextStyle(fontWeight: FontWeight.w400, fontSize: 15),
      ),
      actions: [
        TextButton(
          onPressed: () => context.router.pop(),
          child: const Text(
            'ОК',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
          ),
        ),
      ],
    );
  }
}
