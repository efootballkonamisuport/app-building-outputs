import 'package:flutter/material.dart';

enum UserRole { shopper, admin }

enum PaymentMethod { fawry, mycash }

extension PaymentMethodX on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.fawry => 'فوري',
    PaymentMethod.mycash => 'ماي كاش',
  };

  IconData get icon => switch (this) {
    PaymentMethod.fawry => Icons.point_of_sale_rounded,
    PaymentMethod.mycash => Icons.account_balance_wallet_rounded,
  };

  String get accountLabel => switch (this) {
    PaymentMethod.fawry => 'رمز الخدمة',
    PaymentMethod.mycash => 'رقم المحفظة',
  };

  String get accountValue => switch (this) {
    PaymentMethod.fawry => '78421',
    PaymentMethod.mycash => '01012345678',
  };

  String get instruction => switch (this) {
    PaymentMethod.fawry =>
      'حوّل مبلغ الطلب عبر فوري باستخدام رمز الخدمة أعلاه، ثم أرفق صورة الإشعار.',
    PaymentMethod.mycash =>
      'حوّل مبلغ الطلب إلى محفظة ماي كاش أعلاه، ثم أرفق صورة الإشعار.',
  };
}

enum OrderStatus { pending, approved, rejected }

extension OrderStatusX on OrderStatus {
  String get label => switch (this) {
    OrderStatus.pending => 'بانتظار الموافقة',
    OrderStatus.approved => 'تمت الموافقة',
    OrderStatus.rejected => 'مرفوض',
  };
}

class Product {
  final String id;
  final String name;
  final String emoji;
  final String category;
  final String description;
  final int price;

  const Product({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.description,
    required this.price,
  });
}

class OrderLine {
  final String productId;
  final String name;
  final String emoji;
  final int price;
  final int quantity;

  const OrderLine({
    required this.productId,
    required this.name,
    required this.emoji,
    required this.price,
    required this.quantity,
  });

  int get total => price * quantity;
}

class CartLine {
  final Product product;
  final int quantity;

  const CartLine({required this.product, required this.quantity});

  int get total => product.price * quantity;
}

class ReceiptAttachment {
  final int variant;
  final String reference;

  const ReceiptAttachment({required this.variant, required this.reference});
}

class Order {
  final String id;
  final String customerEmail;
  final List<OrderLine> lines;
  final int total;
  final PaymentMethod method;
  final int receiptVariant;
  final String receiptReference;
  final OrderStatus status;
  final DateTime createdAt;
  final String? adminNote;

  const Order({
    required this.id,
    required this.customerEmail,
    required this.lines,
    required this.total,
    required this.method,
    required this.receiptVariant,
    required this.receiptReference,
    required this.status,
    required this.createdAt,
    this.adminNote,
  });

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  Order copyWith({OrderStatus? status, String? adminNote}) {
    return Order(
      id: id,
      customerEmail: customerEmail,
      lines: lines,
      total: total,
      method: method,
      receiptVariant: receiptVariant,
      receiptReference: receiptReference,
      status: status ?? this.status,
      createdAt: createdAt,
      adminNote: adminNote ?? this.adminNote,
    );
  }
}

String formatPrice(int value) {
  final digits = value.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buffer.write(',');
    }
    buffer.write(digits[i]);
  }
  return '$buffer ج.م';
}

String formatDateTime(DateTime value) {
  final hour = value.hour % 12 == 0 ? 12 : value.hour % 12;
  final minute = value.minute.toString().padLeft(2, '0');
  final period = value.hour < 12 ? 'ص' : 'م';
  return '${value.day}/${value.month}/${value.year} · $hour:$minute $period';
}

String defaultReceiptReference(PaymentMethod method, int variant) {
  final prefix = method == PaymentMethod.fawry ? 'FW' : 'MC';
  final base = method == PaymentMethod.fawry ? 482913 : 532913;
  return '$prefix-${base + variant * 137111}';
}
