import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../l10n.dart';

class AppSettings extends ChangeNotifier {
  AppSettings({AppLanguage language = AppLanguage.system})
    : _language = language;

  AppLanguage _language;

  AppLanguage get language => _language;

  Locale? get locale {
    return switch (_language) {
      AppLanguage.system => null,
      AppLanguage.arabic => const Locale('ar'),
      AppLanguage.english => const Locale('en'),
    };
  }

  void setLanguage(AppLanguage value) {
    if (_language == value) return;
    _language = value;
    notifyListeners();
  }
}
