DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

String dateKey(DateTime value) => '${value.year}-${value.month}-${value.day}';
