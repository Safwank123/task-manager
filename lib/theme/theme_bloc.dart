import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';

enum ThemeState { light, dark, system }

class ThemeBloc extends Cubit<ThemeState> {
  ThemeBloc() : super(ThemeState.system);

  void setTheme(ThemeState theme) => emit(theme);

  ThemeMode get themeMode {
    switch (state) {
      case ThemeState.light:
        return ThemeMode.light;
      case ThemeState.dark:
        return ThemeMode.dark;
      case ThemeState.system:
        return ThemeMode.system;
    }
  }
}
