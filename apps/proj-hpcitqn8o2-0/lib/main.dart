import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';

import 'app.dart';
import 'state/app_settings.dart';
import 'state/counter_store.dart';

void main() {
  final isArabicSystem = PlatformDispatcher.instance.locale.languageCode == 'ar';
  final store = CounterStore.seeded(
    arabic: isArabicSystem,
    now: DateTime.now(),
  );
  runApp(DayCounterApp(store: store, settings: AppSettings()));
}
