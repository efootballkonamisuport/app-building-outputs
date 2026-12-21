import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Small preferences model for appearance and feedback.
class AppSettings extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _haptics = true;

  ThemeMode get themeMode => _themeMode;
  bool get haptics => _haptics;

  set themeMode(ThemeMode value) {
    if (_themeMode == value) return;
    _themeMode = value;
    notifyListeners();
  }

  set haptics(bool value) {
    if (_haptics == value) return;
    _haptics = value;
    notifyListeners();
  }

  void tapFeedback() {
    if (_haptics) HapticFeedback.selectionClick();
  }

  void successFeedback() {
    if (_haptics) HapticFeedback.mediumImpact();
  }
}
