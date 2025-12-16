import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

final brightTheme = ThemeData(
  fontFamily: GoogleFonts.montserrat().fontFamily,
  highlightColor: Colors.transparent,
  splashColor: Colors.transparent,
  inputDecorationTheme: InputDecorationTheme(
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(9)),
  ),
  colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.light,
      seedColor: Color.fromARGB(255, 28, 118, 220)),
);

final darkTheme = ThemeData(
  radioTheme: RadioThemeData(fillColor: WidgetStatePropertyAll(Colors.blue)),
  floatingActionButtonTheme:
      FloatingActionButtonThemeData(backgroundColor: Colors.blue),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color.fromARGB(255, 0, 0, 0),
    surfaceTintColor: Color.fromARGB(255, 0, 0, 0),
  ),
  bottomNavigationBarTheme: BottomNavigationBarThemeData(
      type: BottomNavigationBarType.fixed,
      unselectedItemColor: const Color.fromARGB(255, 168, 168, 168),
      unselectedLabelStyle: TextStyle(fontSize: 13),
      selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
      selectedItemColor: Colors.blue,
      backgroundColor: const Color.fromARGB(255, 0, 0, 0)),
  textTheme: TextTheme(
      titleLarge:
          TextStyle().copyWith(fontWeight: FontWeight.bold, letterSpacing: 2),
      titleMedium: TextStyle()
          .copyWith(color: Colors.white, fontWeight: FontWeight.bold)),
  fontFamily: GoogleFonts.montserrat().fontFamily,
  highlightColor: Colors.transparent,
  elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
          shape: WidgetStateProperty.all(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))))),
  splashColor: Colors.transparent,
  inputDecorationTheme: InputDecorationTheme(
    focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(width: 1.5, color: Colors.blue),
        borderRadius: BorderRadius.circular(9)),
    errorBorder: OutlineInputBorder(
        borderSide: BorderSide(width: 1.5, color: Colors.blue),
        borderRadius: BorderRadius.circular(9)),
    hintStyle: TextStyle(color: const Color.fromARGB(255, 188, 188, 188)),
    focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(9),
        borderSide: BorderSide(width: 1.5, color: Colors.blue)),
    enabledBorder: OutlineInputBorder(
        borderSide: BorderSide(width: 1.5, color: Colors.blue),
        borderRadius: BorderRadius.circular(9)),
  ),
  colorScheme: ColorScheme.fromSeed(
      brightness: Brightness.dark, seedColor: Color.fromARGB(255, 4, 52, 196)),
);
