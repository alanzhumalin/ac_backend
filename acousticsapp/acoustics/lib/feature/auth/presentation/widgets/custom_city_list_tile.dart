import 'package:flutter/material.dart';

class CustomCityListTile extends StatelessWidget {
  const CustomCityListTile(
      {super.key, required this.title, required this.function});
  final String title;
  final Function() function;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.all(0),
          onTap: function,
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Divider(
          height: 0,
        ),
      ],
    );
  }
}
