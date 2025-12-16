import 'package:flutter/material.dart';

class CustomTextFieldSearch extends StatelessWidget {
  const CustomTextFieldSearch(
      {super.key, required this.focusNode, required this.searchController});
  final FocusNode focusNode;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context) {
    return TextField(
      focusNode: focusNode,
      cursorColor: Colors.blue,
      controller: searchController,
      decoration: InputDecoration(
        fillColor: Colors.black,
        filled: true,
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
          borderRadius: BorderRadius.circular(14),
        ),
        contentPadding: EdgeInsets.only(left: 20),
        suffixIcon: focusNode.hasFocus
            ? IconButton(
                icon: Icon(Icons.close),
                onPressed: () {
                  searchController.clear();
                  focusNode.unfocus();
                },
              )
            : Icon(Icons.search),
        hintText: "Electro Voice TX1152",
      ),
    );
  }
}
