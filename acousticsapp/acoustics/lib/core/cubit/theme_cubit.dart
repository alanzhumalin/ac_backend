import 'package:acoustics/core/theme/custom_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ThemeCubit extends Cubit<ThemeMode> {
  ThemeCubit() : super(ThemeMode.system);

  ThemeData get themeData => state == ThemeMode.dark ? darkTheme : brightTheme;
}
