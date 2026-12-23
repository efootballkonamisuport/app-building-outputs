import 'package:flutter/widgets.dart';

enum AppLanguage { system, arabic, english }

class L10n {
  const L10n(this.isArabic);

  final bool isArabic;

  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ar'),
  ];

  static L10n of(BuildContext context) {
    return L10n(Localizations.localeOf(context).languageCode == 'ar');
  }

  String _t(String en, String ar) => isArabic ? ar : en;

  String get appTitle => _t('Day Counter', 'عداد الأيام');

  String get navAll => _t('All', 'الكل');
  String get navPeople => _t('People', 'الأشخاص');
  String get navEvents => _t('Events', 'الأحداث');

  String get language => _t('Language', 'اللغة');
  String get chooseLanguage => _t('Choose language', 'اختر اللغة');
  String get languageSystemHint =>
      _t('Follow your device language', 'اتبع لغة جهازك');

  String languageName(AppLanguage language) {
    return switch (language) {
      AppLanguage.system => _t('System default', 'لغة النظام'),
      AppLanguage.arabic => 'العربية',
      AppLanguage.english => 'English',
    };
  }

  String get summaryTitle => _t('Every moment counts', 'كل لحظة تُحسب');

  String countersSummary(int counters, int people, int events) {
    return _t(
      'Counters: $counters  ·  People: $people  ·  Events: $events',
      'العدادات: ${formatNumber(counters)}  ·  الأشخاص: ${formatNumber(people)}  ·  الأحداث: ${formatNumber(events)}',
    );
  }

  String get newCounter => _t('New counter', 'عدّاد جديد');
  String get yourCounters => _t('Your counters', 'عداداتك');
  String get addCounter => _t('Add a counter', 'أضف عدّادًا');
  String get addFirstCounter => _t('Add your first counter', 'أضف أول عدّاد');

  String get emptyAllTitle => _t('No counters yet', 'لا توجد عدادات بعد');
  String get emptyAllBody => _t(
    'Count the days since or until anything that matters to you.',
    'احسب الأيام منذ أو حتى أي شيء يهمك.',
  );
  String get emptyPeopleTitle => _t('No people yet', 'لا يوجد أشخاص بعد');
  String get emptyPeopleBody => _t(
    'Add someone special and keep track of your days together.',
    'أضف شخصًا مميزًا وتابع أيامكم معًا.',
  );
  String get emptyEventsTitle => _t('No events yet', 'لا توجد أحداث بعد');
  String get emptyEventsBody => _t(
    'Add a date you are looking forward to or one you want to remember.',
    'أضف موعدًا تنتظره أو ذكرى تريد الاحتفاظ بها.',
  );

  String get since => _t('Since', 'منذ');
  String get until => _t('Until', 'حتى');
  String get person => _t('Person', 'شخص');
  String get event => _t('Event', 'حدث');

  String get resetToZero => _t('Reset to zero', 'إعادة التعيين إلى صفر');
  String get alreadyAtZero => _t('Already at zero', 'العدّاد عند الصفر');
  String get resetDone => _t('Count reset to zero', 'تمت إعادة التعيين إلى صفر');

  String get undo => _t('Undo', 'تراجع');
  String get moreActions => _t('More actions', 'خيارات أكثر');
  String get edit => _t('Edit', 'تعديل');
  String get delete => _t('Delete', 'حذف');
  String get cancel => _t('Cancel', 'إلغاء');
  String get close => _t('Close', 'إغلاق');
  String get deleted => _t('Counter deleted', 'تم حذف العدّاد');

  String get deleteConfirmTitle =>
      _t('Delete this counter?', 'حذف هذا العدّاد؟');
  String deleteConfirmBody(String title) => _t(
    '“$title” will be removed from your list.',
    'ستتم إزالة «$title» من قائمتك.',
  );

  String get detailsTitle => _t('Counter details', 'تفاصيل العدّاد');
  String get editCounter => _t('Edit counter', 'تعديل العدّاد');
  String get addCounterTitle => _t('Add counter', 'إضافة عدّاد');
  String get saveCounter => _t('Save counter', 'حفظ العدّاد');
  String get saveChanges => _t('Save changes', 'حفظ التعديلات');
  String get counterAdded => _t('Counter added', 'تمت إضافة العدّاد');
  String get counterUpdated => _t('Counter updated', 'تم تحديث العدّاد');

  String get typeLabel => _t('Type', 'النوع');
  String get iconLabel => _t('Icon', 'الأيقونة');
  String get countingLabel => _t('Counting', 'اتجاه العد');
  String get sinceHint =>
      _t('Count up from a past date', 'عدّ تصاعدي من تاريخ سابق');
  String get untilHint =>
      _t('Count down to a coming date', 'عدّ تنازلي حتى تاريخ قادم');

  String get titleLabel => _t('Name or event', 'الاسم أو الحدث');
  String get titleHint =>
      _t('e.g. Sara, Graduation day', 'مثال: سارة، يوم التخرج');
  String get titleRequired =>
      _t('Enter a name or event', 'أدخل اسمًا أو حدثًا');

  String get dateLabel => _t('Date', 'التاريخ');
  String get startDate => _t('Start date', 'تاريخ البداية');
  String get targetDate => _t('Target date', 'التاريخ المستهدف');
  String get pickDate => _t('Choose date', 'اختر التاريخ');

  String get noteLabel => _t('Note (optional)', 'ملاحظة (اختيارية)');
  String get noteHint =>
      _t('A small memory or reminder', 'ذكرى صغيرة أو تذكير');
  String get noteSectionLabel => _t('Note', 'ملاحظة');

  String get colorLabel => _t('Color', 'اللون');
  String get accentOcean => _t('Ocean', 'المحيط');
  String get accentRose => _t('Rose', 'الورد');
  String get accentHoney => _t('Honey', 'العسل');

  String get targetReached => _t('Target date reached', 'حان الموعد');

  String get emptyHint => _t('Nothing here yet', 'لا شيء هنا بعد');

  String nextMilestone(int milestone) => _t(
    'Next milestone: ${formatNumber(milestone)} days',
    'المحطة القادمة: ${formatNumber(milestone)} يومًا',
  );

  String countCaption(int count, {required bool since}) {
    if (isArabic) {
      if (since) {
        return count == 1 ? 'يوم مضى' : 'يومًا مضت';
      }
      return count == 1 ? 'يوم متبقٍ' : 'يومًا متبقية';
    }
    if (since) {
      return count == 1 ? 'day passed' : 'days passed';
    }
    return count == 1 ? 'day remaining' : 'days remaining';
  }

  String formatNumber(int value) => localizeDigits('$value');

  String localizeDigits(String input) {
    if (!isArabic) return input;
    const western = '0123456789';
    const eastern = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final char = String.fromCharCode(rune);
      final index = western.indexOf(char);
      buffer.write(index == -1 ? char : eastern[index]);
    }
    return buffer.toString();
  }

  String daysUnit(int count) {
    if (!isArabic) return count == 1 ? 'day' : 'days';
    if (count == 1) return 'يوم';
    if (count == 2) return 'يومان';
    if (count >= 3 && count <= 10) return 'أيام';
    return 'يومًا';
  }
}
