import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class ConsentDecision {
  const ConsentDecision({required this.approved, required this.scopes});

  final bool approved;
  final Set<ConsentScope> scopes;
}

Future<void> openConsentReview(
  BuildContext context, {
  required AppState state,
  required ConsentRequest request,
  required VoidCallback onOpenSession,
}) async {
  final decision = await showModalBottomSheet<ConsentDecision>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => ConsentSheet(state: state, request: request),
  );
  if (decision == null || !context.mounted) return;

  if (decision.approved) {
    final started = state.approveRequest(request.id, decision.scopes);
    if (!started) {
      showRtxSnack(
        context,
        'تعذّر بدء الجلسة. راجع الصلاحيات المختارة.',
        icon: Icons.error_outline_rounded,
      );
      return;
    }
    showRtxSnack(
      context,
      'بدأت الجلسة بموافقتك. يمكنك سحب أي صلاحية في أي وقت.',
      icon: Icons.verified_user_rounded,
    );
    onOpenSession();
  } else {
    state.denyRequest(request.id);
    showRtxSnack(
      context,
      'تم رفض الطلب. لم يبدأ أي تحكم.',
      icon: Icons.shield_outlined,
    );
  }
}

class DevicesScreen extends StatelessWidget {
  const DevicesScreen({
    super.key,
    required this.state,
    required this.onOpenSession,
    required this.onOpenPrivacy,
  });

  final AppState state;
  final VoidCallback onOpenSession;
  final VoidCallback onOpenPrivacy;

  Future<void> _denyWithConfirmation(
    BuildContext context,
    ConsentRequest request,
  ) async {
    final device = state.deviceById(request.deviceId);
    final confirmed = await showRtxConfirmDialog(
      context,
      title: 'رفض طلب التحكم؟',
      message:
          'لن يتمكن ${device?.name ?? 'الجهاز'} من الوصول إلى هذا الجهاز. يمكنك إرسال طلب جديد لاحقًا.',
      confirmLabel: 'رفض الطلب',
      destructive: true,
      icon: Icons.shield_outlined,
    );
    if (!confirmed || !context.mounted) return;
    HapticFeedback.selectionClick();
    state.denyRequest(request.id);
    showRtxSnack(
      context,
      'تم رفض الطلب. لم يبدأ أي تحكم.',
      icon: Icons.shield_outlined,
    );
  }

  Future<void> _openDeviceDetail(
    BuildContext context,
    RemoteDevice device,
  ) async {
    if (state.session?.deviceId == device.id) {
      onOpenSession();
      return;
    }
    final wantsRequest = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _DeviceDetailSheet(
        device: device,
        hasPending: state.pendingRequests.any(
          (request) => request.deviceId == device.id,
        ),
      ),
    );
    if (wantsRequest != true || !context.mounted) return;
    await _createAndReview(context, device);
  }

  Future<void> _createAndReview(
    BuildContext context,
    RemoteDevice device,
  ) async {
    final request = state.createRequestFor(device.id);
    if (request == null) {
      showRtxSnack(
        context,
        'هذا الجهاز مرتبط بجلسة نشطة بالفعل.',
        icon: Icons.info_outline_rounded,
      );
      return;
    }
    await openConsentReview(
      context,
      state: state,
      request: request,
      onOpenSession: onOpenSession,
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final session = state.session;
    final sessionDevice = state.sessionDevice;
    final pending = state.pendingRequests;

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
          child: Row(
            children: [
              const Expanded(child: AppBrand()),
              IconButton(
                tooltip: 'الخصوصية',
                onPressed: onOpenPrivacy,
                icon: const Icon(Icons.shield_outlined),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _StatusHero(
            session: session,
            device: sessionDevice,
          ),
        ),
        const SizedBox(height: 26),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            title: 'بانتظار موافقتك',
            trailing: pending.isEmpty
                ? null
                : Pill(
                    label: pending.length == 1 ? 'طلب واحد' : '${pending.length} طلبات',
                    foreground: scheme.onSecondaryContainer,
                    background: scheme.secondaryContainer,
                  ),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: pending.isEmpty
              ? const _NoPendingNote()
              : Column(
                  children: [
                    for (var i = 0; i < pending.length; i++) ...[
                      _RequestCard(
                        request: pending[i],
                        device: state.deviceById(pending[i].deviceId),
                        onReview: () => openConsentReview(
                          context,
                          state: state,
                          request: pending[i],
                          onOpenSession: onOpenSession,
                        ),
                        onDeny: () => _denyWithConfirmation(context, pending[i]),
                      ),
                      if (i != pending.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
        ),
        const SizedBox(height: 28),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: SectionTitle(
            title: 'أجهزتك',
            trailing: Pill(label: '${state.devices.length} أجهزة'),
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: _DevicesPanel(
            state: state,
            onTapDevice: (device) => _openDeviceDetail(context, device),
          ),
        ),
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.lock_outline_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'لا يبدأ أي تحكم إلا بعد موافقتك الصريحة، ويمكنك إنهاء الجلسة في أي لحظة.',
                  style: context.texts.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.session, required this.device});

  final ActiveSession? session;
  final RemoteDevice? device;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final active = session != null;
    final title = active ? 'جلسة نشطة' : 'جاهز للاستقبال';
    final body = active
        ? '${device?.name ?? 'جهاز موثوق'} يتحكم في هذا الجهاز ضمن ${scopeCountLabel(session!.scopes.length)} منحت القرار فيها لك.'
        : 'لا يبدأ أي تحكم قبل موافقتك الصريحة على الصلاحيات.';

    return Container(
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SignalRingsPainter(
                  color: scheme.onPrimary.withValues(alpha: 0.11),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroOverline(
                          icon: active
                              ? Icons.sensors_rounded
                              : Icons.verified_user_outlined,
                          label: active ? 'موافقتك سارية' : 'الحماية أولًا',
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title,
                          style: context.texts.headlineMedium?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          body,
                          style: context.texts.bodyMedium?.copyWith(
                            color: scheme.onPrimary.withValues(alpha: 0.88),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Pill(
                              label: active ? 'إنهاء فوري' : 'موافقة خطوة بخطوة',
                              icon: active
                                  ? Icons.stop_circle_outlined
                                  : Icons.fact_check_outlined,
                              foreground: scheme.onPrimary,
                              background:
                                  scheme.onPrimary.withValues(alpha: 0.15),
                            ),
                            Pill(
                              label: active ? 'سحب أي صلاحية' : 'بلا تحكم تلقائي',
                              icon: active
                                  ? Icons.tune_rounded
                                  : Icons.block_rounded,
                              foreground: scheme.onPrimary,
                              background:
                                  scheme.onPrimary.withValues(alpha: 0.15),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  _HeroRelay(active: active),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroOverline extends StatelessWidget {
  const _HeroOverline({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = context.scheme.onPrimary.withValues(alpha: 0.86);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            label,
            style: context.texts.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroRelay extends StatelessWidget {
  const _HeroRelay({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return SizedBox(
      width: 82,
      height: 82,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: scheme.onPrimary.withValues(alpha: 0.18),
              ),
            ),
          ),
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.onPrimary.withValues(alpha: 0.10),
              border: Border.all(
                color: scheme.onPrimary.withValues(alpha: 0.20),
              ),
            ),
          ),
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.onPrimary,
            ),
            child: Icon(
              active ? Icons.sensors_rounded : Icons.lock_rounded,
              color: scheme.primary,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalRingsPainter extends CustomPainter {
  const _SignalRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final center = Offset(size.width * 0.18, size.height * 0.10);
    for (final radius in <double>[90, 145, 205, 270]) {
      canvas.drawCircle(center, radius, paint);
    }
    final dotPaint = Paint()..color = color;
    canvas.drawCircle(
      Offset(size.width * 0.78, size.height * 0.24),
      3.5,
      dotPaint,
    );
    canvas.drawCircle(
      Offset(size.width * 0.22, size.height * 0.76),
      2.5,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SignalRingsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _NoPendingNote extends StatelessWidget {
  const _NoPendingNote();

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(
              Icons.notifications_none_rounded,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('لا توجد طلبات معلّقة', style: context.texts.titleSmall),
                const SizedBox(height: 2),
                Text(
                  'أي طلب تحكم جديد سيظهر هنا لتراجعه بهدوء.',
                  style: context.texts.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.device,
    required this.onReview,
    required this.onDeny,
  });

  final ConsentRequest request;
  final RemoteDevice? device;
  final VoidCallback onReview;
  final VoidCallback onDeny;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final requester = device;
    final platform = requester?.platform ?? DevicePlatform.desktop;

    return Panel(
      padding: EdgeInsets.zero,
      radius: 22,
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            child: Container(width: 4, color: scheme.secondary),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PlatformBadge(platform: platform),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            requester?.name ?? 'جهاز موثوق',
                            style: context.texts.titleMedium,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'يطلب التحكم في هذا الجهاز',
                            style: context.texts.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatTimeLabel(request.createdAt),
                      style: context.texts.labelSmall,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final scope in request.requestedScopes)
                      Pill(
                        label: scope.shortLabel,
                        icon: scope.icon,
                        background: scheme.surfaceContainerHigh,
                        foreground: scheme.onSurface,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final scale = MediaQuery.textScalerOf(context).scale(1);
                    final stacked = constraints.maxWidth < 330 || scale > 1.2;
                    final reviewButton = FilledButton.icon(
                      onPressed: onReview,
                      icon: const Icon(Icons.fact_check_outlined, size: 19),
                      label: const Text('مراجعة الطلب'),
                    );
                    final denyButton = OutlinedButton(
                      onPressed: onDeny,
                      child: const Text('رفض الطلب'),
                    );
                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          reviewButton,
                          const SizedBox(height: 8),
                          denyButton,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: reviewButton),
                        const SizedBox(width: 10),
                        denyButton,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DevicesPanel extends StatelessWidget {
  const _DevicesPanel({required this.state, required this.onTapDevice});

  final AppState state;
  final ValueChanged<RemoteDevice> onTapDevice;

  @override
  Widget build(BuildContext context) {
    final devices = state.devices;
    return Panel(
      padding: EdgeInsets.zero,
      radius: 22,
      child: Column(
        children: [
          for (var i = 0; i < devices.length; i++) ...[
            _DeviceRow(
              device: devices[i],
              active: state.session?.deviceId == devices[i].id,
              hasPending: state.pendingRequests.any(
                (request) => request.deviceId == devices[i].id,
              ),
              onTap: () => onTapDevice(devices[i]),
            ),
            if (i != devices.length - 1)
              const Padding(
                padding: EdgeInsetsDirectional.only(start: 20),
                child: Divider(height: 1),
              ),
          ],
        ],
      ),
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({
    required this.device,
    required this.active,
    required this.hasPending,
    required this.onTap,
  });

  final RemoteDevice device;
  final bool active;
  final bool hasPending;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final statusColor = active
        ? scheme.primary
        : device.isOnline
        ? context.status.success
        : scheme.onSurfaceVariant;
    final statusLabel = active
        ? 'جلسة نشطة'
        : device.isOnline
        ? 'متصل الآن'
        : device.statusNote;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 12, 14),
        child: Row(
          children: [
            PlatformBadge(platform: device.platform, size: 46),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(device.name, style: context.texts.titleMedium),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 3,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(device.platformDetail, style: context.texts.bodySmall),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (active)
                            Icon(Icons.sensors_rounded, size: 14, color: statusColor)
                          else
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: statusColor,
                              ),
                            ),
                          const SizedBox(width: 5),
                          Text(
                            statusLabel,
                            style: context.texts.labelSmall?.copyWith(
                              color: statusColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (hasPending && !active) ...[
                            const SizedBox(width: 6),
                            Container(
                              width: 3,
                              height: 16,
                              decoration: BoxDecoration(
                                color: scheme.outlineVariant,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'طلب معلّق',
                              style: context.texts.labelSmall?.copyWith(
                                color: scheme.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            ExcludeSemantics(
              child: Icon(
                Icons.chevron_left_rounded,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PairingSheet extends StatelessWidget {
  const PairingSheet({super.key, required this.state});

  final AppState state;

  static const _code = '482 917';

  Future<void> _copyCode(BuildContext context) async {
    HapticFeedback.selectionClick();
    await Clipboard.setData(const ClipboardData(text: '482917'));
    if (!context.mounted) return;
    showRtxSnack(context, 'تم نسخ رمز الربط', icon: Icons.copy_rounded);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.9;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ربط جهاز جديد', style: context.texts.headlineSmall),
                        const SizedBox(height: 4),
                        Text(
                          'أضف جهازًا موثوقًا لبدء طلبات التحكم بموافقتك.',
                          style: context.texts.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.password_rounded,
                          size: 18,
                          color: scheme.onPrimary.withValues(alpha: 0.86),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'رمز الربط',
                          style: context.texts.labelLarge?.copyWith(
                            color: scheme.onPrimary.withValues(alpha: 0.9),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        _code,
                        textDirection: TextDirection.ltr,
                        style: context.texts.displayLarge?.copyWith(
                          color: scheme.onPrimary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 3,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'أدخل الرمز على الجهاز الآخر خلال 5 دقائق. تنتهي صلاحيته تلقائيًا.',
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onPrimary.withValues(alpha: 0.84),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: scheme.onPrimary,
                          foregroundColor: scheme.primary,
                        ),
                        onPressed: () => _copyCode(context),
                        icon: const Icon(Icons.copy_rounded, size: 19),
                        label: const Text('نسخ الرمز'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text('أجهزة موثوقة', style: context.texts.titleLarge),
              const SizedBox(height: 4),
              Text(
                'اختر جهازًا لمحاكاة طلب تحكم وارد منه، ثم راجع الصلاحيات.',
                style: context.texts.bodySmall,
              ),
              const SizedBox(height: 10),
              Panel(
                padding: EdgeInsets.zero,
                radius: 22,
                child: Column(
                  children: [
                    for (var i = 0; i < state.devices.length; i++) ...[
                      _PairDeviceRow(
                        device: state.devices[i],
                        active: state.session?.deviceId == state.devices[i].id,
                        onSimulate: () =>
                            Navigator.of(context).pop(state.devices[i]),
                      ),
                      if (i != state.devices.length - 1)
                        const Padding(
                          padding: EdgeInsetsDirectional.only(start: 16),
                          child: Divider(height: 1),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'وضع تجريبي محلي. الطلبات ونقل الملفات محاكاة داخل التطبيق ولا تُرسل أي بيانات عبر الشبكة.',
                      style: context.texts.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PairDeviceRow extends StatelessWidget {
  const _PairDeviceRow({
    required this.device,
    required this.active,
    required this.onSimulate,
  });

  final RemoteDevice device;
  final bool active;
  final VoidCallback onSimulate;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 8, 10),
      child: Row(
        children: [
          PlatformBadge(platform: device.platform, size: 42),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: context.texts.titleSmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  device.platformDetail,
                  style: context.texts.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          if (active)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Pill(
                label: 'جلسة نشطة',
                foreground: scheme.onPrimaryContainer,
                background: scheme.primaryContainer,
              ),
            )
          else if (device.isOnline)
            TextButton(
              onPressed: onSimulate,
              child: const Text('محاكاة طلب'),
            )
          else
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Pill(label: 'غير متصل'),
            ),
        ],
      ),
    );
  }
}

class _DeviceDetailSheet extends StatelessWidget {
  const _DeviceDetailSheet({
    required this.device,
    required this.hasPending,
  });

  final RemoteDevice device;
  final bool hasPending;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final note = hasPending
        ? 'لديك طلب معلّق من هذا الجهاز. أكمل المراجعة لبدء الجلسة.'
        : device.isOnline
        ? 'لن يبدأ أي تحكم قبل أن تراجع الصلاحيات وتوافق عليها بنفسك.'
        : 'هذا الجهاز غير متصل الآن. يمكنك محاكاة طلبه عند عودته.';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PlatformBadge(
                  platform: device.platform,
                  size: 56,
                  background: scheme.primaryContainer,
                  foreground: scheme.onPrimaryContainer,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(device.name, style: context.texts.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        device.platformDetail,
                        style: context.texts.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Pill(
                        label: device.isOnline ? 'متصل الآن' : device.statusNote,
                        icon: device.isOnline
                            ? Icons.circle
                            : Icons.schedule_rounded,
                        foreground: device.isOnline
                            ? context.status.success
                            : scheme.onSurfaceVariant,
                        background: device.isOnline
                            ? context.status.successContainer
                            : scheme.surfaceContainerHigh,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.of(context).pop(false),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      note,
                      style: context.texts.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.of(context).pop(true);
                },
                icon: const Icon(Icons.shield_outlined, size: 19),
                label: Text(
                  hasPending ? 'مراجعة الطلب المعلّق' : 'محاكاة طلب تحكم',
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('إغلاق'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ConsentSheet extends StatefulWidget {
  const ConsentSheet({
    super.key,
    required this.state,
    required this.request,
  });

  final AppState state;
  final ConsentRequest request;

  @override
  State<ConsentSheet> createState() => _ConsentSheetState();
}

class _ConsentSheetState extends State<ConsentSheet> {
  final Set<ConsentScope> _selected = <ConsentScope>{};
  bool _acknowledged = false;
  bool _sealing = false;

  bool _available(ConsentScope scope) {
    if (scope == ConsentScope.fileTransfer) {
      return widget.state.allowFileTransfers;
    }
    return true;
  }

  bool get _canApprove {
    if (_sealing) return false;
    final hasAvailableSelection = _selected.any(_available);
    return hasAvailableSelection && _acknowledged;
  }

  String get _hint {
    if (_selected.isEmpty) {
      return 'اختر صلاحية واحدة على الأقل للمتابعة.';
    }
    if (!_acknowledged) {
      return 'أكّد الموافقة أسفل الصلاحيات للمتابعة.';
    }
    return '';
  }

  void _toggleScope(ConsentScope scope) {
    if (_sealing || !_available(scope)) return;
    HapticFeedback.selectionClick();
    setState(() {
      if (_selected.contains(scope)) {
        _selected.remove(scope);
      } else {
        _selected.add(scope);
      }
    });
  }

  void _toggleAck() {
    if (_sealing) return;
    HapticFeedback.selectionClick();
    setState(() => _acknowledged = !_acknowledged);
  }

  void _deny() {
    if (_sealing) return;
    HapticFeedback.selectionClick();
    Navigator.of(context).pop(
      const ConsentDecision(approved: false, scopes: <ConsentScope>{}),
    );
  }

  Future<void> _approve() async {
    if (!_canApprove) return;
    HapticFeedback.mediumImpact();
    final wait = context.reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 340);
    setState(() => _sealing = true);
    if (wait > Duration.zero) {
      await Future<void>.delayed(wait);
    }
    if (!mounted) return;
    Navigator.of(context).pop(
      ConsentDecision(
        approved: true,
        scopes: Set<ConsentScope>.unmodifiable(_selected),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final request = widget.request;
    final device = widget.state.deviceById(request.deviceId);
    final platform = device?.platform ?? DevicePlatform.desktop;
    final requested = request.requestedScopes.toList()
      ..sort((a, b) => a.index.compareTo(b.index));
    final maxHeight = MediaQuery.sizeOf(context).height * 0.92;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'مراجعة طلب التحكم',
                                style: context.texts.headlineSmall,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  PlatformBadge(
                                    platform: platform,
                                    size: 34,
                                    background: scheme.surfaceContainerHigh,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          device?.name ?? 'جهاز موثوق',
                                          style: context.texts.titleSmall,
                                        ),
                                        Text(
                                          device?.platformDetail ??
                                              platform.label,
                                          style: context.texts.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        ConsentSeal(approved: _sealing, size: 86),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: scheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 20,
                            color: scheme.onSecondaryContainer,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'لن يبدأ أي تحكم قبل تأكيدك. اختر الصلاحيات التي توافق عليها فقط، ويمكنك سحبها في أي وقت.',
                              style: context.texts.bodyMedium?.copyWith(
                                color: scheme.onSecondaryContainer,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'الصلاحيات المطلوبة',
                            style: context.texts.titleMedium,
                          ),
                        ),
                        Text(
                          'اختر ما تسمح به',
                          style: context.texts.bodySmall,
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Panel(
                      padding: EdgeInsets.zero,
                      radius: 22,
                      child: Column(
                        children: [
                          for (var i = 0; i < requested.length; i++) ...[
                            _ScopeOption(
                              scope: requested[i],
                              selected: _selected.contains(requested[i]),
                              enabled: _available(requested[i]) && !_sealing,
                              note: requested[i] == ConsentScope.fileTransfer &&
                                      !widget.state.allowFileTransfers
                                  ? 'نقل الملفات معطّل من إعدادات الخصوصية.'
                                  : null,
                              onTap: () => _toggleScope(requested[i]),
                            ),
                            if (i != requested.length - 1)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 14),
                                child: Divider(height: 1),
                              ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Material(
                      color: _acknowledged
                          ? scheme.primaryContainer.withValues(alpha: 0.55)
                          : scheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(18),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: _toggleAck,
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: _acknowledged
                                  ? scheme.primary
                                  : scheme.outlineVariant,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _CheckMark(checked: _acknowledged),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'أوافق على منح هذه الصلاحيات لهذه الجلسة فقط، وأعلم أنني أستطيع سحبها أو إنهاء الجلسة في أي وقت.',
                                  style: context.texts.bodyMedium?.copyWith(
                                    color: scheme.onSurface,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: scheme.surface,
                border: Border(
                  top: BorderSide(color: scheme.outlineVariant),
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_hint.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Text(
                        _hint,
                        textAlign: TextAlign.center,
                        style: context.texts.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _canApprove ? _approve : null,
                      child: _sealing
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: scheme.onPrimary,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                const Flexible(
                                  child: Text(
                                    'جارٍ توثيق الموافقة',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            )
                          : const Text('الموافقة وبدء الجلسة'),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: _sealing ? null : _deny,
                      child: const Text('رفض الطلب'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScopeOption extends StatelessWidget {
  const _ScopeOption({
    required this.scope,
    required this.selected,
    required this.enabled,
    required this.note,
    required this.onTap,
  });

  final ConsentScope scope;
  final bool selected;
  final bool enabled;
  final String? note;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final iconBg = selected ? scheme.primary : scheme.surfaceContainerHigh;
    final iconFg = selected ? scheme.onPrimary : scheme.onSurface;

    return Semantics(
      checked: selected,
      enabled: enabled,
      button: true,
      label: scope.label,
      child: InkWell(
        onTap: enabled ? onTap : null,
        child: Opacity(
          opacity: enabled ? 1 : 0.55,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedContainer(
                  duration: context.motionFast,
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(scope.icon, color: iconFg, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(scope.label, style: context.texts.titleSmall),
                      const SizedBox(height: 3),
                      Text(
                        scope.description,
                        style: context.texts.bodySmall?.copyWith(height: 1.45),
                      ),
                      if (note != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          note!,
                          style: context.texts.bodySmall?.copyWith(
                            color: scheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _CheckMark(checked: selected, enabled: enabled),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckMark extends StatelessWidget {
  const _CheckMark({required this.checked, this.enabled = true});

  final bool checked;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return AnimatedContainer(
      duration: context.motionFast,
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: checked ? scheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: checked
              ? scheme.primary
              : enabled
              ? scheme.outline
              : scheme.outlineVariant,
          width: 1.6,
        ),
      ),
      child: AnimatedSwitcher(
        duration: context.motionFast,
        child: checked
            ? Icon(
                Icons.check_rounded,
                key: const ValueKey('checked'),
                size: 18,
                color: scheme.onPrimary,
              )
            : const SizedBox(key: ValueKey('empty'), width: 0, height: 0),
      ),
    );
  }
}
