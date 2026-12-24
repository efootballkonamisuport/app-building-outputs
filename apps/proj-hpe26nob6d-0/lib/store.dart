import 'package:flutter/foundation.dart';

import 'models.dart';

class AppStore extends ChangeNotifier {
  AppStore() {
    _loadDemoData();
  }

  final List<Game> _games = [];
  final List<Order> _orders = [];
  int _nextOrderNumber = 1046;

  List<Game> get games => List.unmodifiable(_games);

  List<Game> get activeGames =>
      List.unmodifiable(_games.where((game) => game.isActive));

  List<Order> get orders => List.unmodifiable(_orders);

  int get activeOrdersCount => _orders
      .where(
        (order) =>
            order.status == OrderStatus.processing ||
            order.status == OrderStatus.pending,
      )
      .length;

  int get completedRevenue => _orders
      .where((order) => order.status == OrderStatus.completed)
      .fold(0, (total, order) => total + order.amount);

  int get activeGamesCount => _games.where((game) => game.isActive).length;

  Game? gameById(String id) {
    for (final game in _games) {
      if (game.id == id) return game;
    }
    return null;
  }

  Order? orderById(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  Order placeOrder({
    required Game game,
    required GamePackage gamePackage,
    required String playerId,
    required PaymentMethod paymentMethod,
    required String paymentAccount,
  }) {
    final now = DateTime.now();
    final order = Order(
      id: 'GT-${_nextOrderNumber++}',
      gameId: game.id,
      gameName: game.name,
      gameEmoji: game.emoji,
      packageLabel: gamePackage.displayLabel(game.currencyName),
      playerId: playerId,
      paymentMethod: paymentMethod,
      paymentAccount: paymentAccount,
      amount: gamePackage.price,
      status: OrderStatus.processing,
      createdAt: now,
      events: [
        OrderEvent(
          status: OrderStatus.processing,
          at: now,
          note: 'تم تأكيد الدفع وبدأ تنفيذ الشحن.',
        ),
      ],
    );
    _orders.insert(0, order);
    notifyListeners();
    return order;
  }

  bool updateOrderStatus(String orderId, OrderStatus status, {String? note}) {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index == -1) return false;
    final order = _orders[index];
    final trimmedNote = note?.trim() ?? '';
    if (order.status == status && trimmedNote.isEmpty) return false;
    final event = OrderEvent(
      status: status,
      at: DateTime.now(),
      note: trimmedNote.isEmpty ? status.description : trimmedNote,
    );
    _orders[index] = order.copyWith(
      status: status,
      events: [...order.events, event],
    );
    notifyListeners();
    return true;
  }

  void addGame(Game game) {
    _games.add(game);
    notifyListeners();
  }

  void updateGame(Game game) {
    final index = _games.indexWhere((item) => item.id == game.id);
    if (index == -1) return;
    _games[index] = game;
    notifyListeners();
  }

  void setGameActive(String gameId, bool isActive) {
    final index = _games.indexWhere((game) => game.id == gameId);
    if (index == -1) return;
    _games[index] = _games[index].copyWith(isActive: isActive);
    notifyListeners();
  }

  void deleteGame(String gameId) {
    _games.removeWhere((game) => game.id == gameId);
    notifyListeners();
  }

  void resetDemoData() {
    _games.clear();
    _orders.clear();
    _nextOrderNumber = 1046;
    _loadDemoData();
    notifyListeners();
  }

  void _loadDemoData() {
    _games.addAll(_seedGames());
    _orders.addAll(_seedOrders(DateTime.now()));
  }

  List<Game> _seedGames() {
    return const [
      Game(
        id: 'free_fire',
        name: 'فري فاير',
        emoji: '🔥',
        tagline: 'شحن جواهر فري فاير بشكل فوري',
        description:
            'اختر باقة الجواهر المناسبة وأدخل معرّف اللاعب ليتم شحن حسابك مباشرة داخل اللعبة.',
        currencyName: 'جوهرة',
        packages: [
          GamePackage(id: 'ff_100', amount: 100, price: 2500),
          GamePackage(id: 'ff_310', amount: 310, price: 7000),
          GamePackage(id: 'ff_520', amount: 520, price: 11500, bonus: 50),
          GamePackage(id: 'ff_1080', amount: 1080, price: 23000, bonus: 120),
          GamePackage(id: 'ff_2200', amount: 2200, price: 46000),
        ],
      ),
      Game(
        id: 'pubg_mobile',
        name: 'ببجي موبايل',
        emoji: '🎯',
        tagline: 'شحن شدات ببجي موبايل بسرعة وأمان',
        description:
            'اشحن الشدات لاستخدامها في شراء الملابس والصناديق وترقية الرويال باس بكل سهولة.',
        currencyName: 'شدة',
        packages: [
          GamePackage(id: 'pubg_60', amount: 60, price: 2000),
          GamePackage(id: 'pubg_325', amount: 325, price: 9500),
          GamePackage(id: 'pubg_660', amount: 660, price: 18000, bonus: 60),
          GamePackage(id: 'pubg_1800', amount: 1800, price: 45000, bonus: 300),
          GamePackage(id: 'pubg_3850', amount: 3850, price: 92000),
        ],
      ),
    ];
  }

  List<Order> _seedOrders(DateTime now) {
    final firstCreated = now.subtract(const Duration(days: 2, hours: 4));
    final secondCreated = now.subtract(const Duration(hours: 3));
    final thirdCreated = now.subtract(const Duration(days: 1, hours: 2));
    final fourthCreated = now.subtract(const Duration(minutes: 25));

    return [
      Order(
        id: 'GT-1045',
        gameId: 'pubg_mobile',
        gameName: 'ببجي موبايل',
        gameEmoji: '🎯',
        packageLabel: '660 شدة + 60 إضافية',
        playerId: '5128930471',
        paymentMethod: PaymentMethod.okash,
        paymentAccount: '0911223344',
        amount: 18000,
        status: OrderStatus.pending,
        createdAt: fourthCreated,
        events: [
          OrderEvent(
            status: OrderStatus.pending,
            at: fourthCreated.add(const Duration(minutes: 1)),
            note: 'بانتظار تأكيد الدفع.',
          ),
        ],
      ),
      Order(
        id: 'GT-1043',
        gameId: 'pubg_mobile',
        gameName: 'ببجي موبايل',
        gameEmoji: '🎯',
        packageLabel: '325 شدة',
        playerId: '5128930471',
        paymentMethod: PaymentMethod.bankak,
        paymentAccount: '0123456789',
        amount: 9500,
        status: OrderStatus.processing,
        createdAt: secondCreated,
        events: [
          OrderEvent(
            status: OrderStatus.processing,
            at: secondCreated.add(const Duration(minutes: 1)),
            note: 'تم تأكيد الدفع وبدأ تنفيذ الشحن.',
          ),
        ],
      ),
      Order(
        id: 'GT-1044',
        gameId: 'free_fire',
        gameName: 'فري فاير',
        gameEmoji: '🔥',
        packageLabel: '100 جوهرة',
        playerId: '7741208934',
        paymentMethod: PaymentMethod.myCash,
        paymentAccount: '0909876543',
        amount: 2500,
        status: OrderStatus.cancelled,
        createdAt: thirdCreated,
        events: [
          OrderEvent(
            status: OrderStatus.processing,
            at: thirdCreated.add(const Duration(minutes: 1)),
            note: 'تم تأكيد الدفع وبدأ تنفيذ الشحن.',
          ),
          OrderEvent(
            status: OrderStatus.cancelled,
            at: thirdCreated.add(const Duration(minutes: 10)),
            note: 'تم إلغاء الطلب بناءً على طلب العميل.',
          ),
        ],
      ),
      Order(
        id: 'GT-1042',
        gameId: 'free_fire',
        gameName: 'فري فاير',
        gameEmoji: '🔥',
        packageLabel: '310 جوهرة',
        playerId: '2489173654',
        paymentMethod: PaymentMethod.okash,
        paymentAccount: '0912345678',
        amount: 7000,
        status: OrderStatus.completed,
        createdAt: firstCreated,
        events: [
          OrderEvent(
            status: OrderStatus.processing,
            at: firstCreated.add(const Duration(minutes: 1)),
            note: 'تم تأكيد الدفع وبدأ تنفيذ الشحن.',
          ),
          OrderEvent(
            status: OrderStatus.completed,
            at: firstCreated.add(const Duration(minutes: 9)),
            note: 'تم شحن 310 جوهرة إلى حسابك بنجاح.',
          ),
        ],
      ),
    ];
  }
}
