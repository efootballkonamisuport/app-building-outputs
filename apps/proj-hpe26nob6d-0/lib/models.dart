enum PaymentMethod {
  okash(
    label: 'أوكاش',
    hint: 'محفظة أوكاش الإلكترونية',
    accountLabel: 'رقم محفظة أوكاش',
    accountHint: '09xxxxxxxx',
    emoji: '📱',
  ),
  myCash(
    label: 'ماي كاش',
    hint: 'محفظة ماي كاش الإلكترونية',
    accountLabel: 'رقم محفظة ماي كاش',
    accountHint: '09xxxxxxxx',
    emoji: '💳',
  ),
  bankak(
    label: 'بنكك',
    hint: 'تحويل مصرفي عبر تطبيق بنكك',
    accountLabel: 'رقم حساب بنكك',
    accountHint: '0123456789',
    emoji: '🏦',
  );

  const PaymentMethod({
    required this.label,
    required this.hint,
    required this.accountLabel,
    required this.accountHint,
    required this.emoji,
  });

  final String label;
  final String hint;
  final String accountLabel;
  final String accountHint;
  final String emoji;
}

enum OrderStatus {
  pending(
    label: 'بانتظار الدفع',
    description: 'لم يتم تأكيد الدفع بعد. أكمل الدفع ليبدأ تنفيذ الطلب.',
  ),
  processing(
    label: 'قيد التنفيذ',
    description: 'تم استلام طلبك وجارٍ شحن حسابك الآن.',
  ),
  completed(
    label: 'مكتمل',
    description: 'تم شحن حسابك بنجاح. استمتع باللعب!',
  ),
  cancelled(
    label: 'ملغي',
    description: 'تم إلغاء الطلب ولم يتم خصم أي مبلغ.',
  );

  const OrderStatus({required this.label, required this.description});

  final String label;
  final String description;
}

class GamePackage {
  const GamePackage({
    required this.id,
    required this.amount,
    required this.price,
    this.bonus = 0,
  });

  final String id;
  final int amount;
  final int price;
  final int bonus;

  String displayLabel(String currencyName) {
    final base = '$amount $currencyName';
    return bonus > 0 ? '$base + $bonus إضافية' : base;
  }
}

class Game {
  const Game({
    required this.id,
    required this.name,
    required this.emoji,
    required this.tagline,
    required this.description,
    required this.currencyName,
    required this.packages,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String emoji;
  final String tagline;
  final String description;
  final String currencyName;
  final List<GamePackage> packages;
  final bool isActive;

  int get startingPrice {
    if (packages.isEmpty) return 0;
    return packages
        .map((pack) => pack.price)
        .reduce((value, element) => value < element ? value : element);
  }

  Game copyWith({
    String? name,
    String? emoji,
    String? tagline,
    String? description,
    String? currencyName,
    List<GamePackage>? packages,
    bool? isActive,
  }) {
    return Game(
      id: id,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      tagline: tagline ?? this.tagline,
      description: description ?? this.description,
      currencyName: currencyName ?? this.currencyName,
      packages: packages ?? this.packages,
      isActive: isActive ?? this.isActive,
    );
  }
}

class OrderEvent {
  const OrderEvent({
    required this.status,
    required this.at,
    required this.note,
  });

  final OrderStatus status;
  final DateTime at;
  final String note;
}

class Order {
  const Order({
    required this.id,
    required this.gameId,
    required this.gameName,
    required this.gameEmoji,
    required this.packageLabel,
    required this.playerId,
    required this.paymentMethod,
    required this.paymentAccount,
    required this.amount,
    required this.status,
    required this.createdAt,
    required this.events,
  });

  final String id;
  final String gameId;
  final String gameName;
  final String gameEmoji;
  final String packageLabel;
  final String playerId;
  final PaymentMethod paymentMethod;
  final String paymentAccount;
  final int amount;
  final OrderStatus status;
  final DateTime createdAt;
  final List<OrderEvent> events;

  DateTime get updatedAt => events.isEmpty ? createdAt : events.last.at;

  Order copyWith({OrderStatus? status, List<OrderEvent>? events}) {
    return Order(
      id: id,
      gameId: gameId,
      gameName: gameName,
      gameEmoji: gameEmoji,
      packageLabel: packageLabel,
      playerId: playerId,
      paymentMethod: paymentMethod,
      paymentAccount: paymentAccount,
      amount: amount,
      status: status ?? this.status,
      createdAt: createdAt,
      events: events ?? this.events,
    );
  }
}

String formatNumber(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return negative ? '-$buffer' : buffer.toString();
}

String formatSdg(int value) => '${formatNumber(value)} ج.س';

String formatDateTime(DateTime dateTime) {
  final period = dateTime.hour < 12 ? 'ص' : 'م';
  final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
  final minute = dateTime.minute.toString().padLeft(2, '0');
  return '${dateTime.day}/${dateTime.month}/${dateTime.year}، $hour:$minute $period';
}

String maskAccount(String value) {
  final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
  if (digits.length <= 4) return digits;
  return 'ينتهي بـ ${digits.substring(digits.length - 4)}';
}
