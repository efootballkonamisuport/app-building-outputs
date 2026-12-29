import 'package:flutter/widgets.dart';

import 'models.dart';

class AppState extends ChangeNotifier {
  AppState({bool seedDemoOrders = true}) {
    if (seedDemoOrders) {
      _seedDemoOrders();
    }
  }

  final List<Product> products = const [
    Product(
      id: 'p1',
      name: 'قهوة عربية محمصة',
      emoji: '☕',
      category: 'مشروبات',
      description: 'قهوة محمصة طازجة بمزيج الهيل الأصيل، عبوة 250 جرام.',
      price: 185,
    ),
    Product(
      id: 'p2',
      name: 'عسل جبلي طبيعي',
      emoji: '🍯',
      category: 'مؤن',
      description: 'عسل خام من مناحل محلية، عبوة 500 جرام.',
      price: 320,
    ),
    Product(
      id: 'p3',
      name: 'تمر خلاص فاخر',
      emoji: '🌰',
      category: 'مؤن',
      description: 'تمر خلاص طري ومعبأ بعناية، عبوة 1 كجم.',
      price: 95,
    ),
    Product(
      id: 'p4',
      name: 'زيت زيتون بكر',
      emoji: '🫒',
      category: 'مؤن',
      description: 'زيت زيتون بكر ممتاز من معاصر محلية، 750 مل.',
      price: 240,
    ),
    Product(
      id: 'p5',
      name: 'بهارات مشكلة',
      emoji: '🌶️',
      category: 'مؤن',
      description: 'خلطة بهارات مطحونة طازجة لكل المأكولات، 150 جرام.',
      price: 75,
    ),
    Product(
      id: 'p6',
      name: 'صابون زيت الزيتون',
      emoji: '🧼',
      category: 'عناية',
      description: 'صابون طبيعي بزيت الزيتون وزيت اللوز، قطعة 120 جرام.',
      price: 60,
    ),
    Product(
      id: 'p7',
      name: 'شاي كرك',
      emoji: '🍵',
      category: 'مشروبات',
      description: 'خلطة شاي بالحليب والهيل جاهزة للتحضير، 200 جرام.',
      price: 85,
    ),
    Product(
      id: 'p8',
      name: 'مكسرات محمصة',
      emoji: '🥜',
      category: 'مؤن',
      description: 'خلطة مكسرات محمصة يومياً، عبوة 300 جرام.',
      price: 210,
    ),
  ];

  final Map<String, int> _cart = {};
  final List<Order> _orders = [];

  UserRole? _role;
  String? _email;
  int _nextOrderNumber = 1004;

  UserRole? get role => _role;
  String? get email => _email;
  bool get isSignedIn => _role != null && _email != null;
  bool get isAdmin => _role == UserRole.admin;

  List<Order> get allOrders => List.unmodifiable(_orders);

  List<Order> get pendingOrders =>
      _orders.where((order) => order.status == OrderStatus.pending).toList();

  List<Order> ordersFor(String customerEmail) {
    final normalized = customerEmail.trim().toLowerCase();
    return _orders
        .where((order) => order.customerEmail == normalized)
        .toList(growable: false);
  }

  int get cartCount => _cart.values.fold(0, (sum, count) => sum + count);

  bool get isCartEmpty => _cart.isEmpty;

  int get cartSubtotal => _cart.entries.fold(
    0,
    (sum, entry) => sum + productById(entry.key).price * entry.value,
  );

  List<CartLine> get cartLines => _cart.entries
      .where((entry) => entry.value > 0)
      .map(
        (entry) => CartLine(
          product: productById(entry.key),
          quantity: entry.value,
        ),
      )
      .toList(growable: false);

  Product productById(String id) =>
      products.firstWhere((product) => product.id == id);

  void signIn({required String email, required UserRole role}) {
    _email = email.trim().toLowerCase();
    _role = role;
    notifyListeners();
  }

  void signOut() {
    _email = null;
    _role = null;
    _cart.clear();
    notifyListeners();
  }

  void addToCart(String productId, {int quantity = 1}) {
    _cart[productId] = (_cart[productId] ?? 0) + quantity;
    notifyListeners();
  }

  void setQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      _cart.remove(productId);
    } else {
      _cart[productId] = quantity;
    }
    notifyListeners();
  }

  void increment(String productId) {
    addToCart(productId);
  }

  void decrement(String productId) {
    final current = _cart[productId] ?? 0;
    setQuantity(productId, current - 1);
  }

  void removeFromCart(String productId) {
    if (_cart.remove(productId) != null) {
      notifyListeners();
    }
  }

  Order placeOrder({
    required PaymentMethod method,
    required ReceiptAttachment receipt,
  }) {
    final customer = _email;
    if (customer == null) {
      throw StateError('Cannot place an order without a signed-in shopper.');
    }
    final lines = cartLines
        .map(
          (line) => OrderLine(
            productId: line.product.id,
            name: line.product.name,
            emoji: line.product.emoji,
            price: line.product.price,
            quantity: line.quantity,
          ),
        )
        .toList(growable: false);
    if (lines.isEmpty) {
      throw StateError('Cannot place an empty order.');
    }
    final total = lines.fold(0, (sum, line) => sum + line.total);
    final order = Order(
      id: 'ORD-${_nextOrderNumber++}',
      customerEmail: customer,
      lines: lines,
      total: total,
      method: method,
      receiptVariant: receipt.variant,
      receiptReference: receipt.reference,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
    );
    _orders.insert(0, order);
    _cart.clear();
    notifyListeners();
    return order;
  }

  void updateOrderStatus(String orderId, OrderStatus status, {String? note}) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) {
      return;
    }
    _orders[index] = _orders[index].copyWith(status: status, adminNote: note);
    notifyListeners();
  }

  void _seedDemoOrders() {
    final now = DateTime.now();
    _orders.addAll([
      _buildSeedOrder(
        id: 'ORD-1001',
        customerEmail: 'nour@example.com',
        items: const {'p4': 1, 'p6': 2},
        method: PaymentMethod.mycash,
        status: OrderStatus.approved,
        variant: 1,
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      _buildSeedOrder(
        id: 'ORD-1002',
        customerEmail: 'omar@example.com',
        items: const {'p4': 1, 'p5': 2},
        method: PaymentMethod.mycash,
        status: OrderStatus.pending,
        variant: 2,
        createdAt: now.subtract(const Duration(hours: 2, minutes: 10)),
      ),
      _buildSeedOrder(
        id: 'ORD-1003',
        customerEmail: 'sara@example.com',
        items: const {'p2': 1, 'p3': 2},
        method: PaymentMethod.fawry,
        status: OrderStatus.pending,
        variant: 0,
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
    ]);
  }

  Order _buildSeedOrder({
    required String id,
    required String customerEmail,
    required Map<String, int> items,
    required PaymentMethod method,
    required OrderStatus status,
    required int variant,
    required DateTime createdAt,
  }) {
    final lines = items.entries.map((entry) {
      final product = productById(entry.key);
      return OrderLine(
        productId: product.id,
        name: product.name,
        emoji: product.emoji,
        price: product.price,
        quantity: entry.value,
      );
    }).toList(growable: false);

    return Order(
      id: id,
      customerEmail: customerEmail,
      lines: lines,
      total: lines.fold(0, (sum, line) => sum + line.total),
      method: method,
      receiptVariant: variant,
      receiptReference: defaultReceiptReference(method, variant),
      status: status,
      createdAt: createdAt,
    );
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this context.');
    return scope!.notifier!;
  }
}
