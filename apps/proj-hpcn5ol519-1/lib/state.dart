import 'dart:async';

import 'package:flutter/foundation.dart';

enum AppTab { devices, files, activity, privacy }

enum AppThemePreference { system, light, dark }

enum DevicePlatform { phone, tablet, desktop, web }

enum ConsentScope { screenView, inputControl, fileTransfer }

enum TransferDirection { send, receive }

enum TransferStatus { transferring, completed, cancelled, failed }

enum ActivityKind { consent, file, security }

enum ConsentStatus { pending, approved, denied }

class RemoteDevice {
  const RemoteDevice({
    required this.id,
    required this.name,
    required this.platform,
    required this.platformDetail,
    required this.isOnline,
    required this.statusNote,
  });

  final String id;
  final String name;
  final DevicePlatform platform;
  final String platformDetail;
  final bool isOnline;
  final String statusNote;
}

class ConsentRequest {
  const ConsentRequest({
    required this.id,
    required this.deviceId,
    required this.requestedScopes,
    required this.createdAt,
    this.status = ConsentStatus.pending,
  });

  final String id;
  final String deviceId;
  final Set<ConsentScope> requestedScopes;
  final DateTime createdAt;
  final ConsentStatus status;

  ConsentRequest copyWith({ConsentStatus? status}) {
    return ConsentRequest(
      id: id,
      deviceId: deviceId,
      requestedScopes: requestedScopes,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }
}

class ActiveSession {
  const ActiveSession({
    required this.deviceId,
    required this.scopes,
    required this.startedAt,
  });

  final String deviceId;
  final Set<ConsentScope> scopes;
  final DateTime startedAt;

  ActiveSession copyWith({Set<ConsentScope>? scopes}) {
    return ActiveSession(
      deviceId: deviceId,
      scopes: scopes ?? this.scopes,
      startedAt: startedAt,
    );
  }
}

class TransferTask {
  const TransferTask({
    required this.id,
    required this.fileName,
    required this.sizeBytes,
    required this.direction,
    required this.progress,
    required this.status,
    required this.deviceId,
    required this.createdAt,
  });

  final String id;
  final String fileName;
  final int sizeBytes;
  final TransferDirection direction;
  final double progress;
  final TransferStatus status;
  final String deviceId;
  final DateTime createdAt;

  TransferTask copyWith({
    double? progress,
    TransferStatus? status,
    String? deviceId,
    DateTime? createdAt,
  }) {
    return TransferTask(
      id: id,
      fileName: fileName,
      sizeBytes: sizeBytes,
      direction: direction,
      progress: progress ?? this.progress,
      status: status ?? this.status,
      deviceId: deviceId ?? this.deviceId,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.kind,
    required this.title,
    required this.detail,
    required this.time,
  });

  final String id;
  final ActivityKind kind;
  final String title;
  final String detail;
  final DateTime time;
}

class DemoFile {
  const DemoFile(this.name, this.sizeBytes);

  final String name;
  final int sizeBytes;
}

String formatBytes(int bytes) {
  if (bytes >= 1024 * 1024) {
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} م.ب';
  }
  if (bytes >= 1024) {
    return '${(bytes / 1024).round()} ك.ب';
  }
  return '$bytes بايت';
}

String formatTimeLabel(DateTime time) {
  final difference = DateTime.now().difference(time);
  if (difference.inMinutes < 1) return 'الآن';
  if (difference.inMinutes < 60) return 'منذ ${difference.inMinutes} د';
  if (difference.inHours < 24) return 'منذ ${difference.inHours} س';
  if (difference.inDays == 1) return 'أمس';
  return 'منذ ${difference.inDays} أيام';
}

String scopeCountLabel(int count) {
  if (count == 1) return 'صلاحية واحدة';
  if (count == 2) return 'صلاحيتان';
  if (count <= 10) return '$count صلاحيات';
  return '$count صلاحية';
}

class AppState extends ChangeNotifier {
  AppState() {
    _loadSeed();
  }

  final ValueNotifier<AppThemePreference> themePreference =
      ValueNotifier<AppThemePreference>(AppThemePreference.system);

  List<RemoteDevice> _devices = <RemoteDevice>[];
  List<ConsentRequest> _requests = <ConsentRequest>[];
  List<TransferTask> _transfers = <TransferTask>[];
  List<ActivityEntry> _activity = <ActivityEntry>[];
  ActiveSession? _session;
  bool _allowFileTransfers = true;
  Timer? _ticker;
  int _counter = 0;

  List<RemoteDevice> get devices => List<RemoteDevice>.unmodifiable(_devices);

  List<ConsentRequest> get pendingRequests {
    final pending = _requests
        .where((request) => request.status == ConsentStatus.pending)
        .toList();
    pending.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List<ConsentRequest>.unmodifiable(pending);
  }

  List<TransferTask> get transfers =>
      List<TransferTask>.unmodifiable(_transfers);

  List<ActivityEntry> get activity =>
      List<ActivityEntry>.unmodifiable(_activity);

  ActiveSession? get session => _session;

  bool get allowFileTransfers => _allowFileTransfers;

  bool get canTransferFiles =>
      _session != null &&
      _session!.scopes.contains(ConsentScope.fileTransfer) &&
      _allowFileTransfers;

  bool get hasActiveTransfer =>
      _transfers.any((task) => task.status == TransferStatus.transferring);

  RemoteDevice? deviceById(String id) {
    for (final device in _devices) {
      if (device.id == id) return device;
    }
    return null;
  }

  RemoteDevice? get sessionDevice {
    final current = _session;
    if (current == null) return null;
    return deviceById(current.deviceId);
  }

  void setThemePreference(AppThemePreference preference) {
    if (themePreference.value == preference) return;
    themePreference.value = preference;
  }

  void setAllowFileTransfers(bool value) {
    if (_allowFileTransfers == value) return;
    _allowFileTransfers = value;
    if (!value) _cancelActiveTransfers();
    notifyListeners();
  }

  ConsentRequest? createRequestFor(String deviceId) {
    final device = deviceById(deviceId);
    if (device == null) return null;
    if (_session?.deviceId == deviceId) return null;

    for (final request in _requests) {
      if (request.deviceId == deviceId &&
          request.status == ConsentStatus.pending) {
        return request;
      }
    }

    final scopes = <ConsentScope>{
      ConsentScope.screenView,
      ConsentScope.inputControl,
      if (_allowFileTransfers) ConsentScope.fileTransfer,
    };
    final request = ConsentRequest(
      id: _nextId('request'),
      deviceId: deviceId,
      requestedScopes: Set<ConsentScope>.unmodifiable(scopes),
      createdAt: DateTime.now(),
    );
    _requests.insert(0, request);
    notifyListeners();
    return request;
  }

  bool approveRequest(String requestId, Set<ConsentScope> chosenScopes) {
    final index = _requests.indexWhere(
      (request) =>
          request.id == requestId && request.status == ConsentStatus.pending,
    );
    if (index == -1) return false;

    final request = _requests[index];
    final device = deviceById(request.deviceId);
    if (device == null) return false;

    final effective = chosenScopes
        .where(
          (scope) =>
              request.requestedScopes.contains(scope) &&
              (scope != ConsentScope.fileTransfer || _allowFileTransfers),
        )
        .toSet();
    if (effective.isEmpty) return false;

    _replaceExistingSessionFor(device.name);

    _requests[index] = request.copyWith(status: ConsentStatus.approved);
    _session = ActiveSession(
      deviceId: device.id,
      scopes: Set<ConsentScope>.unmodifiable(effective),
      startedAt: DateTime.now(),
    );
    _addActivity(
      ActivityKind.consent,
      'تمت الموافقة على طلب التحكم',
      '${device.name} · ${scopeCountLabel(effective.length)}',
    );
    notifyListeners();
    return true;
  }

  void denyRequest(String requestId) {
    final index = _requests.indexWhere(
      (request) =>
          request.id == requestId && request.status == ConsentStatus.pending,
    );
    if (index == -1) return;

    final request = _requests[index];
    final device = deviceById(request.deviceId);
    _requests[index] = request.copyWith(status: ConsentStatus.denied);
    _addActivity(
      ActivityKind.security,
      'تم رفض طلب تحكم',
      '${device?.name ?? 'جهاز'} · لم يبدأ أي تحكم',
    );
    notifyListeners();
  }

  void endSession() {
    final current = _session;
    if (current == null) return;

    final device = deviceById(current.deviceId);
    _cancelActiveTransfers();
    _session = null;
    _addActivity(
      ActivityKind.security,
      'انتهت جلسة التحكم',
      '${device?.name ?? 'الجهاز'} · أنهيت الجلسة بنفسك',
    );
    notifyListeners();
  }

  bool revokeScope(ConsentScope scope) {
    final current = _session;
    if (current == null) return false;
    if (!current.scopes.contains(scope)) return true;

    final device = deviceById(current.deviceId);
    final deviceName = device?.name ?? 'الجهاز';
    final remaining = Set<ConsentScope>.of(current.scopes)..remove(scope);

    if (scope == ConsentScope.fileTransfer) {
      final cancelled = _cancelActiveTransfers();
      if (cancelled > 0 && remaining.isNotEmpty) {
        _addActivity(
          ActivityKind.file,
          'أُلغيت عمليات نقل جارية',
          '$deviceName · سُحبت صلاحية نقل الملفات',
        );
      }
    }

    if (remaining.isEmpty) {
      _session = null;
      _addActivity(
        ActivityKind.security,
        'انتهت الجلسة تلقائيًا',
        '$deviceName · سُحبت آخر صلاحية',
      );
      notifyListeners();
      return false;
    }

    _session = current.copyWith(
      scopes: Set<ConsentScope>.unmodifiable(remaining),
    );
    _addActivity(
      ActivityKind.security,
      'تم سحب صلاحية',
      '$deviceName · لم تعد صلاحية ${_scopeLogLabel(scope)} متاحة',
    );
    notifyListeners();
    return true;
  }

  bool sendFile(DemoFile file) {
    final current = _session;
    if (current == null || !canTransferFiles) return false;

    final task = TransferTask(
      id: _nextId('transfer'),
      fileName: file.name,
      sizeBytes: file.sizeBytes,
      direction: TransferDirection.send,
      progress: 0,
      status: TransferStatus.transferring,
      deviceId: current.deviceId,
      createdAt: DateTime.now(),
    );
    _transfers.insert(0, task);
    _ensureTicker();
    notifyListeners();
    return true;
  }

  void cancelTransfer(String taskId) {
    final index = _transfers.indexWhere((task) => task.id == taskId);
    if (index == -1) return;
    final task = _transfers[index];
    if (task.status != TransferStatus.transferring) return;

    _transfers[index] = task.copyWith(status: TransferStatus.cancelled);
    final device = deviceById(task.deviceId);
    _addActivity(
      ActivityKind.file,
      'أُلغي نقل ملف',
      '${task.fileName} · ${device?.name ?? 'جهاز موثوق'}',
    );
    _stopTickerIfIdle();
    notifyListeners();
  }

  bool retryTransfer(String taskId) {
    if (!canTransferFiles) return false;
    final index = _transfers.indexWhere((task) => task.id == taskId);
    if (index == -1) return false;
    final task = _transfers[index];
    if (task.status != TransferStatus.cancelled &&
        task.status != TransferStatus.failed) {
      return false;
    }

    final current = _session!;
    final updated = task.copyWith(
      progress: 0,
      status: TransferStatus.transferring,
      deviceId: current.deviceId,
      createdAt: DateTime.now(),
    );
    _transfers.removeAt(index);
    _transfers.insert(0, updated);
    _ensureTicker();
    notifyListeners();
    return true;
  }

  void resetDemo() {
    _ticker?.cancel();
    _ticker = null;
    _allowFileTransfers = true;
    _loadSeed();
    notifyListeners();
  }

  void _loadSeed() {
    _counter = 0;
    _session = null;
    final now = DateTime.now();
    _devices = const <RemoteDevice>[
      RemoteDevice(
        id: 'desktop-work',
        name: 'حاسوب المكتب',
        platform: DevicePlatform.desktop,
        platformDetail: 'حاسوب · ويندوز',
        isOnline: true,
        statusNote: 'متاح الآن',
      ),
      RemoteDevice(
        id: 'tablet-maya',
        name: 'جهاز مايا اللوحي',
        platform: DevicePlatform.tablet,
        platformDetail: 'جهاز لوحي · iPadOS',
        isOnline: true,
        statusNote: 'متاح الآن',
      ),
      RemoteDevice(
        id: 'phone-sara',
        name: 'هاتف سارة',
        platform: DevicePlatform.phone,
        platformDetail: 'هاتف · أندرويد',
        isOnline: false,
        statusNote: 'آخر ظهور أمس',
      ),
    ];
    _requests = <ConsentRequest>[
      ConsentRequest(
        id: _nextId('request'),
        deviceId: 'desktop-work',
        requestedScopes: const <ConsentScope>{
          ConsentScope.screenView,
          ConsentScope.inputControl,
          ConsentScope.fileTransfer,
        },
        createdAt: now.subtract(const Duration(minutes: 2)),
      ),
    ];
    _transfers = <TransferTask>[
      TransferTask(
        id: _nextId('transfer'),
        fileName: 'صور الرحلة.zip',
        sizeBytes: 19503513,
        direction: TransferDirection.receive,
        progress: 1,
        status: TransferStatus.completed,
        deviceId: 'tablet-maya',
        createdAt: now.subtract(const Duration(hours: 20)),
      ),
    ];
    _activity = <ActivityEntry>[
      ActivityEntry(
        id: _nextId('activity'),
        kind: ActivityKind.consent,
        title: 'انتهت جلسة سابقة',
        detail: 'حاسوب المكتب · 24 دقيقة من التحكم بموافقتك',
        time: now.subtract(const Duration(hours: 2, minutes: 12)),
      ),
      ActivityEntry(
        id: _nextId('activity'),
        kind: ActivityKind.file,
        title: 'اكتمل استلام ملف',
        detail: 'صور الرحلة.zip · 18.6 م.ب · جهاز مايا اللوحي',
        time: now.subtract(const Duration(hours: 20)),
      ),
      ActivityEntry(
        id: _nextId('activity'),
        kind: ActivityKind.security,
        title: 'تم رفض طلب تحكم',
        detail: 'هاتف غير معروف · لم يبدأ أي تحكم',
        time: now.subtract(const Duration(hours: 27)),
      ),
    ];
  }

  void _replaceExistingSessionFor(String nextDeviceName) {
    final current = _session;
    if (current == null) return;
    final previous = deviceById(current.deviceId);
    _cancelActiveTransfers();
    _session = null;
    _addActivity(
      ActivityKind.security,
      'انتهت الجلسة السابقة',
      '${previous?.name ?? 'الجهاز'} · بدأت جلسة مع $nextDeviceName',
    );
  }

  int _cancelActiveTransfers() {
    var count = 0;
    for (var i = 0; i < _transfers.length; i++) {
      final task = _transfers[i];
      if (task.status == TransferStatus.transferring) {
        _transfers[i] = task.copyWith(status: TransferStatus.cancelled);
        count++;
      }
    }
    _stopTickerIfIdle();
    return count;
  }

  void _ensureTicker() {
    _ticker ??= Timer.periodic(
      const Duration(milliseconds: 240),
      (_) => _tick(),
    );
  }

  void _stopTickerIfIdle() {
    if (_transfers.any((task) => task.status == TransferStatus.transferring)) {
      return;
    }
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    var changed = false;
    for (var i = 0; i < _transfers.length; i++) {
      final task = _transfers[i];
      if (task.status != TransferStatus.transferring) continue;

      changed = true;
      final step = task.sizeBytes > 10 * 1024 * 1024 ? 0.06 : 0.075;
      final nextProgress = (task.progress + step).clamp(0.0, 1.0);
      if (nextProgress >= 1.0) {
        _transfers[i] = task.copyWith(
          progress: 1,
          status: TransferStatus.completed,
        );
        final device = deviceById(task.deviceId);
        _addActivity(
          ActivityKind.file,
          task.direction == TransferDirection.send
              ? 'اكتمل إرسال ملف'
              : 'اكتمل استلام ملف',
          '${task.fileName} · ${formatBytes(task.sizeBytes)} · ${device?.name ?? 'جهاز موثوق'}',
        );
      } else {
        _transfers[i] = task.copyWith(progress: nextProgress);
      }
    }
    _stopTickerIfIdle();
    if (changed) notifyListeners();
  }

  void _addActivity(ActivityKind kind, String title, String detail) {
    _activity.insert(
      0,
      ActivityEntry(
        id: _nextId('activity'),
        kind: kind,
        title: title,
        detail: detail,
        time: DateTime.now(),
      ),
    );
  }

  String _nextId(String prefix) {
    _counter++;
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}-$_counter';
  }

  String _scopeLogLabel(ConsentScope scope) {
    switch (scope) {
      case ConsentScope.screenView:
        return 'عرض الشاشة';
      case ConsentScope.inputControl:
        return 'التحكم باللمس';
      case ConsentScope.fileTransfer:
        return 'نقل الملفات';
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    themePreference.dispose();
    super.dispose();
  }
}
