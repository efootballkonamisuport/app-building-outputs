import 'dart:async';

import 'package:flutter/material.dart';
import 'app.dart';
import 'state/habit_store.dart';

void main() {
  final HabitStore store = HabitStore();
  unawaited(store.load());
  runApp(HabitApp(store: store));
}
